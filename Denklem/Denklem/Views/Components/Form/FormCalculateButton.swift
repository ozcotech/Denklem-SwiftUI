//
//  FormCalculateButton.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Calculate Button
/// The one colored element of an input screen: gray until every question is answered, then navy.
/// Text on the left and a round arrow on the right, like the Mediation Fee card of the
/// Calculations screen, and the same interactive glass.
/// The gray button can be tapped too: the screen then marks the questions without an answer.
@available(iOS 26.0, *)
struct FormCalculateButton: View {
    @Environment(\.theme) private var theme

    let isCalculating: Bool
    let isEnabled: Bool
    let action: () -> Void
    /// Tap on the gray button
    let onIncomplete: () -> Void

    /// Larger than the fields above it (50): the main action of the screen
    private var height: CGFloat { theme.buttonHeightLarge }

    /// Navy glass: below about 0.9 the color turns gray on a white background and the button looks
    /// switched off (compared on 2026-12-25)
    private static let tintOpacity = 0.9

    /// Text and arrow of the gray button: clearly inactive, but still easy to read
    private static let inactiveColor = Color(.secondaryLabel)

    /// Regular, also on the animated sky: clear glass draws a bright line along the edge that stands
    /// out on the dark color
    private var glass: Glass {
        isEnabled ? .regular.tint(theme.action.opacity(Self.tintOpacity)).interactive()
                  : .clear.tint(.gray.opacity(0.2))
    }

    var body: some View {
        Button(action: isEnabled ? action : onIncomplete) {
            HStack {
                Text(LocalizationKeys.General.calculate.localized)
                    .font(.system(size: 18, weight: .semibold))

                Spacer()

                if isCalculating {
                    ProgressView()
                } else {
                    arrow
                }
            }
            .foregroundStyle(isEnabled ? .white : Self.inactiveColor)
            .padding(.leading, theme.spacingL)
            // The same distance to the edge on three sides
            .padding(.trailing, (height - arrowSize) / 2)
            .frame(height: height)
            .contentShape(Capsule())
        }
        // The glass gives the press response
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(glass, in: Capsule())
        .disabled(isCalculating)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
        .accessibilityLabel(LocalizationKeys.General.calculate.localized)
        .accessibilityHint(LocalizationKeys.Accessibility.calculateHint.localized)
        .accessibilityValue(isCalculating ? LocalizationKeys.Accessibility.calculatingStatus.localized : "")
    }

    // MARK: - Arrow

    private let arrowSize: CGFloat = 40

    private var arrow: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 17, weight: .heavy))
            .foregroundStyle(isEnabled ? theme.action : Self.inactiveColor)
            // Centers the visible part of the chevron
            .offset(x: 1)
            .frame(width: arrowSize, height: arrowSize)
            .background(isEnabled ? AnyShapeStyle(.white) : AnyShapeStyle(.fill.quaternary), in: Circle())
    }
}
