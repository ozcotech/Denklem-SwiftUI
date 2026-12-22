import SwiftUI

// MARK: - ToggleButtonPair

/// A reusable pair of toggle buttons with built-in VoiceOver support.
/// Used for binary selections like Monetary/Non-Monetary, Agreement/Non-Agreement.
@available(iOS 26.0, *)
struct ToggleButtonPair: View {

    let leftTitle: String
    let rightTitle: String
    let isLeftSelected: Bool
    var leftColor: Color?
    var rightColor: Color?
    let onLeftTap: () -> Void
    let onRightTap: () -> Void

    @Environment(\.theme) private var theme
    @AppStorage("isAnimatedBackground") private var isAnimatedBackground = false

    /// Strength of the color tint on the selected row's glass (also used by the tenancy rows)
    static let selectedTintOpacity: Double = 0.15

    var body: some View {
        HStack(spacing: theme.spacingS) {
            toggleButton(
                title: leftTitle,
                isSelected: isLeftSelected,
                selectedColor: leftColor,
                action: onLeftTap
            )

            toggleButton(
                title: rightTitle,
                isSelected: !isLeftSelected,
                selectedColor: rightColor,
                action: onRightTap
            )
        }
    }

    // MARK: - Private

    private func toggleButton(
        title: String,
        isSelected: Bool,
        selectedColor: Color?,
        action: @escaping () -> Void
    ) -> some View {
        let fill = selectedColor ?? theme.primary

        return Button(action: action) {
            HStack(spacing: theme.spacingXS) {
                // Circle checkbox under a clear glass cap (hidden from VoiceOver: the button speaks)
                GlassCheckbox(isChecked: isSelected,
                              shape: .circle,
                              size: .medium,
                              color: fill)

                Text(title)
                    .font(theme.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? theme.textPrimary : theme.textSecondary)
                    // Long words (Swedish "Överenskommelse") shrink a little instead of breaking
                    .lineLimit(title.contains(" ") ? 2 : 1)
                    .minimumScaleFactor(0.85)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, theme.spacingS)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .contentShape(Rectangle())
            // Selected row: a light tint of the checkbox color on the glass
            .glassEffect((isAnimatedBackground ? Glass.clear : Glass.regular)
                .tint(isSelected ? fill.opacity(Self.selectedTintOpacity) : nil))
            .animation(.snappy(duration: 0.25), value: isSelected)
        }
        // Passes the press to the checkbox, whose glass cap swells
        .buttonStyle(GlassCheckboxButtonStyle())
        .accessibilityLabel(title)
        .accessibilityValue(isSelected ? LocalizationKeys.Accessibility.selected.localized : LocalizationKeys.Accessibility.notSelected.localized)
        .accessibilityHint(LocalizationKeys.Accessibility.checkboxHint.localized)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityRemoveTraits(isSelected ? [] : [.isSelected])
    }
}
