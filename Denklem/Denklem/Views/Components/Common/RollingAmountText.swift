//
//  RollingAmountText.swift
//  Denklem
//
//  Created by ozkan on 16.12.2026.
//

import SwiftUI

// MARK: - Rolling Amount Text
/// Currency amount whose digits roll into place, from top to bottom, when it appears or changes.
/// Uses Apple's own rolling digits (`numericText`): the card appears with every digit at 0,
/// then each digit turns to its value. Reduce Motion: the amount simply appears.
@available(iOS 26.0, *)
struct RollingAmountText: View {
    let amount: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// What is on screen; starts as the amount with every digit at 0
    @State private var display: String

    /// Lets the card fade in before the digits start to turn
    private static let startDelay: Duration = .milliseconds(200)

    init(amount: Double) {
        self.amount = amount
        _display = State(initialValue: Self.zeroed(LocalizationHelper.formatCurrency(amount)))
    }

    var body: some View {
        // Recomputed on every render, so a language change is followed too
        let final = LocalizationHelper.formatCurrency(amount)

        Text(display)
            .contentTransition(.numericText(countsDown: true))
            // VoiceOver reads the real amount, never the zeros
            .accessibilityLabel(final)
            .task(id: final) {
                guard display != final else { return }
                guard !reduceMotion else {
                    display = final
                    return
                }
                try? await Task.sleep(for: Self.startDelay)
                guard !Task.isCancelled else { return }
                withAnimation(.smooth(duration: 0.8)) {
                    display = final
                }
            }
    }

    /// Same text with every digit replaced by 0 ("₺12.345,67" → "₺00.000,00")
    private static func zeroed(_ text: String) -> String {
        String(text.map { $0.isNumber ? "0" : $0 })
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    @Previewable @State var amount = 12_345.67

    VStack(spacing: 24) {
        RollingAmountText(amount: amount)
            .font(.system(size: 40, weight: .bold, design: .rounded))
        Button("Change") { amount = Double.random(in: 1_000...99_999) }
    }
}
