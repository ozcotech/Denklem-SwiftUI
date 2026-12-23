//
//  DisputeSectionCard.swift
//  Denklem
//
//  Created by ozkan on 15.02.2026.
//

import SwiftUI

/// The 2-column button grid of the Calculations screen, in two groups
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

        VStack(spacing: layout.groupSpacing) {
            ForEach(Array(stride(from: 0, to: categories.count, by: Self.groupSize)), id: \.self) { start in
                buttonGrid(Array(categories[start..<min(start + Self.groupSize, categories.count)]))
            }
        }
    }

    /// One group: rows of two buttons
    private func buttonGrid(_ items: [DisputeCategoryType]) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: layout.rowSpacing),
                GridItem(.flexible(), spacing: layout.rowSpacing)
            ],
            spacing: layout.rowSpacing
        ) {
            ForEach(items) { category in
                RectangleButton(
                    category: category,
                    text: category.displayName,
                    subtitle: category.subtitle,
                    textColor: theme.textPrimary,
                    iconSize: layout.iconSize,
                    iconSpacing: layout.iconSpacing,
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
