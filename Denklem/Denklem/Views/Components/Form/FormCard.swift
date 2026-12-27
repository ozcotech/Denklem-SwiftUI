//
//  FormCard.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Card
/// Glass card that holds the questions of an input screen, one FormRow per question.
/// The rows draw the line above themselves, except the first one.
@available(iOS 26.0, *)
struct FormCard<Content: View>: View {
    @Environment(\.theme) private var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .padding(.vertical, theme.spacingXS)
        .glassEffect(isAnimatedBackground ? .clear : .regular,
                     in: RoundedRectangle(cornerRadius: theme.cornerRadiusXXL, style: .continuous))
    }
}

// MARK: - Form Row
/// One question: a small label with its control below
@available(iOS 26.0, *)
struct FormRow<Content: View>: View {
    @Environment(\.theme) private var theme

    let label: String
    var isFirst = false
    /// Beside the label, for a question whose control has no room for it, see FormMissingMark
    var missingMark: FormMissingMark?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            if !isFirst {
                Divider()
            }

            VStack(alignment: .leading, spacing: theme.spacingS) {
                HStack(spacing: theme.spacingS) {
                    Text(label)
                        .font(theme.subheadline)
                        .foregroundStyle(theme.textSecondary)
                        .accessibilityLabel(FormMissingMark.spokenLabel(label, isMissing: missingMark != nil))
                        .accessibilityAddTraits(.isHeader)

                    missingMark
                }
                .animation(.glassAppear, value: missingMark != nil)

                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 12)
        }
        .padding(.horizontal, theme.spacingM)
    }
}

// MARK: - Form Menu Row
/// One question answered from a menu: label on the left, the choice on the right.
/// The whole row opens the menu.
@available(iOS 26.0, *)
struct FormMenuRow<Option: Identifiable & Equatable>: View {
    @Environment(\.theme) private var theme
    @Environment(\.formMenu) private var formMenu

    let label: String
    /// Shown until something is chosen
    let prompt: String
    let options: [Option]
    let selection: Option?
    let title: (Option) -> String
    /// Text in the open menu, when it says more than the row has room for
    var menuTitle: ((Option) -> String)?
    /// Second, smaller line in the open menu
    var menuSubtitle: ((Option) -> String)?
    let accessibilityHint: String
    /// Set while the choice is missing, see FormMissingMark
    var missingMark: FormMissingMark?
    let onSelect: (Option) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Divider()

            Menu {
                ForEach(options) { option in
                    Button {
                        onSelect(option)
                    } label: {
                        // The menu itself arranges title, subtitle and checkmark
                        Text((menuTitle ?? title)(option))
                        if let menuSubtitle {
                            Text(menuSubtitle(option))
                        }
                        if option == selection {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            } label: {
                HStack(spacing: theme.spacingS) {
                    Text(label)
                        .font(theme.subheadline)
                        .foregroundStyle(theme.textSecondary)

                    Spacer(minLength: theme.spacingS)

                    missingMark

                    Text(selection.map(title) ?? prompt)
                        // The same weight as the selected part of the segmented controls
                        .font(theme.headline)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .menuText(isChosen: selection != nil)

                    Image(systemName: "chevron.up.chevron.down")
                        .font(theme.footnote)
                        .menuText()
                }
                .frame(minHeight: theme.buttonHeight)
                .padding(.vertical, theme.spacingXS)
                .contentShape(Rectangle())
                .animation(.glassAppear, value: missingMark != nil)
            }
            .menuStyle(.button)
            .buttonStyle(FormMenuButtonStyle(actions: formMenu))
            .accessibilityLabel(FormMissingMark.spokenLabel(label, isMissing: missingMark != nil))
            .accessibilityValue(selection.map(title) ?? prompt)
            .accessibilityHint(accessibilityHint)
        }
        .padding(.horizontal, theme.spacingM)
    }
}

// MARK: - Form Menu Button Style
/// Plain label that reports when its menu opens and closes: it counts as pressed for exactly that
/// time. onAppear / onDisappear of the menu content do not work for this, they come only once.
@available(iOS 26.0, *)
private struct FormMenuButtonStyle: ButtonStyle {
    let actions: FormMenuActions

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { _, isOpen in
                isOpen ? actions.opened() : actions.closed()
            }
    }
}

// MARK: - Form Field Background

@available(iOS 26.0, *)
extension View {
    /// Flat gray capsule of a field inside a FormCard, like the track of the segmented controls.
    /// No glass: on the glass card it hardly stands out in light mode and shines like a button in dark mode.
    func formFieldBackground() -> some View {
        background(Color(.tertiarySystemFill), in: Capsule())
    }
}

// MARK: - Form Missing Mark
/// Small orange exclamation mark at a question that still needs an answer
@available(iOS 26.0, *)
struct FormMissingMark: View, Equatable {
    @Environment(\.theme) private var theme

    /// How often the gray Calculate button was tapped: the mark bounces with every further tap
    let attempts: Int

    var body: some View {
        Image(systemName: "exclamationmark.circle.fill")
            .font(theme.headline)
            .foregroundStyle(Color.orange)
            .symbolEffect(.bounce, value: attempts)
            // The spoken label of the question says it
            .accessibilityHidden(true)
            .glassAppear()
    }

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.attempts == rhs.attempts }

    /// "Dispute Type, required field" while the answer is missing
    static func spokenLabel(_ label: String, isMissing: Bool) -> String {
        isMissing ? "\(label), \(LocalizationKeys.Accessibility.requiredField.localized)" : label
    }

    /// VoiceOver says what the marks show, after a tap on the gray Calculate button
    static func announce(_ missingLabels: [String]) {
        guard !missingLabels.isEmpty else { return }
        AccessibilityNotification.Announcement(
            spokenLabel(missingLabels.joined(separator: ", "), isMissing: true)
        ).post()
    }
}
