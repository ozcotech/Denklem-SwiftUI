//
//  ConsumerDisputeViewModel.swift
//  Denklem
//
//  Created by ozkan on 13.05.2026.
//
//  Calculation logic for the consumer dispute mediation fee feature.
//  Produces a ConsumerDisputeResult containing the total bracket fee, the
//  Ministry of Justice subsidy (73/A-3), and both legal interpretations (A & B).
//

import Foundation
import Combine

@available(iOS 26.0, *)
@MainActor
final class ConsumerDisputeViewModel: ObservableObject {

    // MARK: - Inputs

    // Tapped answers (tariff year, payer, party count) update a fee on the screen,
    // every other change hides it.

    /// Tariff year selected by the user
    @Published var selectedYear: TariffYear {
        didSet {
            guard oldValue != selectedYear else { return }
            partyCountText = selectedYear.adjustedPartyCount(partyCountText)
            updateResult()
        }
    }

    /// Settlement amount entered by the user (raw text from the input field)
    @Published var amountText: String = "" {
        didSet { if oldValue != amountText { invalidateResult() } }
    }

    /// Who covers the mediation fee. Starts with .equal: unless agreed otherwise,
    /// the parties share the fee equally (Law 6325, Art. 7/2 and 18/A-12).
    /// The total fee is the same for every answer, only the shares in the details differ.
    @Published var paymentResponsibility: PaymentResponsibility = .equal {
        didSet { if oldValue != paymentResponsibility { updateResult() } }
    }

    /// Party count input, starts with two. No amount depends on it: from the third party on the details have a note.
    @Published var partyCountText: String = String(ValidationConstants.PartyCount.minimum) {
        didSet { if oldValue != partyCountText { updateResult() } }
    }

    // MARK: - Outputs

    /// Latest result, shown below the Calculate button. Another amount clears it.
    @Published var calculationResult: ConsumerDisputeResult?

    /// Shows the details sheet (opened from the result under the Calculate button)
    @Published var showResults: Bool = false

    /// True while calculate() is running (kept for parity with other VMs; calc is synchronous so flips briefly)
    @Published var isLoading: Bool = false

    /// User-facing validation/error message, displayed in an ErrorBanner
    @Published var errorMessage: String?

    // MARK: - Init

    /// Keeps typed amounts right when the app language changes
    private var languageObserver: AnyCancellable?

    init(selectedYear: TariffYear) {
        self.selectedYear = selectedYear
        languageObserver = AmountFormatter.onLanguageChange { [weak self] convert in
            guard let self else { return }
            amountText = convert(amountText)
        }
    }

    // MARK: - Computed

    /// Available tariff years for selection
    var availableYears: [TariffYear] { TariffYear.allCases }

    /// Localized screen title
    var screenTitle: String {
        LocalizationKeys.DisputeType.consumer.localized
    }

    /// Whether the Calculate button should be enabled
    var canCalculate: Bool {
        parsedAmount != nil && !isLoading && (!asksPartyCount || parsedPartyCount != nil)
    }

    /// Only for the note on additional parties: not until 2026, when they had no amount of their own, and not
    /// when the seller pays everything, because then the Ministry pays nothing
    var asksPartyCount: Bool {
        selectedYear.countsReachedParties && paymentResponsibility != .seller
    }

    /// Party count input label
    var partyCountLabel: String {
        selectedYear.partyCountLabel(LocalizationKeys.Input.partyCount)
    }

    /// The typed party count, nil outside the limits
    private var parsedPartyCount: Int? {
        Int(partyCountText).flatMap { selectedYear.partyCountLimits.contains($0) ? $0 : nil }
    }

    /// How often Calculate was tapped while the amount was missing; from the first time on it is marked
    @Published private(set) var incompleteAttempts = 0

    func markMissingAnswers() {
        incompleteAttempts += 1
    }

    /// Marked after a tap on the gray Calculate button, until an amount is typed
    var isAmountMissing: Bool {
        incompleteAttempts > 0 && parsedAmount == nil
    }

    /// Parsed numeric amount from `amountText`, respecting the user's current locale
    /// (TR uses "," as decimal separator, EN uses ".").
    private var parsedAmount: Double? {
        let locale = LocaleManager.shared.currentLocale
        let decimalSeparator = locale.decimalSeparator ?? ","
        let groupingSeparator = locale.groupingSeparator ?? "."

        let cleaned = amountText
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")

        guard let value = Double(cleaned), value >= ValidationConstants.Amount.minimum else {
            return nil
        }
        return value
    }

    // MARK: - Public API

    /// Runs the calculation and, on success, sets `calculationResult`; the view shows it under the Calculate button
    func calculate() {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }

        guard let amount = parsedAmount else {
            errorMessage = LocalizationKeys.Validation.invalidAmount.localized
            return
        }

        let partyCount = asksPartyCount ? parsedPartyCount : nil
        guard partyCount != nil || !asksPartyCount else {
            errorMessage = LocalizationKeys.Validation.invalidPartyCount.localized
            return
        }

        let tariff = selectedYear.getTariffProtocol()
        let result = compute(amount: amount, partyCount: partyCount, tariff: tariff)

        calculationResult = result
    }

    /// Live-formats the amount input with locale-aware thousand separators while typing
    func formatAmountInput(previous: String = "") {
        AmountFormatter.format(&amountText, previous: previous)
    }

    /// Formats party count input as user types: digits only, no 0 at the start, at most four digits
    func formatPartyCountInput() {
        let digits = partyCountText.filter { $0.isNumber }.drop { $0 == "0" }
        partyCountText = String(digits.prefix(4))
    }

    /// A tapped answer updates a fee that is on the screen, without another tap on Calculate.
    /// Without a fee nothing is calculated: the first one always comes from the button.
    private func updateResult() {
        let hadResult = calculationResult != nil
        invalidateResult()
        if hadResult, canCalculate { calculate() }
    }

    /// The fee on the screen belongs to the answers before the change
    private func invalidateResult() {
        calculationResult = nil
        errorMessage = nil
        showResults = false
    }

    // MARK: - Calculation

    /// Builds the full ConsumerDisputeResult for an already-validated amount.
    /// Pure function; safe to call from previews/tests.
    /// - Parameter partyCount: only kept for the note, nil when it is not asked
    private func compute(amount: Double, partyCount: Int?, tariff: TariffProtocol) -> ConsumerDisputeResult {
        let consumerKey = DisputeConstants.DisputeTypeKeys.consumer

        // 1) Total mediation fee — Second Part bracket calculation on the settlement amount.
        //    partyCount is irrelevant for the bracket math (see Documentation/CALCULATION_RULES.md,
        //    "Consumer disputes"); we pass the statutory 2-party assumption used for the subsidy.
        let breakdown = tariff.calculateAgreementFeeWithBreakdown(
            disputeType: consumerKey,
            amount: amount,
            partyCount: 2
        )
        let totalFee = breakdown.fee

        // 2) Government subsidy ceiling under 6502/73A-3 — always 2 hourly rates,
        //    fixed at 1 consumer side + 1 seller side regardless of actual party count.
        let governmentPayment = tariff.getHourlyRate(for: consumerKey) * 2.0

        // 3) Equal-split reference shares (used by Interpretation B math)
        let consumerShare = totalFee / 2.0
        let sellerShare = totalFee / 2.0

        // 4) Both interpretations
        let interpretationA = computeInterpretationA(
            totalFee: totalFee,
            sellerShare: sellerShare,
            governmentPayment: governmentPayment
        )
        let interpretationB = computeInterpretationB(
            totalFee: totalFee,
            consumerShare: consumerShare,
            sellerShare: sellerShare,
            governmentPayment: governmentPayment
        )

        return ConsumerDisputeResult(
            agreementAmount: amount,
            tariffYear: selectedYear,
            paymentResponsibility: paymentResponsibility,
            partyCount: partyCount,
            totalFee: totalFee,
            governmentPayment: governmentPayment,
            consumerShareNormal: consumerShare,
            sellerShareNormal: sellerShare,
            interpretationA: interpretationA,
            interpretationB: interpretationB,
            bracketSteps: breakdown.bracketSteps,
            bracketTotal: breakdown.bracketTotal,
            minimumFee: breakdown.minimumFee,
            usedMinimumFee: breakdown.usedMinimumFee
        )
    }

    /// Interpretation A — broad / consumer-favourable.
    /// The consumer's own share obligation is treated as fully waived by 73/A-3.
    /// When the consumer is responsible, they only owe the seller's share; the government
    /// covers up to 2 hourly rates and the mediator may receive less than the total fee.
    private func computeInterpretationA(
        totalFee: Double,
        sellerShare: Double,
        governmentPayment: Double
    ) -> InterpretationResult {
        switch paymentResponsibility {
        case .consumer:
            return InterpretationResult(
                consumerPays: sellerShare,
                sellerPays: 0,
                governmentPays: governmentPayment,
                mediatorReceives: sellerShare + governmentPayment
            )
        case .equal:
            return InterpretationResult(
                consumerPays: 0,
                sellerPays: sellerShare,
                governmentPays: governmentPayment,
                mediatorReceives: sellerShare + governmentPayment
            )
        case .seller:
            // Seller pays everything → consumer has no obligation → 73/A-3 doesn't trigger.
            return InterpretationResult(
                consumerPays: 0,
                sellerPays: totalFee,
                governmentPays: 0,
                mediatorReceives: totalFee
            )
        }
    }

    /// Interpretation B — narrow / mediator-favourable.
    /// 73/A-3 only caps what the Ministry pays; the consumer still owes the remainder of their share.
    /// Endorsed by the Ministry's advisory opinion of 22.09.2023.
    private func computeInterpretationB(
        totalFee: Double,
        consumerShare: Double,
        sellerShare: Double,
        governmentPayment: Double
    ) -> InterpretationResult {
        switch paymentResponsibility {
        case .consumer:
            let consumerPays = max(0, totalFee - governmentPayment)
            return InterpretationResult(
                consumerPays: consumerPays,
                sellerPays: 0,
                governmentPays: governmentPayment,
                mediatorReceives: consumerPays + governmentPayment
            )
        case .equal:
            let consumerPays = max(0, consumerShare - governmentPayment)
            return InterpretationResult(
                consumerPays: consumerPays,
                sellerPays: sellerShare,
                governmentPays: governmentPayment,
                mediatorReceives: consumerPays + sellerShare + governmentPayment
            )
        case .seller:
            return InterpretationResult(
                consumerPays: 0,
                sellerPays: totalFee,
                governmentPays: 0,
                mediatorReceives: totalFee
            )
        }
    }

}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension ConsumerDisputeViewModel {
    static var preview: ConsumerDisputeViewModel {
        ConsumerDisputeViewModel(selectedYear: .year2026)
    }
}
#endif
