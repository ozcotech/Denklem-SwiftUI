//
//  InlineFeeResult.swift
//  Denklem
//
//  Created by ozkan on 16.12.2026.
//

import SwiftUI

// MARK: - Inline Fee Result
/// Result shown under the Calculate button: a small title with a chevron and the amount rolling in.
/// No box and no looping effects: the whole block is the button that opens the details.
@available(iOS 26.0, *)
struct InlineFeeResult: View {
    let title: String
    let amount: Double
    let action: () -> Void

    @Environment(\.theme) private var theme

    var body: some View {
        Button(action: action) {
            VStack(spacing: theme.spacingXS) {
                // "Title ›": the small chevron says the block opens something
                HStack(spacing: theme.spacingXS) {
                    Text(title)
                        .font(theme.footnote)
                        .fontWeight(.medium)

                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(theme.textSecondary)

                RollingAmountText(amount: amount)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .accentText()
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, theme.spacingS)
            .contentShape(Rectangle())
        }
        // Plain: no shape; dims a little while pressed
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(LocalizationKeys.Accessibility.expandCollapseHint.localized)
    }
}

// MARK: - Reveal

@available(iOS 26.0, *)
extension ScrollViewProxy {

    /// Scrolls the result (id "feeResult") into view when it does not fit, e.g. on small phones.
    /// Waits for the keyboard to leave: before that the visible part is still short.
    @MainActor
    func revealFeeResult() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.smooth(duration: 0.35)) {
                scrollTo("feeResult")
            }
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    InlineFeeResult(title: "Arabuluculuk Ücreti", amount: 12_345.67, action: {})
        .padding()
}
