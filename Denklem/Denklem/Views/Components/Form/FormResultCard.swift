//
//  FormResultCard.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Form Result Card
/// Calculated fee under the Calculate button; the amount rolls in. Everything starts on the left,
/// like the questions above it.
/// The whole card is the button that opens the details, the row below the amount says so.
/// Usually one fee; two when the answers ask for two fees that have no total, or when there are
/// two views on the fee. `note` says what the details explain.
@available(iOS 26.0, *)
struct FormResultCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let fees: [(title: String, amount: Double)]
    /// Short explanation in the row that opens the details
    let note: String?
    /// VoiceOver says a new fee; off for the picture of this card in the introduction
    let announcesFees: Bool
    let action: () -> Void

    init(fees: [(title: String, amount: Double)], note: String? = nil, announcesFees: Bool = true,
         action: @escaping () -> Void) {
        self.fees = fees
        self.note = note
        self.announcesFees = announcesFees
        self.action = action
    }

    init(title: String, amount: Double, note: String? = nil, announcesFees: Bool = true,
         action: @escaping () -> Void) {
        self.init(fees: [(title, amount)], note: note, announcesFees: announcesFees, action: action)
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                ForEach(fees, id: \.title) { fee in
                    VStack(alignment: .leading, spacing: theme.spacingXS) {
                        Text(fee.title)
                            .font(theme.subheadline)
                            .foregroundStyle(theme.textSecondary)

                        RollingAmountText(amount: fee.amount)
                            .font(theme.feeAmount)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .accentText()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)

                    Divider()
                }

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizationKeys.Result.details.localized)
                            .font(theme.body)
                            .foregroundStyle(theme.textPrimary)

                        if let note {
                            Text(note)
                                .font(theme.footnote)
                                .foregroundStyle(theme.textSecondary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(.vertical, note == nil ? 0 : 12)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(theme.footnote)
                        .fontWeight(.semibold)
                        .accentText()
                }
                .frame(minHeight: 44)
            }
            .padding(.horizontal, theme.spacingM)
            .contentShape(Rectangle())
        }
        // Plain: the glass belongs to the card; dims a little while pressed
        .buttonStyle(.plain)
        .glassEffect(isAnimatedBackground ? .clear : .regular,
                     in: RoundedRectangle(cornerRadius: theme.cornerRadiusXXL, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint(LocalizationKeys.Accessibility.expandCollapseHint.localized)
        // The card appears below the button that was just tapped, and its fee can change with an
        // answer above it: VoiceOver says the fee
        .onAppear { announceFees() }
        .onChange(of: fees.map(\.amount)) { announceFees() }
    }

    private func announceFees() {
        guard announcesFees else { return }
        let spokenFees = fees.map { "\($0.title): \(LocalizationHelper.formatCurrency($0.amount))" }
        AccessibilityNotification.Announcement(spokenFees.joined(separator: ", ")).post()
    }
}

// MARK: - Reveal

@available(iOS 26.0, *)
extension ScrollViewProxy {

    /// Scrolls the result (id "feeResult") into view when it does not fit, e.g. on small phones.
    /// Waits for the keyboard to leave: before that the visible part is still short.
    @MainActor
    func revealFeeResult() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            withAnimation(.smooth(duration: 0.35)) {
                scrollTo("feeResult")
            }
        }
    }
}
