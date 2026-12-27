//
//  FormCheckRow.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Form Check Row
/// One of several answers that can be chosen together inside a FormRow: a round checkbox with the
/// answer. What still has to be filled in for it opens below while it is chosen.
@available(iOS 26.0, *)
struct FormCheckRow<Content: View>: View {
    @Environment(\.theme) private var theme

    let title: String
    /// Second line: names what is filled in below
    let subtitle: String
    let isChecked: Bool
    let onToggle: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: theme.spacingS) {
            Button(action: onToggle) {
                HStack(spacing: theme.spacingM) {
                    GlassCheckbox(isChecked: isChecked, shape: .circle, size: .large, color: theme.action)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(theme.headline)
                            .foregroundStyle(theme.textPrimary)

                        Text(subtitle)
                            .font(theme.subheadline)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .multilineTextAlignment(.leading)

                    Spacer(minLength: 0)
                }
                .frame(minHeight: theme.buttonHeight)
                .contentShape(Rectangle())
            }
            // Passes the press to the checkbox, whose glass cap swells
            .buttonStyle(GlassCheckboxButtonStyle())
            .accessibilityLabel("\(title), \(subtitle)")
            .accessibilityAddTraits(isChecked ? [.isSelected] : [])
            .accessibilityHint(LocalizationKeys.Accessibility.checkboxHint.localized)

            if isChecked {
                content
                    .glassAppear()
            }
        }
    }
}
