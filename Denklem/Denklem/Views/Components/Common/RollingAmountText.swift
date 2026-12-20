//
//  RollingAmountText.swift
//  Denklem
//
//  Created by ozkan on 16.12.2026.
//

import SwiftUI

// MARK: - Rolling Amount Text
/// Currency amount whose digits roll into place, from top to bottom, when it appears or changes.
/// Uses Apple's own rolling digits (`numericText`): the amount appears with every digit at 0, then the
/// digits turn to their value one after the other, from left to right (the size of the fee is readable first).
/// The whole run takes less than a second, however long the amount is.
/// Reduce Motion: the amount simply appears.
@available(iOS 26.0, *)
struct RollingAmountText: View {
    let amount: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// What is on screen; starts as the amount with every digit at 0
    @State private var display: String

    /// Lets the amount fade in before the digits start to turn
    private static let startDelay: Duration = .milliseconds(120)
    /// Time between two digits, shortened for long amounts so that the last digit starts in time
    private static let digitDelay: Duration = .milliseconds(50)
    private static let lastDigitStart: Duration = .milliseconds(350)
    /// Time one digit needs to turn
    private static let turnDuration = 0.45

    init(amount: Double) {
        self.amount = amount
        _display = State(initialValue: Self.zeroed(LocalizationHelper.formatCurrency(amount)))
    }

    var body: some View {
        // Recomputed on every render, so a language change is followed too
        let final = LocalizationHelper.formatCurrency(amount)

        Text(display)
            // Same width for every digit: the centered amount stands still while the digits turn
            .monospacedDigit()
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
                await roll(to: final)
            }
    }

    /// Turns the digits that differ from what is on screen, from left to right
    private func roll(to final: String) async {
        let target = Array(final)
        // Other length (other amount or currency format): start again with every digit at 0
        var shown = Array(display.count == target.count ? display : Self.zeroed(final))
        // Separators and the currency sign are right from the start, only digits turn
        for index in target.indices where !target[index].isNumber || !shown[index].isNumber {
            shown[index] = target[index].isNumber ? "0" : target[index]
        }

        let turning = target.indices.filter { shown[$0] != target[$0] }
        let delay = min(Self.digitDelay, Self.lastDigitStart / max(turning.count - 1, 1))
        for index in turning {
            shown[index] = target[index]
            withAnimation(.smooth(duration: Self.turnDuration)) {
                display = String(shown)
            }
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
        }
        // Nothing left to turn, e.g. only the separators changed
        if display != final { display = final }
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
