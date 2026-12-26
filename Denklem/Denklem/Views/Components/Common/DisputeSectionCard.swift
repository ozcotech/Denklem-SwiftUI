//
//  DisputeSectionCard.swift
//  Denklem
//
//  Created by ozkan on 15.02.2026.
//

import SwiftUI

/// The 2-column button grid of the home screen. Sizes come from DisputeCategoryLayout.
@available(iOS 26.0, *)
struct DisputeSectionCard: View {
    @Environment(\.theme) private var theme
    /// The button texts are read here, so this view must follow language changes itself
    @ObservedObject private var localeManager = LocaleManager.shared

    let categories: [DisputeCategoryType]
    let layout: DisputeCategoryLayout
    let onCategoryTap: (DisputeCategoryType) -> Void

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: layout.rowSpacing),
                GridItem(.flexible(), spacing: layout.rowSpacing)
            ],
            spacing: layout.rowSpacing
        ) {
            ForEach(categories) { category in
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
