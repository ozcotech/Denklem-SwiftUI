//
//  FormScreen.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Form Menu Actions
/// What a FormMenuRow reports to the FormScreen around it
struct FormMenuActions {
    var opened: @MainActor () -> Void = {}
    var closed: @MainActor () -> Void = {}
}

extension EnvironmentValues {
    @Entry var formMenu = FormMenuActions()
}

// MARK: - Form Screen
/// Frame of an input screen: scrolls the form card, the Calculate button and the result, closes the
/// keyboard and keeps the Calculate button (id "calculate") above it while typing. The keyboard also
/// makes room for an open menu: on short screens it would hide the last options.
@available(iOS 26.0, *)
struct FormScreen<Field: Hashable, Content: View>: View {
    @Environment(\.theme) private var theme

    let focus: FocusState<Field?>.Binding
    /// The only open question of an untouched form: its keyboard is there as soon as the screen is
    var firstField: Field?
    /// A field gets the keyboard: the fee on the screen is about to become wrong
    let onEditingBegan: () -> Void
    @ViewBuilder let content: (ScrollViewProxy) -> Content

    /// The field that had the keyboard when a menu was opened, it gets it back afterwards
    @State private var fieldBeforeMenu: Field?
    /// The first field gets the keyboard once, not again after a tab change
    @State private var hasOpenedFirstField = false

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: theme.spacingM) {
                    content(proxy)
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, theme.spacingS)
                .padding(.bottom, theme.spacingXXL)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: focus.wrappedValue) { _, newValue in
                guard newValue != nil else { return }
                onEditingBegan()
                revealCalculateButton(proxy)
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .task { await openFirstField() }
        .onDisappear {
            fieldBeforeMenu = nil
            focus.wrappedValue = nil
        }
        .environment(\.formMenu, FormMenuActions(opened: menuOpened, closed: menuClosed))
    }

    /// Waits until the screen has slid in. VoiceOver starts with the title, the keyboard would skip it.
    private func openFirstField() async {
        guard let firstField, !hasOpenedFirstField else { return }
        hasOpenedFirstField = true
        guard !UIAccessibility.isVoiceOverRunning else { return }
        try? await Task.sleep(for: .milliseconds(500))
        guard !Task.isCancelled, focus.wrappedValue == nil else { return }
        focus.wrappedValue = firstField
    }

    private func menuOpened() {
        fieldBeforeMenu = focus.wrappedValue
        focus.wrappedValue = nil
    }

    private func menuClosed() {
        guard let field = fieldBeforeMenu else { return }
        fieldBeforeMenu = nil
        focus.wrappedValue = field
    }

    /// Scrolls only as far as needed. Waits for the keyboard: before that the button still counts
    /// as visible.
    private func revealCalculateButton(_ proxy: ScrollViewProxy) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            guard focus.wrappedValue != nil else { return }
            withAnimation(.smooth(duration: 0.35)) {
                proxy.scrollTo("calculate")
            }
        }
    }
}
