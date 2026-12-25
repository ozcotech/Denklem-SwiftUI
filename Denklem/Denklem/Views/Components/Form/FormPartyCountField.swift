//
//  FormPartyCountField.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Party Count Field
/// Number of parties inside a FormCard: minus and plus around a number that can also be typed.
/// Hold a button to count faster. A number outside the legal limits is possible while typing
/// ("1" of "12"): then the note under the field says what is allowed.
@available(iOS 26.0, *)
struct FormPartyCountField<FocusValue: Hashable>: View {
    @Environment(\.theme) private var theme

    @Binding var text: String
    let focus: FocusState<FocusValue?>.Binding
    let focusValue: FocusValue

    @State private var note: String?

    private let minimum = ValidationConstants.PartyCount.minimum
    private let maximum = ValidationConstants.PartyCount.maximum

    private var count: Int { Int(text) ?? 0 }
    private var isFocused: Bool { focus.wrappedValue == focusValue }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacingS) {
            HStack(spacing: 0) {
                stepButton("minus", label: LocalizationKeys.Accessibility.partyCountDecrease.localized,
                           isEnabled: count > minimum) {
                    text = String(min(count - 1, maximum))
                }

                numberField

                stepButton("plus", label: LocalizationKeys.Accessibility.partyCountIncrease.localized,
                           isEnabled: count < maximum) {
                    text = String(max(count + 1, minimum))
                }
            }
            .padding(3)
            .frame(height: 50)
            // Gray capsule with white buttons, like the segmented controls above it
            .background(Color(.tertiarySystemFill), in: Capsule())

            if let note {
                Text(note)
                    .font(theme.footnote)
                    .foregroundStyle(theme.errorText)
                    .glassAppear()
            }
        }
        .animation(.glassAppear, value: note)
        .task(id: text) { await updateNote() }
        .onChange(of: isFocused) { _, isFocused in
            // Left empty: back to the legal minimum
            if !isFocused, text.isEmpty { text = String(minimum) }
        }
    }

    // MARK: - Number

    private var numberField: some View {
        TextField(text: $text) {
            Text(verbatim: String(minimum))
        }
        .keyboardType(.numberPad)
        .textFieldStyle(.plain)
        .font(theme.title3)
        .monospacedDigit()
        .multilineTextAlignment(.center)
        .foregroundStyle(theme.textPrimary)
        .focused(focus, equals: focusValue)
        .accessibilityLabel(LocalizationKeys.Input.partyCount.localized)
        .accessibilityHint(LocalizationKeys.Accessibility.partyCountFieldHint.localized)
        .frame(maxHeight: .infinity)
        // The space around the number opens the keyboard too
        .contentShape(Rectangle())
        .onTapGesture { focus.wrappedValue = focusValue }
        .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) {
            selectNumber(in: $0.object as? UITextField)
        }
    }

    /// Selects the whole number when the field is tapped, so that typing replaces it:
    /// otherwise "5" typed after the "2" that is already there would become 25 parties.
    private func selectNumber(in field: UITextField?) {
        // The focus state follows one step after the notification
        DispatchQueue.main.async {
            guard isFocused, let field, field.text == text else { return }
            field.selectedTextRange = field.textRange(from: field.beginningOfDocument, to: field.endOfDocument)
        }
    }

    // MARK: - Buttons

    private func stepButton(_ symbol: String, label: String, isEnabled: Bool,
                            action: @escaping () -> Void) -> some View {
        Button {
            // Ends typing: the next digit must not be added to the new number
            focus.wrappedValue = nil
            action()
        } label: {
            Image(systemName: symbol)
                .font(theme.headline)
                .foregroundStyle(theme.textPrimary)
                .opacity(isEnabled ? 1 : 0.3)
                .frame(width: 56)
                .frame(maxHeight: .infinity)
                .background(theme.segment, in: Capsule())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
        .accessibilityValue(text)
    }

    // MARK: - Note

    /// Waits a moment before it complains: "12" starts with a "1"
    private func updateNote() async {
        guard !(minimum...maximum).contains(count) else {
            note = nil
            return
        }
        try? await Task.sleep(for: .milliseconds(700))
        guard !Task.isCancelled else { return }
        let message = count > maximum
            ? String(format: LocalizationKeys.Validation.PartyCount.tooMany.localized, maximum)
            : String(format: LocalizationKeys.Validation.PartyCount.tooFew.localized, minimum)
        note = message
        AccessibilityNotification.Announcement(message).post()
    }
}
