//
//  FormAmountField.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Amount Field
/// Amount in Turkish Lira inside a FormCard, with a button that clears it.
/// The ₺ is only drawn beside the field: it must never become part of `text`, which the
/// calculation reads. Formatting while typing is applied at the call site.
@available(iOS 26.0, *)
struct FormAmountField<FocusValue: Hashable>: View {
    @Environment(\.theme) private var theme

    @Binding var text: String
    let focus: FocusState<FocusValue?>.Binding
    let focusValue: FocusValue
    let accessibilityLabel: String

    var body: some View {
        HStack(spacing: theme.spacingXS) {
            Text(verbatim: "₺")
                .foregroundStyle(text.isEmpty ? theme.textSecondary : theme.textPrimary)
                .accessibilityHidden(true)

            TextField(text: $text) {
                Text(verbatim: "0")
            }
            .keyboardType(.decimalPad)
            .textFieldStyle(.plain)
            .foregroundStyle(theme.textPrimary)
            .focused(focus, equals: focusValue)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityHint(LocalizationKeys.Accessibility.amountFieldHint.localized)

            if !text.isEmpty {
                Button {
                    text = ""
                    focus.wrappedValue = focusValue
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(theme.body)
                        .foregroundStyle(theme.textSecondary)
                        .frame(width: theme.buttonHeight, height: theme.buttonHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(LocalizationKeys.Accessibility.clearAmount.localized)
            }
        }
        .font(theme.title3)
        .padding(.leading, theme.spacingM)
        .padding(.trailing, theme.spacingXS)
        .frame(height: 50)
        .formFieldBackground()
        // The text line is thin: the whole field opens the keyboard. This also wins over the
        // screen's "tap outside to close the keyboard" gesture.
        .contentShape(Rectangle())
        .onTapGesture { focus.wrappedValue = focusValue }
    }
}
