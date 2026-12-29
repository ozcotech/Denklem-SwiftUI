//
//  ScreenTitle.swift
//  Denklem
//
//  Created by ozkan on 29.12.2026.
//

import SwiftUI

// MARK: - Screen Title
/// Every title of the app is on the left, only the home screen has its name in the center.
/// A centered title does not stay there: iOS moves it aside when it is long and the year button beside it is wide.
@available(iOS 26.0, *)
extension View {

    /// Title of a screen with a tab of its own: large, below the bar
    func tabTitle(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
    }

    /// Title of a screen that was opened from another one, or of a sheet: in the bar, after the buttons on the left.
    /// Apply it before `.toolbar`: the item of the inner modifier stands after the buttons of the outer one.
    func leadingTitle(_ title: String) -> some View {
        // The bar keeps its own title: iOS names the screen with it in the list of the back button
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(removing: .title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    LeadingTitle(title: title)
                }
                .sharedBackgroundVisibility(.hidden)
            }
    }
}

@available(iOS 26.0, *)
private struct LeadingTitle: View {
    @Environment(\.theme) private var theme

    let title: String

    var body: some View {
        TitleWidth {
            Text(title)
                .font(theme.headline)
                .foregroundStyle(theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

/// The bar offers a text only a few points and would show "Me…". This takes the width that the title needs, up to the
/// room beside one button on a small phone (375 points).
private struct TitleWidth: Layout {
    private static let limit: CGFloat = 285

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let title = subviews.first else { return .zero }
        let size = title.sizeThatFits(.unspecified)
        return CGSize(width: min(size.width, Self.limit), height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: bounds.minX, y: bounds.midY), anchor: .leading, proposal: ProposedViewSize(bounds.size))
    }
}
