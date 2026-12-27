//
//  DetailsCard.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Details Card
/// Card with the details of a result (title, rows, notes), used by all result sheets.
/// The space between the rows, the padding and the glass are set here only.
@available(iOS 26.0, *)
struct DetailsCard<Content: View>: View {
    @Environment(\.theme) private var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    private let title: String?
    private let content: Content

    /// - Parameter title: nil when the card has no title or shows a `DetailsCardHeader` of its own, e.g. with an animation
    init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(spacing: theme.spacingS) {
            if let title {
                DetailsCardHeader(title: title)
            }

            content
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
    }
}

// MARK: - Header
/// Title of a details card with the line below it
@available(iOS 26.0, *)
struct DetailsCardHeader: View {
    @Environment(\.theme) private var theme

    let title: String

    var body: some View {
        VStack(spacing: theme.spacingS) {
            Text(title)
                .font(theme.headline)
                .fontWeight(.bold)
                .foregroundStyle(theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            Divider()
                .background(theme.border)
        }
    }
}
