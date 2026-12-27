//
//  FormCalculateButton.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Calculate Button
/// The one colored element of an input screen: gray until every question is answered, then blue.
/// The look is `MainActionButton`.
/// The gray button can be tapped too: the screen then marks the questions without an answer.
@available(iOS 26.0, *)
struct FormCalculateButton: View {
    let isCalculating: Bool
    let isEnabled: Bool
    let action: () -> Void
    /// Tap on the gray button
    let onIncomplete: () -> Void

    var body: some View {
        MainActionButton(
            title: LocalizationKeys.General.calculate.localized,
            isBusy: isCalculating,
            isEnabled: isEnabled,
            action: action,
            onInactiveTap: onIncomplete
        )
        .accessibilityHint(LocalizationKeys.Accessibility.calculateHint.localized)
        .accessibilityValue(isCalculating ? LocalizationKeys.Accessibility.calculatingStatus.localized : "")
    }
}
