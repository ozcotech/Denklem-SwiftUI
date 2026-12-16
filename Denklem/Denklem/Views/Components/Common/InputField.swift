//
//  InputField.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI

// MARK: - Input Field
/// Shared glass capsule text field used on every input screen.
/// Tapping anywhere inside the capsule focuses the field, not only the text line.
/// Screen-specific behaviour (input formatting, scroll id, transitions) is applied at the call site.
@available(iOS 26.0, *)
struct InputField<FocusValue: Hashable>: View {
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    private let placeholder: String
    @Binding private var text: String
    private let keyboardType: UIKeyboardType
    private let focus: FocusState<FocusValue>.Binding
    private let focusValue: FocusValue
    private let accessibilityLabel: String
    private let accessibilityHint: String

    /// - Parameters:
    ///   - focus, focusValue: the screen's focus state and this field's value in it
    ///     (an enum case, or `true` for a Bool focus state)
    init(
        _ placeholder: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .decimalPad,
        focus: FocusState<FocusValue>.Binding,
        equals focusValue: FocusValue,
        accessibilityLabel: String,
        accessibilityHint: String
    ) {
        self.placeholder = placeholder
        self._text = text
        self.keyboardType = keyboardType
        self.focus = focus
        self.focusValue = focusValue
        self.accessibilityLabel = accessibilityLabel
        self.accessibilityHint = accessibilityHint
    }

    var body: some View {
        TextField(placeholder, text: $text)
            .font(theme.body)
            .fontWeight(.medium)
            .foregroundStyle(theme.textPrimary)
            .keyboardType(keyboardType)
            .textFieldStyle(.plain)
            .multilineTextAlignment(.leading)
            .focused(focus, equals: focusValue)
            // Horizontal padding only: the fixed height already centres the text
            .padding(.horizontal, theme.spacingM)
            .frame(height: theme.buttonHeight)
            .frame(maxWidth: .infinity)
            // The text line is only about 20 pt tall: the whole capsule opens the keyboard.
            // This gesture also wins over the screen's "tap outside to close the keyboard" gesture.
            .contentShape(Rectangle())
            .onTapGesture { focus.wrappedValue = focusValue }
            .glassEffect(isAnimatedBackground ? .clear : .regular)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityHint(accessibilityHint)
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    @Previewable @State var text = ""
    @Previewable @FocusState var isFocused: Bool

    InputField(
        "Anlaşma Tutarı Girin",
        text: $text,
        focus: $isFocused,
        equals: true,
        accessibilityLabel: "Anlaşma Tutarı",
        accessibilityHint: "Tutarı Türk Lirası olarak girin"
    )
    .padding()
}
