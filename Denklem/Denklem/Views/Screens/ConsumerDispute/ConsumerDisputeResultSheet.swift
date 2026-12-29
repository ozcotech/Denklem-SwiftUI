//
//  ConsumerDisputeResultSheet.swift
//  Denklem
//
//  Created by ozkan on 13.05.2026.
//
//  Result sheet for the Consumer Dispute mediation fee calculation: the fee, who pays which part of it
//  and what the mediator gets, then the calculation. When the consumer pays there are two views and
//  two results: a card first says why, then each result explains itself (WhyTwoResultsCard).
//

import SwiftUI

@available(iOS 26.0, *)
struct ConsumerDisputeResultSheet: View {

    let result: ConsumerDisputeResult

    @Environment(\.theme) var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @ObservedObject private var localeManager = LocaleManager.shared

    @State private var isExpanded = false
    @State private var revealContent = false
    @State private var showShareSheet = false
    @State private var showOpinionSheet = false

    // MARK: - Body

    var body: some View {
        let _ = localeManager.refreshID

        NavigationStack {
            GeometryReader { geometry in
                ScrollView {
                    VStack(spacing: theme.spacingL) {

                        mainFeeCard

                        if isExpanded {
                            // When the consumer pays, both interpretations matter → a card that says why
                            // there are two results, then both. For the other two answers one card suffices.
                            switch result.paymentResponsibility {
                            case .consumer:
                                revealRow(order: 0) {
                                    WhyTwoResultsCard(text: LocalizationKeys.ConsumerDispute.viewsNote.localized)
                                }
                                .transition(.opacity)

                                interpretationCard(fullFee, baseOrder: 1)
                                    .transition(.opacity)

                                interpretationCard(partialFee, baseOrder: 8)
                                    .transition(.opacity)

                            case .equal:
                                // Equal shares: only the partial fee is shown (Documentation/CALCULATION_RULES.md)
                                interpretationCard(partialFee, baseOrder: 0)
                                    .transition(.opacity)

                            case .seller:
                                // The seller pays everything: nothing the consumer has to pay, so 73/A-3 does
                                // not apply and both interpretations are the same
                                interpretationCard(fullFee, baseOrder: 0)
                                    .transition(.opacity)
                            }

                            calculationInfoCard
                                .transition(.opacity)

                            if !result.bracketSteps.isEmpty {
                                calculationMethodCard
                                    .transition(.opacity)
                            }
                        }
                    }
                    .padding(.horizontal, theme.spacingM)
                    .padding(.bottom, theme.spacingXXL)
                    .frame(minHeight: geometry.size.height, alignment: .top)
                    .contentShape(Rectangle())
                    .onTapGesture { toggleExpansion() }
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .animatedBackground()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(theme.body)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .accessibilityLabel(LocalizationKeys.Accessibility.share.localized)
                    .accessibilityHint(LocalizationKeys.Accessibility.shareHint.localized)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(theme.body)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .accessibilityLabel(LocalizationKeys.Accessibility.done.localized)
                    .accessibilityHint(LocalizationKeys.Accessibility.dismissHint.localized)
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareFileURL])
        }
        .sheet(isPresented: $showOpinionSheet) {
            LegalPDFSheet(pdf: .consumerDisputeOpinion,
                          title: LocalizationKeys.ConsumerDispute.opinionSheetTitle.localized)
        }
        .presentationBackground(.clear)
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .onAppear {
            // Auto-expand on entry so the result is visible without an extra tap.
            // No animation here — animating glass layout expansion looks janky.
            isExpanded = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                revealContent = true
            }
            // Announce the main result for VoiceOver users.
            // Delayed past the sheet's slide-in so it doesn't get clipped by the system's
            // own "sheet opened" announcement.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                let msg = "\(LocalizationKeys.Result.mediationFee.localized): \(LocalizationHelper.formatCurrency(result.totalFee))"
                AccessibilityNotification.Announcement(msg).post()
            }
        }
        .onChange(of: isExpanded) { _, expanded in
            let msg = expanded
                ? LocalizationKeys.Accessibility.detailsExpanded.localized
                : LocalizationKeys.Accessibility.detailsCollapsed.localized
            AccessibilityNotification.Announcement(msg).post()
        }
    }

    private func toggleExpansion() {
        if isExpanded {
            revealContent = false
            withAnimation(.smooth(duration: 0.3)) {
                isExpanded = false
            }
        } else {
            withAnimation(.smooth(duration: 0.3)) {
                isExpanded = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                revealContent = true
            }
        }
    }

    // MARK: - Main Fee Card

    private var mainFeeCard: some View {
        FeeResultCard(
            title: LocalizationKeys.Result.mediationFee.localized,
            formattedAmount: LocalizationHelper.formatCurrency(result.totalFee)
        )
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(LocalizationKeys.Accessibility.expandCollapseHint.localized)
        .accessibilityValue(isExpanded
            ? LocalizationKeys.Accessibility.expanded.localized
            : LocalizationKeys.Accessibility.collapsed.localized)
    }

    // MARK: - Calculation Info Card

    /// The Ministry covers a share of the consumer: there is none when the seller pays the whole fee
    private var hasGovernmentPayment: Bool {
        result.paymentResponsibility != .seller
    }

    /// 2027: half of the fee of two hours, with a note that this will be updated
    private var ministryPaysHalf: Bool {
        hasGovernmentPayment && result.tariffYear.getTariffProtocol().consumerMinistryPaysHalf
    }

    /// Reveal order of the cards below the results
    private var infoOrder: Int { result.hasTwoViews ? 15 : 7 }
    private var methodOrder: Int { infoOrder + 6 }

    private var calculationInfoCard: some View {
        DetailsCard {
            revealRow(order: infoOrder) {
                DetailsCardHeader(title: LocalizationKeys.Result.calculationInfo.localized)
            }

            revealRow(order: infoOrder + 1) {
                DetailRow(
                    label: LocalizationKeys.Result.tariffYear.localized,
                    value: result.tariffYear.displayName
                )
            }

            revealRow(order: infoOrder + 2) {
                VStack(spacing: theme.spacingS) {
                    Divider().background(theme.outline.opacity(0.2))
                    DetailRow(
                        label: LocalizationKeys.Input.agreementAmount.localized,
                        value: LocalizationHelper.formatCurrency(result.agreementAmount)
                    )
                }
            }

            revealRow(order: infoOrder + 3) {
                VStack(spacing: theme.spacingS) {
                    Divider().background(theme.outline.opacity(0.2))
                    DetailRow(
                        label: LocalizationKeys.ConsumerDispute.payerLabel.localized,
                        value: result.paymentResponsibility.displayName
                    )
                }
            }

            if let partyCount = result.partyCount {
                revealRow(order: infoOrder + 4) {
                    VStack(spacing: theme.spacingS) {
                        Divider().background(theme.outline.opacity(0.2))
                        DetailRow(label: partyCountLabel, value: "\(partyCount)")
                    }
                }
            }

            if hasGovernmentPayment {
                revealRow(order: infoOrder + 5) {
                    VStack(spacing: theme.spacingS) {
                        Divider().background(theme.outline.opacity(0.2))
                        DetailRow(
                            label: LocalizationKeys.ConsumerDispute.rowGovernmentPayment.localized,
                            value: LocalizationHelper.formatCurrency(result.governmentPayment)
                        )
                        if let note = result.additionalPartiesNote {
                            ResultNote(text: note)
                        }
                        if ministryPaysHalf {
                            ResultNote(text: LocalizationKeys.ConsumerDispute.ministryMethodNote.localized)
                        }
                    }
                }
            }
        }
    }

    private var partyCountLabel: String {
        result.tariffYear.partyCountLabel(LocalizationKeys.Input.partyCount)
    }

    // MARK: - Interpretation Card

    /// What a result card says: on the screen and in the shared text
    private struct Interpretation {
        let title: String
        /// How the amounts come about
        let text: String
        let amounts: InterpretationResult
        let mediatorLabel: String
        /// nil when nothing has to be proved: the seller pays the whole fee
        let source: String?
        /// Whether the source is the opinion in the app
        var hasDocument = false
    }

    private var fullFee: Interpretation {
        let isSellerPaying = result.paymentResponsibility == .seller
        return Interpretation(
            title: LocalizationKeys.ConsumerDispute.resultFirst.localized,
            text: isSellerPaying
                ? LocalizationKeys.ConsumerDispute.sellerText.localized
                : (ministryPaysHalf ? LocalizationKeys.ConsumerDispute.fullTextHalf : LocalizationKeys.ConsumerDispute.fullText).localized,
            amounts: result.interpretationB,
            mediatorLabel: LocalizationKeys.ConsumerDispute.rowMediatorFull.localized,
            source: isSellerPaying ? nil : LocalizationKeys.ConsumerDispute.fullSource.localized,
            hasDocument: !isSellerPaying
        )
    }

    private var partialFee: Interpretation {
        Interpretation(
            title: LocalizationKeys.ConsumerDispute.resultSecond.localized,
            text: result.paymentResponsibility == .equal
                ? (ministryPaysHalf ? LocalizationKeys.ConsumerDispute.equalTextHalf : LocalizationKeys.ConsumerDispute.equalText).localized
                : (ministryPaysHalf ? LocalizationKeys.ConsumerDispute.partialTextHalf : LocalizationKeys.ConsumerDispute.partialText).localized,
            amounts: result.interpretationA,
            mediatorLabel: LocalizationKeys.ConsumerDispute.rowMediatorPartial.localized,
            source: LocalizationKeys.ConsumerDispute.partialSource.localized
        )
    }

    /// Who pays how much. The seller is left out when the consumer pays the whole fee.
    private func payments(_ amounts: InterpretationResult) -> [(label: String, amount: Double)] {
        var payments = [
            (LocalizationKeys.ConsumerDispute.rowMinistry.localized, amounts.governmentPays),
            (LocalizationKeys.ConsumerDispute.payerConsumer.localized, amounts.consumerPays)
        ]
        if result.paymentResponsibility != .consumer {
            payments.append((LocalizationKeys.ConsumerDispute.payerSeller.localized, amounts.sellerPays))
        }
        return payments
    }

    private func interpretationCard(_ interpretation: Interpretation, baseOrder: Int) -> some View {
        DetailsCard {
            revealRow(order: baseOrder) {
                DetailsCardHeader(title: interpretation.title)
            }

            revealRow(order: baseOrder + 1) {
                ResultExplanation(text: interpretation.text)
            }

            ForEach(Array(payments(interpretation.amounts).enumerated()), id: \.offset) { index, payment in
                revealRow(order: baseOrder + 2 + index) {
                    VStack(spacing: theme.spacingS) {
                        Divider().background(theme.outline.opacity(0.2))
                        DetailRow(
                            label: payment.label,
                            value: LocalizationHelper.formatCurrency(payment.amount)
                        )
                    }
                }
            }

            revealRow(order: baseOrder + 5) {
                VStack(spacing: theme.spacingS) {
                    Divider().background(theme.border)
                    DetailRow(
                        label: interpretation.mediatorLabel,
                        value: LocalizationHelper.formatCurrency(interpretation.amounts.mediatorReceives),
                        isHighlighted: true
                    )
                }
            }

            if let source = interpretation.source {
                revealRow(order: baseOrder + 6) {
                    VStack(spacing: theme.spacingS) {
                        Divider().background(theme.outline.opacity(0.2))
                        ResultSource(text: source)
                        if interpretation.hasDocument {
                            SourceDocumentButton(title: LocalizationKeys.ConsumerDispute.readOpinion.localized) {
                                showOpinionSheet = true
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Calculation Method Card (Bracket Breakdown)

    private var calculationMethodCard: some View {
        DetailsCard {
            revealRow(order: methodOrder) {
                DetailsCardHeader(title: LocalizationKeys.Result.calculationMethod.localized)
            }

            ForEach(Array(result.bracketSteps.enumerated()), id: \.offset) { index, step in
                revealRow(order: methodOrder + 1 + index) {
                    VStack(spacing: theme.spacingS) {
                        if index > 0 {
                            Divider().background(theme.outline.opacity(0.2))
                        }
                        bracketStepRow(step: step, index: index, isLast: step.bracketLimit == Double.infinity)
                    }
                }
            }

            revealRow(order: methodOrder + 1 + result.bracketSteps.count) {
                VStack(spacing: theme.spacingS) {
                    Divider().background(theme.border)
                    DetailRow(
                        label: LocalizationKeys.Result.bracketTotal.localized,
                        value: LocalizationHelper.formatCurrency(result.bracketTotal)
                    )
                    Divider().background(theme.outline.opacity(0.2))
                    DetailRow(
                        label: LocalizationKeys.Result.minimumFee.localized,
                        value: LocalizationHelper.formatCurrency(result.minimumFee)
                    )
                }
            }

            if let note = result.minimumFeeNote {
                revealRow(order: methodOrder + 2 + result.bracketSteps.count) {
                    VStack(spacing: theme.spacingS) {
                        Divider().background(theme.border)
                        ResultNote(text: note)
                    }
                }
            }
        }
    }

    private func bracketStepRow(step: BracketBreakdownStep, index: Int, isLast: Bool) -> some View {
        let tierLabel: String = {
            if index == 0 {
                return "\(LocalizationKeys.Result.firstTier.localized) \(LocalizationHelper.formatCurrency(step.tierAmount))"
            } else if isLast {
                return "\(LocalizationHelper.formatCurrency(step.bracketLowerBound)) \(LocalizationKeys.Result.aboveTier.localized)"
            } else {
                return "\(LocalizationKeys.Result.nextTier.localized) \(LocalizationHelper.formatCurrency(step.tierAmount))"
            }
        }()

        return HStack {
            Text(tierLabel)
                .font(theme.footnote)
                .foregroundStyle(theme.textSecondary)
            Spacer()
            Text("× %\(LocalizationHelper.formatRate(step.rate)) = \(LocalizationHelper.formatCurrency(step.calculatedFee))")
                .font(theme.footnote)
                .fontWeight(.medium)
                .foregroundStyle(theme.textPrimary)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Reveal Row Helper

    @ViewBuilder
    private func revealRow<Content: View>(order: Int, @ViewBuilder content: () -> Content) -> some View {
        content()
            .opacity(revealContent ? 1 : 0)
            .animation(.easeOut(duration: 0.35).delay(Double(order) * 0.05), value: revealContent)
    }

    // MARK: - Share Text

    var shareText: String {
        var lines: [String] = []
        let payer = result.paymentResponsibility.displayName

        lines.append("\(LocalizationKeys.Result.mediationFee.localized):")
        lines.append(LocalizationHelper.formatCurrency(result.totalFee))
        lines.append("")

        // Mirror the on-screen layout: both results with the reason when the consumer pays, else one
        switch result.paymentResponsibility {
        case .consumer:
            lines.append(LocalizationKeys.Result.twoViewsTitle.localized)
            lines.append(LocalizationKeys.ConsumerDispute.viewsNote.localized)
            lines.append("")
            append(fullFee, to: &lines)
            append(partialFee, to: &lines)
        case .equal:
            append(partialFee, to: &lines)
        case .seller:
            append(fullFee, to: &lines)
        }

        lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
        lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(result.tariffYear.displayName)")
        lines.append("\(LocalizationKeys.Input.agreementAmount.localized): \(LocalizationHelper.formatCurrency(result.agreementAmount))")
        lines.append("\(LocalizationKeys.ConsumerDispute.payerLabel.localized) \(payer)")
        if let partyCount = result.partyCount {
            lines.append("\(partyCountLabel): \(partyCount)")
        }
        if hasGovernmentPayment {
            lines.append("\(LocalizationKeys.ConsumerDispute.rowGovernmentPayment.localized): \(LocalizationHelper.formatCurrency(result.governmentPayment))")
        }
        if let note = result.additionalPartiesNote {
            lines.append(note)
        }
        if ministryPaysHalf {
            lines.append(LocalizationKeys.ConsumerDispute.ministryMethodNote.localized)
        }
        lines.append("")

        lines.append(LocalizationKeys.General.calculatedWithDenklem.localized)

        return lines.joined(separator: "\n")
    }

    private func append(_ interpretation: Interpretation, to lines: inout [String]) {
        lines.append("\(interpretation.title):")
        lines.append(interpretation.text)
        for payment in payments(interpretation.amounts) {
            lines.append("\(payment.label): \(LocalizationHelper.formatCurrency(payment.amount))")
        }
        lines.append("\(interpretation.mediatorLabel): \(LocalizationHelper.formatCurrency(interpretation.amounts.mediatorReceives))")
        if let source = interpretation.source {
            lines.append(source)
        }
        lines.append("")
    }

    private var shareFileURL: URL {
        ShareTextFile.url(for: shareText, name: "Denklem_ConsumerDispute")
    }
}

// MARK: - Preview

#if DEBUG
@available(iOS 26.0, *)
#Preview {
    let sample = ConsumerDisputeResult(
        agreementAmount: 14000,
        tariffYear: .year2026,
        paymentResponsibility: .consumer,
        partyCount: nil,
        totalFee: 9000,
        governmentPayment: 2000,
        consumerShareNormal: 4500,
        sellerShareNormal: 4500,
        interpretationA: InterpretationResult(
            consumerPays: 4500,
            sellerPays: 0,
            governmentPays: 2000,
            mediatorReceives: 6500
        ),
        interpretationB: InterpretationResult(
            consumerPays: 7000,
            sellerPays: 0,
            governmentPays: 2000,
            mediatorReceives: 9000
        ),
        bracketSteps: [],
        bracketTotal: 840,
        minimumFee: 9000,
        usedMinimumFee: true
    )
    return ConsumerDisputeResultSheet(result: sample)
        .injectTheme(LightTheme())
}
#endif
