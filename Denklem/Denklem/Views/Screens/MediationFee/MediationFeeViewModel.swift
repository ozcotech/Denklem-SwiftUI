//
//  MediationFeeViewModel.swift
//  Denklem
//
//  Created by ozkan on 12.02.2026.
//

import SwiftUI
import Combine

// MARK: - Agreement Selection Type
/// Agreement status options for mediation fee calculation
enum AgreementSelectionType: String, CaseIterable, Identifiable {
    case agreed          // Agreement reached
    case notAgreed       // Agreement not reached

    var id: String { rawValue }

    /// Localized display name
    var displayName: String {
        switch self {
        case .agreed:
            return LocalizationKeys.AgreementStatus.agreed.localized
        case .notAgreed:
            return LocalizationKeys.AgreementStatus.notAgreed.localized
        }
    }

    /// Display name that fits half of a segmented control in every language
    var shortName: String {
        switch self {
        case .agreed:
            return LocalizationKeys.AgreementStatus.Short.agreed.localized
        case .notAgreed:
            return LocalizationKeys.AgreementStatus.Short.notAgreed.localized
        }
    }

    /// System image name
    var systemImage: String {
        switch self {
        case .agreed:
            return "checkmark"
        case .notAgreed:
            return "xmark"
        }
    }

    /// Icon color
    var iconColor: Color {
        switch self {
        case .agreed:
            return .green
        case .notAgreed:
            return .red
        }
    }
}

// MARK: - Focus Field
/// Focus field enum for keyboard handling
enum MediationFeeFocusedField: Hashable {
    case amount
    case partyCount
}

// MARK: - Mediation Fee ViewModel
/// Unified ViewModel combining dispute type selection and input fields
/// Replaces DisputeTypeViewModel + InputViewModel
@available(iOS 26.0, *)
@MainActor
final class MediationFeeViewModel: ObservableObject {

    // MARK: - Published Properties

    // Tapped answers (tariff year, agreement, dispute type, party count) update a fee on the
    // screen as long as the form is complete, every other change hides it.

    /// Selected tariff year
    @Published var selectedYear: TariffYear {
        didSet {
            guard oldValue != selectedYear else { return }
            partyCountText = selectedYear.adjustedPartyCount(partyCountText)
            updateResult()
        }
    }

    /// Whether the dispute is monetary
    @Published var isMonetary: Bool

    /// Selected agreement status
    @Published var selectedAgreement: AgreementSelectionType = .agreed {
        didSet { if oldValue != selectedAgreement { updateResult() } }
    }

    /// Selected dispute type from dropdown
    @Published var selectedDisputeType: DisputeType? {
        didSet { if oldValue != selectedDisputeType { updateResult() } }
    }

    /// Dispute amount input (for agreement cases)
    @Published var amountText: String = "" {
        didSet { if oldValue != amountText { invalidateResult() } }
    }

    /// Party count input (for non-agreement cases), starts at the legal minimum
    @Published var partyCountText: String = MediationFeeViewModel.initialPartyCount {
        didSet { if oldValue != partyCountText { updateResult() } }
    }

    private static let initialPartyCount = String(ValidationConstants.PartyCount.minimum)

    /// Show result sheet
    @Published var showResult: Bool = false

    /// Calculation result
    @Published var calculationResult: CalculationResult?

    /// Error message if calculation fails
    @Published var errorMessage: String?

    /// Loading state
    @Published var isCalculating: Bool = false

    // MARK: - Computed Properties

    /// Whether parties have reached an agreement
    var hasAgreement: Bool {
        selectedAgreement == .agreed
    }

    /// Whether the fee depends on the agreement amount (only monetary agreements)
    private var requiresAmount: Bool {
        isMonetary && hasAgreement
    }

    /// Whether amount input should be visible
    var showAmountInput: Bool {
        requiresAmount
    }

    /// Whether party count input should be visible
    var showPartyCountInput: Bool {
        !hasAgreement
    }

    /// Whether the fee of the selected tariff depends on the dispute type; if not, there is no such question
    var asksDisputeType: Bool {
        selectedYear.getTariffProtocol().distinguishesDisputeTypes
    }

    /// Whether calculate button is enabled
    var isCalculateButtonEnabled: Bool {
        guard !asksDisputeType || selectedDisputeType != nil else { return false }
        if requiresAmount {
            return !amountText.isEmpty
        }
        // Non-monetary agreement: always the minimum fee, nothing else to ask
        return hasAgreement || isPartyCountValid
    }

    /// Whether the typed party count is within the legal limits
    private var isPartyCountValid: Bool {
        guard let count = Int(partyCountText) else { return false }
        return selectedYear.partyCountLimits.contains(count)
    }

    /// How often Calculate was tapped while an answer was missing; from the first time on every
    /// missing answer is marked
    @Published private(set) var incompleteAttempts = 0

    func markMissingAnswers() {
        incompleteAttempts += 1
    }

    /// The dispute type is easily overlooked: marked as soon as the question below it is answered,
    /// or after a tap on the gray Calculate button. An untouched form shows no marks.
    var isDisputeTypeMissing: Bool {
        guard asksDisputeType, selectedDisputeType == nil else { return false }
        let hasAnsweredNextQuestion = requiresAmount
            ? !amountText.isEmpty
            : !hasAgreement && partyCountText != Self.initialPartyCount
        return incompleteAttempts > 0 || hasAnsweredNextQuestion
    }

    /// The amount is the last question: marked only after a tap on the gray Calculate button
    var isAmountMissing: Bool {
        requiresAmount && amountText.isEmpty && incompleteAttempts > 0
    }

    /// Available dispute types for selection
    var availableDisputeTypes: [DisputeType] {
        [
            .workerEmployer,
            .commercial,
            .consumer,
            .rent,
            .partnershipDissolution,
            .condominium,
            .neighbor,
            .agriculturalProduction,
            .family,
            .other
        ]
    }

    /// Available tariff years for selection
    var availableYears: [TariffYear] {
        TariffYear.allCases
    }

    /// Screen title
    var screenTitle: String {
        LocalizationKeys.ScreenTitle.mediationFee.localized
    }

    /// Amount input label
    var amountLabel: String {
        LocalizationKeys.Input.agreementAmount.localized
    }

    /// Party count input label
    var partyCountLabel: String {
        selectedYear.partyCountLabel(LocalizationKeys.Input.partyCount)
    }

    /// Calculate button text
    var calculateButtonText: String {
        LocalizationKeys.General.calculate.localized
    }

    // MARK: - Initialization

    /// Keeps typed amounts right when the app language changes
    private var languageObserver: AnyCancellable?

    init(selectedYear: TariffYear, isMonetary: Bool = true) {
        self.selectedYear = selectedYear
        self.isMonetary = isMonetary
        languageObserver = AmountFormatter.onLanguageChange { [weak self] convert in
            guard let self else { return }
            amountText = convert(amountText)
        }
    }

    /// Resets form fields when monetary/non-monetary mode changes
    func resetFormForModeChange() {
        // First: without a fee on the screen the resets below calculate nothing
        invalidateResult()
        selectedAgreement = .agreed
        selectedDisputeType = nil
        amountText = ""
        partyCountText = Self.initialPartyCount
        incompleteAttempts = 0
    }

    // MARK: - Public Methods

    /// Formats currency input as user types with locale-aware thousand separators and decimals
    func formatAmountInput(previous: String = "") {
        AmountFormatter.format(&amountText, previous: previous)
    }

    /// Formats party count input as user types: digits only, no 0 at the start, at most four digits
    func formatPartyCountInput() {
        let digits = partyCountText.filter { $0.isNumber }.drop { $0 == "0" }
        partyCountText = String(digits.prefix(4))
    }

    /// Performs calculation and shows result
    func calculate() {
        // Clear previous error
        errorMessage = nil
        isCalculating = true

        // An answer for another tariff stays selected, but does not count when the question is not asked
        guard let disputeType = asksDisputeType ? selectedDisputeType : .other else {
            isCalculating = false
            return
        }

        // Parse party count (only required for non-agreement cases)
        let partyCount: Int
        if hasAgreement {
            // Party count is irrelevant for agreement cases (Art. 7)
            partyCount = ValidationConstants.PartyCount.minimum
        } else {
            guard let parsed = Int(partyCountText), parsed >= selectedYear.partyCountLimits.lowerBound else {
                errorMessage = LocalizationKeys.Validation.invalidPartyCount.localized
                isCalculating = false
                return
            }
            partyCount = parsed
        }

        // Parse amount for monetary agreement cases
        let amount: Double?
        if requiresAmount {
            let locale = LocaleManager.shared.currentLocale
            let decimalSeparator = locale.decimalSeparator ?? ","
            let groupingSeparator = locale.groupingSeparator ?? "."

            let cleanedAmount = amountText
                .replacingOccurrences(of: groupingSeparator, with: "")
                .replacingOccurrences(of: decimalSeparator, with: ".")

            guard let parsedAmount = Double(cleanedAmount),
                  parsedAmount >= ValidationConstants.Amount.minimum else {
                errorMessage = LocalizationKeys.Validation.invalidAmount.localized
                isCalculating = false
                return
            }
            amount = parsedAmount
        } else {
            amount = nil
        }

        // Create calculation input
        let calculationType: CalculationType = requiresAmount ? .monetary : .nonMonetary
        let agreementStatus: AgreementStatus = hasAgreement ? .agreed : .notAgreed

        let inputResult = CalculationInput.create(
            disputeType: disputeType,
            calculationType: calculationType,
            agreementStatus: agreementStatus,
            partyCount: partyCount,
            tariffYear: selectedYear,
            disputeAmount: amount
        )

        // Handle input creation result
        let input: CalculationInput
        switch inputResult {
        case .success(let validInput):
            input = validInput
        case .failure(let validationError):
            errorMessage = validationError.errorMessage ?? LocalizationKeys.ErrorMessage.calculationFailed.localized
            isCalculating = false
            return
        }

        // Perform calculation
        let result = TariffCalculator.calculateFee(input: input)

        // Handle result
        if result.isSuccess {
            calculationResult = result
            isCalculating = false
        } else {
            errorMessage = result.errorMessage ?? LocalizationKeys.ErrorMessage.calculationFailed.localized
            isCalculating = false
        }
    }

    // MARK: - Private Methods

    /// A tapped answer updates a fee that is on the screen, without another tap on Calculate.
    /// Without a fee nothing is calculated: the first one always comes from the button.
    private func updateResult() {
        let hadResult = calculationResult != nil
        invalidateResult()
        guard hadResult, isCalculateButtonEnabled else { return }
        calculate()
        // An amount like "0", typed earlier and shown again: the button says what is wrong, not the tap
        if calculationResult == nil { invalidateResult() }
    }

    /// Hides a result or an error that no longer matches the selected parameters
    private func invalidateResult() {
        calculationResult = nil
        errorMessage = nil
        showResult = false
    }
}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension MediationFeeViewModel {
    static var preview: MediationFeeViewModel {
        MediationFeeViewModel(selectedYear: .year2026)
    }
}
#endif
