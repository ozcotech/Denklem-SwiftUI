//
//  AttorneyFeeViewModel.swift
//  Denklem
//
//  Created by ozkan on 12.02.2026.
//

import SwiftUI
import Combine

// MARK: - Attorney Fee Dispute Type
/// Dispute type options for attorney fee calculation
enum AttorneyFeeDisputeType: String, CaseIterable, Identifiable {
    case monetary           // Dispute with monetary subject
    case nonMonetary        // Dispute with non-monetary subject

    var id: String { rawValue }

    /// Localized display name
    var displayName: String {
        switch self {
        case .monetary:
            return LocalizationKeys.AttorneyFee.monetaryType.localized
        case .nonMonetary:
            return LocalizationKeys.AttorneyFee.nonMonetaryType.localized
        }
    }

    /// System image name
    var systemImage: String {
        switch self {
        case .monetary:
            return "turkishlirasign.circle.fill"
        case .nonMonetary:
            return "doc.text.fill"
        }
    }

    /// Icon color
    var iconColor: Color {
        switch self {
        case .monetary:
            return .green
        case .nonMonetary:
            return .blue
        }
    }
}

// MARK: - Attorney Fee Agreement Status
/// Agreement status options for attorney fee calculation
enum AttorneyFeeAgreementStatus: String, CaseIterable, Identifiable {
    case agreed             // Agreement
    case notAgreed          // No agreement

    var id: String { rawValue }

    /// Localized display name
    var displayName: String {
        switch self {
        case .agreed:
            return LocalizationKeys.AttorneyFee.agreed.localized
        case .notAgreed:
            return LocalizationKeys.AttorneyFee.notAgreed.localized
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
            return "checkmark.circle.fill"
        case .notAgreed:
            return "xmark.circle.fill"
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
enum AttorneyFeeFocusedField: Hashable {
    case amount
}

// MARK: - Attorney Fee ViewModel
/// Unified ViewModel combining type selection and input fields
/// Replaces AttorneyFeeTypeViewModel + AttorneyFeeInputViewModel
@available(iOS 26.0, *)
@MainActor
final class AttorneyFeeViewModel: ObservableObject {

    // MARK: - Published Properties

    // Tapped answers (tariff year, court) update a fee on the screen,
    // every other change hides it.

    /// Selected attorney fee tariff year (independent of the mediation tariff year)
    @Published var selectedYear: AttorneyFeeTariffYear {
        didSet { if oldValue != selectedYear { updateResult() } }
    }

    /// Selected dispute type (Monetary/Non-Monetary)
    @Published var selectedDisputeType: AttorneyFeeDisputeType? = .monetary {
        didSet { if oldValue != selectedDisputeType { incompleteAttempts = 0; invalidateResult() } }
    }

    /// Selected agreement status (Agreement/No Agreement)
    @Published var selectedAgreementStatus: AttorneyFeeAgreementStatus? = .agreed {
        didSet { if oldValue != selectedAgreementStatus { incompleteAttempts = 0; invalidateResult() } }
    }

    /// Amount input (agreement amount or claim amount)
    @Published var amountText: String = "" {
        didSet { if oldValue != amountText { invalidateResult() } }
    }

    /// Selected court type (for non-monetary agreement)
    @Published var selectedCourtType: AttorneyFeeConstants.CourtType? {
        didSet { if oldValue != selectedCourtType { updateResult() } }
    }

    /// Show result sheet
    @Published var showResult: Bool = false

    /// Calculation result
    @Published var calculationResult: AttorneyFeeResult?

    /// Error message if calculation fails
    @Published var errorMessage: String?

    /// Loading state
    @Published var isCalculating: Bool = false

    // MARK: - Computed Properties

    /// Whether the dispute is monetary
    var isMonetary: Bool {
        selectedDisputeType == .monetary
    }

    /// Whether parties have reached an agreement
    var hasAgreement: Bool {
        selectedAgreementStatus == .agreed
    }

    /// Whether amount input should be visible (monetary disputes only)
    var showAmountInput: Bool {
        isMonetary && selectedDisputeType != nil && selectedAgreementStatus != nil
    }

    /// Whether court type picker should be visible (non-monetary + agreement)
    var showCourtTypePicker: Bool {
        !isMonetary && hasAgreement && selectedDisputeType != nil && selectedAgreementStatus != nil
    }

    /// Whether calculate button is enabled
    var isCalculateButtonEnabled: Bool {
        guard selectedDisputeType != nil, selectedAgreementStatus != nil else { return false }

        if isMonetary {
            // Monetary: always needs amount (agreement or claim)
            return !amountText.isEmpty
        } else if hasAgreement {
            // Non-monetary + agreement: needs court type
            return selectedCourtType != nil
        } else {
            // Non-monetary + no agreement: always enabled (fixed fee)
            return true
        }
    }

    /// How often Calculate was tapped while an answer was missing; from the first time on the
    /// missing answer is marked. Starts again with another question.
    @Published private(set) var incompleteAttempts = 0

    func markMissingAnswers() {
        incompleteAttempts += 1
    }

    var isAmountMissing: Bool {
        showAmountInput && amountText.isEmpty && incompleteAttempts > 0
    }

    var isCourtTypeMissing: Bool {
        showCourtTypePicker && selectedCourtType == nil && incompleteAttempts > 0
    }

    /// Screen title
    var screenTitle: String {
        LocalizationKeys.AttorneyFee.typeScreenTitle.localized
    }

    /// Available attorney fee tariff years
    var availableYears: [AttorneyFeeTariffYear] {
        AttorneyFeeTariffYear.allCases
    }

    /// Available court types
    var availableCourtTypes: [AttorneyFeeConstants.CourtType] {
        AttorneyFeeConstants.CourtType.allCases
    }

    /// What the amount is: the agreement, or the claim when there is no agreement
    var amountLabel: String {
        hasAgreement
            ? LocalizationKeys.AttorneyFee.agreementAmount.localized
            : LocalizationKeys.AttorneyFee.claimAmount.localized
    }

    /// Returns the tariff year as Int for calculations
    var tariffYearInt: Int {
        selectedYear.rawValue
    }

    // MARK: - Initialization

    /// Keeps typed amounts right when the app language changes
    private var languageObserver: AnyCancellable?

    /// - Parameter selectedYear: Defaults to the attorney fee tariff in force today
    init(selectedYear: AttorneyFeeTariffYear = .current) {
        self.selectedYear = selectedYear
        languageObserver = AmountFormatter.onLanguageChange { [weak self] convert in
            guard let self else { return }
            amountText = convert(amountText)
        }
    }

    // MARK: - Public Methods

    /// Formats currency input as user types
    func formatAmountInput(previous: String = "") {
        AmountFormatter.format(&amountText, previous: previous)
    }

    /// Selects a court type
    func selectCourtType(_ courtType: AttorneyFeeConstants.CourtType) {
        selectedCourtType = courtType
    }

    /// Performs calculation and shows result
    func calculate() {
        errorMessage = nil
        isCalculating = true

        guard selectedDisputeType != nil, selectedAgreementStatus != nil else {
            isCalculating = false
            return
        }

        if !isMonetary && !hasAgreement {
            // Non-monetary + No Agreement: fixed fee (no input needed)
            calculateNoAgreementFixedFee()
            return
        }

        // Parse amount for monetary disputes
        var agreementAmount: Double? = nil
        if isMonetary {
            let locale = LocaleManager.shared.currentLocale
            let decimalSeparator = locale.decimalSeparator ?? ","
            let groupingSeparator = locale.groupingSeparator ?? "."

            let cleanedAmount = amountText
                .replacingOccurrences(of: groupingSeparator, with: "")
                .replacingOccurrences(of: decimalSeparator, with: ".")

            guard let parsedAmount = Double(cleanedAmount),
                  parsedAmount >= AttorneyFeeConstants.minimumAmount else {
                errorMessage = LocalizationKeys.Validation.invalidAgreementAmount.localized
                isCalculating = false
                return
            }

            guard parsedAmount <= AttorneyFeeConstants.maximumAmount else {
                errorMessage = LocalizationKeys.Validation.Amount.max.localized
                isCalculating = false
                return
            }

            agreementAmount = parsedAmount
        }

        // Validate court type for non-monetary agreement
        if !isMonetary && hasAgreement && selectedCourtType == nil {
            errorMessage = LocalizationKeys.Validation.missingCourtType.localized
            isCalculating = false
            return
        }

        // Create input and calculate
        let input = AttorneyFeeInput(
            isMonetary: isMonetary,
            hasAgreement: hasAgreement,
            agreementAmount: agreementAmount,
            courtType: selectedCourtType,
            tariffYear: tariffYearInt
        )

        let validation = input.validate()
        guard case .success = validation else {
            if case .failure(_, let message) = validation {
                errorMessage = message
            } else {
                errorMessage = LocalizationKeys.ErrorMessage.calculationFailed.localized
            }
            isCalculating = false
            return
        }

        let result = AttorneyFeeCalculator.calculate(input: input)
        calculationResult = result
        isCalculating = false
    }

    /// Resets all inputs
    func reset() {
        amountText = ""
        selectedCourtType = nil
        calculationResult = nil
        errorMessage = nil
        showResult = false
    }

    // MARK: - Private Methods

    /// A tapped answer updates a fee that is on the screen, without another tap on Calculate.
    /// Without a fee nothing is calculated: the first one always comes from the button.
    private func updateResult() {
        let hadResult = calculationResult != nil
        invalidateResult()
        if hadResult, isCalculateButtonEnabled { calculate() }
    }

    /// Hides a result or an error that no longer matches the answers
    private func invalidateResult() {
        calculationResult = nil
        errorMessage = nil
        showResult = false
    }

    /// Calculates fixed fee for non-monetary no-agreement cases
    private func calculateNoAgreementFixedFee() {
        let breakdown = AttorneyFeeBreakdown(
            baseAmount: nil,
            thirdPartFee: nil,
            bonusAmount: nil,
            courtType: nil,
            isMinimumApplied: true,
            isMaximumApplied: false
        )

        let fee = AttorneyFeeConstants.minimumAttorneyFee(for: tariffYearInt)

        calculationResult = AttorneyFeeResult(
            fee: fee,
            calculationType: .nonMonetaryNoAgreement,
            breakdown: breakdown,
            warnings: [],
            tariffYear: tariffYearInt
        )
        isCalculating = false
    }
}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension AttorneyFeeViewModel {
    static var preview: AttorneyFeeViewModel {
        let vm = AttorneyFeeViewModel()
        vm.selectedDisputeType = .monetary
        vm.selectedAgreementStatus = .agreed
        return vm
    }
}
#endif
