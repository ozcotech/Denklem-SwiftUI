//
//  FeeResultCard.swift
//  Denklem
//
//  Created by ozkan on 08.03.2026.
//

import SwiftUI

// MARK: - Fee Result Card
/// Shared card displaying a fee title and formatted amount, used by all result sheets.
/// The text sizes and the shadow are set here only, so the fee looks the same on every result screen.
/// Supports an optional badge via ViewBuilder for extra context (e.g. dispute type, agreement status)
@available(iOS 26.0, *)
struct FeeResultCard<Badge: View>: View {
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let title: String
    let formattedAmount: String
    let badge: Badge

    init(
        title: String,
        formattedAmount: String,
        @ViewBuilder badge: () -> Badge
    ) {
        self.title = title
        self.formattedAmount = formattedAmount
        self.badge = badge()
    }

    var body: some View {
        VStack(spacing: theme.spacingM) {
            Text(title)
                .font(theme.footnote)
                .fontWeight(.medium)
                .foregroundStyle(theme.textSecondary)

            Text(formattedAmount)
                .font(theme.feeAmount)
                .accentText()
                // A very high amount shrinks instead of breaking into two lines
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            badge
        }
        .frame(maxWidth: .infinity)
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusXL))
        .shadow(color: theme.primary.opacity(0.25), radius: 6)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Convenience Init (No Badge)

@available(iOS 26.0, *)
extension FeeResultCard where Badge == EmptyView {
    init(
        title: String,
        formattedAmount: String
    ) {
        self.init(
            title: title,
            formattedAmount: formattedAmount
        ) {
            EmptyView()
        }
    }
}
