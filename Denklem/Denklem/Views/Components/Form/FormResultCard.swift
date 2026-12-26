//
//  FormResultCard.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Result Card
/// Calculated fee under the Calculate button; the amount rolls in. Everything starts on the left,
/// like the questions above it.
/// The whole card is the button that opens the details, the row below the amount says so.
@available(iOS 26.0, *)
struct FormResultCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let title: String
    let amount: Double
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: theme.spacingXS) {
                    Text(title)
                        .font(theme.subheadline)
                        .foregroundStyle(theme.textSecondary)

                    RollingAmountText(amount: amount)
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .accentText()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 12)

                Divider()

                HStack {
                    Text(LocalizationKeys.Result.details.localized)
                        .font(theme.body)
                        .foregroundStyle(theme.textPrimary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(theme.footnote)
                        .fontWeight(.semibold)
                        .accentText()
                }
                .frame(height: 44)
            }
            .padding(.horizontal, theme.spacingM)
            .contentShape(Rectangle())
        }
        // Plain: the glass belongs to the card; dims a little while pressed
        .buttonStyle(.plain)
        .glassEffect(isAnimatedBackground ? .clear : .regular,
                     in: RoundedRectangle(cornerRadius: theme.cornerRadiusXXL, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint(LocalizationKeys.Accessibility.expandCollapseHint.localized)
        // The card appears below the button that was just tapped: VoiceOver says the fee
        .onAppear {
            AccessibilityNotification.Announcement("\(title): \(LocalizationHelper.formatCurrency(amount))").post()
        }
    }
}
