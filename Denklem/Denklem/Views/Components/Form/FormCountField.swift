//
//  FormCountField.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Party Count Field
/// Number of parties inside a FormCard
@available(iOS 26.0, *)
struct FormPartyCountField<FocusValue: Hashable>: View {
    let label: String
    @Binding var text: String
    let focus: FocusState<FocusValue?>.Binding
    let focusValue: FocusValue
    /// `TariffYear.partyCountLimits`
    let limits: ClosedRange<Int>

    var body: some View {
        FormCountField(
            text: $text,
            focus: focus,
            focusValue: focusValue,
            limits: limits,
            texts: FormCountTexts(
                label: label,
                hint: LocalizationKeys.Accessibility.partyCountFieldHint.localized,
                decrease: LocalizationKeys.Accessibility.partyCountDecrease.localized,
                increase: LocalizationKeys.Accessibility.partyCountIncrease.localized,
                tooFew: LocalizationKeys.Validation.PartyCount.tooFew.localized,
                tooMany: LocalizationKeys.Validation.PartyCount.tooMany.localized
            ),
            defaultCount: ValidationConstants.PartyCount.minimum
        )
    }
}

// MARK: - Form Count Texts
/// What a FormCountField says about the things it counts. `tooFew` and `tooMany` contain the limit as "%lld".
struct FormCountTexts {
    let label: String
    let hint: String
    let decrease: String
    let increase: String
    let tooFew: String
    let tooMany: String
}

// MARK: - Form Count Field
/// Minus and plus around a number that can also be typed. Hold a button to count faster.
/// A number outside the limits is possible while typing ("1" of "12"): then the note under the
/// field says what is allowed.
@available(iOS 26.0, *)
struct FormCountField<FocusValue: Hashable>: View {
    @Environment(\.theme) private var theme

    @Binding var text: String
    let focus: FocusState<FocusValue?>.Binding
    let focusValue: FocusValue
    let limits: ClosedRange<Int>
    let texts: FormCountTexts
    /// The number an empty field goes back to. nil: an open question, it stays empty.
    var defaultCount: Int?
    /// Set while the number is missing, see FormMissingMark
    var missingMark: FormMissingMark?

    @State private var note: String?

    private var minimum: Int { limits.lowerBound }
    private var maximum: Int { limits.upperBound }
    private var count: Int { Int(text) ?? 0 }
    private var isFocused: Bool { focus.wrappedValue == focusValue }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacingS) {
            HStack(spacing: 0) {
                stepButton("minus", label: texts.decrease,
                           isEnabled: count > minimum) {
                    text = String(min(count - 1, maximum))
                }

                numberField

                stepButton("plus", label: texts.increase,
                           isEnabled: count < maximum) {
                    text = String(count == 0 ? defaultCount ?? minimum : max(count + 1, minimum))
                }
            }
            .padding(3)
            .frame(height: 50)
            .formFieldBackground()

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
            if let defaultCount, !isFocused, text.isEmpty { text = String(defaultCount) }
        }
    }

    // MARK: - Number

    private var numberField: some View {
        TextField(text: $text) {
            Text(verbatim: String(defaultCount ?? 0))
        }
        .keyboardType(.numberPad)
        .textFieldStyle(.plain)
        .font(theme.title3)
        .monospacedDigit()
        .multilineTextAlignment(.center)
        .foregroundStyle(theme.textPrimary)
        .focused(focus, equals: focusValue)
        .accessibilityLabel(FormMissingMark.spokenLabel(texts.label, isMissing: missingMark != nil))
        .accessibilityHint(texts.hint)
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            missingMark
                .padding(.trailing, theme.spacingM)
                .allowsHitTesting(false)
        }
        .animation(.glassAppear, value: missingMark != nil)
        // The space around the number opens the keyboard too
        .contentShape(Rectangle())
        .onTapGesture { focus.wrappedValue = focusValue }
        .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) {
            selectNumber(in: $0.object as? UITextField)
        }
    }

    /// Selects the whole number when the field is tapped, so that typing replaces it:
    /// otherwise "5" typed after the "2" that is already there would become 25.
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
        guard !limits.contains(count), defaultCount != nil || !text.isEmpty else {
            note = nil
            return
        }
        try? await Task.sleep(for: .milliseconds(700))
        guard !Task.isCancelled else { return }
        let message = count > maximum
            ? String(format: texts.tooMany, maximum)
            : String(format: texts.tooFew, minimum)
        note = message
        AccessibilityNotification.Announcement(message).post()
    }
}
