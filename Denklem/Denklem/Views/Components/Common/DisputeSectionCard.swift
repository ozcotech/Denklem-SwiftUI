//
//  DisputeSectionCard.swift
//  Denklem
//
//  Created by ozkan on 15.02.2026.
//

import SwiftUI

/// The 2-column button grid of the Calculations screen, in two groups (blue rows, green rows)
/// with a wider gap between them. Sizes come from DisputeCategoryLayout.
@available(iOS 26.0, *)
struct DisputeSectionCard: View {
    @Environment(\.theme) private var theme
    /// The button texts are read here, so this view must follow language changes itself
    @ObservedObject private var localeManager = LocaleManager.shared

    let categories: [DisputeCategoryType]
    let layout: DisputeCategoryLayout
    let onCategoryTap: (DisputeCategoryType) -> Void

    /// Buttons per group: two columns × rows per group
    private static let groupSize = 2 * DisputeCategoryLayout.rowsPerGroup

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        // Indexes run over the whole list, so the row colors stay the same in both groups
        let indexed = Array(categories.enumerated())

        VStack(spacing: layout.groupSpacing) {
            ForEach(Array(stride(from: 0, to: indexed.count, by: Self.groupSize)), id: \.self) { start in
                buttonGrid(Array(indexed[start..<min(start + Self.groupSize, indexed.count)]))
            }
        }
    }

    /// One group: rows of two buttons
    private func buttonGrid(_ items: [(offset: Int, element: DisputeCategoryType)]) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: layout.rowSpacing),
                GridItem(.flexible(), spacing: layout.rowSpacing)
            ],
            spacing: layout.rowSpacing
        ) {
            ForEach(items, id: \.element) { index, category in
                RectangleButton(
                    // Time shows today's date on its calendar icon
                    systemImage: category.capsuleSystemImage,
                    iconColor: Self.iconColor(at: index, theme: theme),
                    text: category.displayName,
                    subtitle: category.subtitle,
                    textColor: theme.textPrimary,
                    tileSize: layout.tileSize,
                    tileSpacing: layout.tileSpacing,
                    titleFontSize: layout.titleFontSize,
                    subtitleFontSize: layout.subtitleFontSize,
                    cornerRadius: DisputeCategoryLayout.cornerRadius,
                    action: { onCategoryTap(category) }
                )
                .frame(height: layout.rowHeight)
                .accessibilityHint(accessibilityHint(for: category))
            }
        }
    }

    /// Icon color by group: the first group's rows vivid blue (theme.iconBlue), the second group's
    /// green (theme.success, the green of the agreement cables on the mediation fee screen).
    /// Also used by the onboarding's miniature of this screen.
    static func iconColor(at index: Int, theme: ThemeProtocol) -> Color {
        index < groupSize ? theme.iconBlue : theme.success
    }

    /// Returns the VoiceOver hint for a category. Most categories rely on their displayed
    /// text alone; only "special" buttons whose action isn't obvious from the label get a hint.
    private func accessibilityHint(for category: DisputeCategoryType) -> String {
        switch category {
        case .consumerDispute:
            return LocalizationKeys.Accessibility.consumerDisputeButtonHint.localized
        default:
            return ""
        }
    }
}
