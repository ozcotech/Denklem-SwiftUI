//
//  ReinstatementViewModel.swift
//  Denklem
//
//  Created by ozkan on 03.02.2026.
//

import SwiftUI
import Combine

// MARK: - Reinstatement ViewModel
/// ViewModel for ReinstatementView - manages input state and calculation
/// Legal basis: Labor Courts Law Art. 3/13-2, Labor Law Art. 20-2, Art. 21/7
@available(iOS 26.0, *)
@MainActor
final class ReinstatementViewModel: ObservableObject {

    // MARK: - Published Properties

    // Any change to a calculation parameter invalidates the displayed result.

    /// Selected agreement status (nil = not selected yet)
    @Published var selectedAgreementStatus: AgreementStatus? {
        didSet { if oldValue != selectedAgreementStatus { invalidateResult() } }
    }

    /// Non-reinstatement compensation input (İşe başlatılmama tazminatı)
    @Published var compensationText: String = "" {
        didSet { if oldValue != compensationText { invalidateResult() } }
    }

    /// Idle period wage input (Boşta geçen süre ücreti)
    @Published var idleWageText: String = "" {
        didSet { if oldValue != idleWageText { invalidateResult() } }
    }

    /// Other rights input (Diğer haklar - optional)
    @Published var otherRightsText: String = "" {
        didSet { if oldValue != otherRightsText { invalidateResult() } }
    }

    /// Party count input
    @Published var partyCountText: String = "" {
        didSet { if oldValue != partyCountText { invalidateResult() } }
    }

    /// Selected tariff year
    @Published var selectedYear: TariffYear {
        didSet { if oldValue != selectedYear { invalidateResult() } }
    }

    /// Show result sheet (opened from the result under the Calculate button)
    @Published var showResult: Bool = false

    /// Calculation result
    @Published var calculationResult: ReinstatementResult?

    /// Error message if validation fails
    @Published var errorMessage: String?

    /// Loading state
    @Published var isCalculating: Bool = false

    // MARK: - Computed Properties - Localized Strings

    /// Screen title
    var screenTitle: String {
        LocalizationKeys.Reinstatement.screenTitle.localized
    }

    /// Calculate button text
    var calculateButtonText: String {
        LocalizationKeys.General.calculate.localized
    }

    /// Compensation field label
    var compensationLabel: String {
        LocalizationKeys.Reinstatement.nonReinstatementCompensation.localized
    }

    /// Idle wage field label
    var idleWageLabel: String {
        LocalizationKeys.Reinstatement.idlePeriodWage.localized
    }

    /// Other rights field label
    var otherRightsLabel: String {
        LocalizationKeys.Reinstatement.otherRightsTotal.localized
    }

    /// Other rights hint
    var otherRightsHint: String {
        LocalizationKeys.Reinstatement.otherRightsHint.localized
    }

    /// Party count field label
    var partyCountLabel: String {
        LocalizationKeys.Reinstatement.partyCount.localized
    }

    /// Party count hint
    var partyCountHint: String {
        LocalizationKeys.Reinstatement.partyCountHint.localized
    }

    // MARK: - Computed Properties - Validation

    /// Whether agreement status is selected
    var isAgreementStatusSelected: Bool {
        selectedAgreementStatus != nil
    }

    /// Whether it's an agreement case
    var isAgreedCase: Bool {
        selectedAgreementStatus == .agreed
    }

    /// Whether it's a no agreement case
    var isNotAgreedCase: Bool {
        selectedAgreementStatus == .notAgreed
    }

    /// Whether calculate button is enabled
    var isCalculateButtonEnabled: Bool {
        guard let agreementStatus = selectedAgreementStatus else { return false }

        if agreementStatus == .agreed {
            // Agreement case needs compensation and idle wage (party count not needed)
            guard isValidAmount(compensationText), isValidAmount(idleWageText) else { return false }
        } else {
            // Non-agreement case needs party count
            guard let partyCount = Int(partyCountText),
                  partyCount >= ReinstatementConstants.Validation.minimumPartyCount else {
                return false
            }
        }

        return true
    }

    /// Compensation is required and still has no value, although the user has started to fill the form
    var isCompensationMissing: Bool {
        hasStartedAmounts && !isValidAmount(compensationText)
    }

    /// Idle wage is required and still has no value, although the user has started to fill the form
    var isIdleWageMissing: Bool {
        hasStartedAmounts && !isValidAmount(idleWageText)
    }

    /// An untouched form shows no marks: they start with the first amount
    private var hasStartedAmounts: Bool {
        !(compensationText.isEmpty && idleWageText.isEmpty && otherRightsText.isEmpty)
    }

    /// Available tariff years
    var availableYears: [TariffYear] {
        TariffYear.allCases
    }

    // MARK: - Initialization

    /// Keeps typed amounts right when the app language changes
    private var languageObserver: AnyCancellable?

    init(selectedYear: TariffYear) {
        self.selectedYear = selectedYear
        languageObserver = AmountFormatter.onLanguageChange { [weak self] convert in
            guard let self else { return }
            compensationText = convert(compensationText)
            idleWageText = convert(idleWageText)
            otherRightsText = convert(otherRightsText)
        }
    }

    // MARK: - Public Methods

    /// Performs calculation; the view shows the result under the Calculate button
    func calculate() {
        // Clear previous error
        errorMessage = nil
        isCalculating = true

        guard let agreementStatus = selectedAgreementStatus else {
            errorMessage = LocalizationKeys.AgreementStatus.selectPrompt.localized
            isCalculating = false
            return
        }

        // Create input based on agreement status
        let input: ReinstatementInput

        if agreementStatus == .agreed {
            // Parse amounts for agreement case (party count not needed)
            guard let compensation = parseAmount(compensationText) else {
                errorMessage = LocalizationKeys.Validation.invalidAmount.localized
                isCalculating = false
                return
            }

            guard let idleWage = parseAmount(idleWageText) else {
                errorMessage = LocalizationKeys.Validation.invalidAmount.localized
                isCalculating = false
                return
            }

            let otherRights = parseAmount(otherRightsText)

            input = ReinstatementInput.agreement(
                tariffYear: selectedYear,
                partyCount: ReinstatementConstants.Validation.minimumPartyCount,
                nonReinstatementCompensation: compensation,
                idlePeriodWage: idleWage,
                otherRights: otherRights
            )
        } else {
            // No agreement case - party count required
            guard let partyCount = Int(partyCountText) else {
                errorMessage = LocalizationKeys.Validation.invalidPartyCount.localized
                isCalculating = false
                return
            }

            input = ReinstatementInput.noAgreement(
                tariffYear: selectedYear,
                partyCount: partyCount
            )
        }

        // Validate and calculate
        let validationResult = ReinstatementCalculator.calculateWithValidation(input: input)

        switch validationResult {
        case .success(let result):
            calculationResult = result
            isCalculating = false

        case .failure(let validation):
            errorMessage = validation.errorMessage ?? LocalizationKeys.ErrorMessage.calculationFailed.localized
            isCalculating = false
        }
    }

    /// Resets all inputs and state
    func reset() {
        selectedAgreementStatus = nil
        compensationText = ""
        idleWageText = ""
        otherRightsText = ""
        partyCountText = ""
        calculationResult = nil
        errorMessage = nil
        showResult = false
    }

    // MARK: - Input Formatting

    /// Formats currency input as user types with locale-aware thousand separators and decimals
    func formatAmountInput(_ text: inout String) {
        AmountFormatter.format(&text)
    }

    /// Formats party count input - only allows numeric characters
    func formatPartyCountInput() {
        let cleaned = partyCountText.filter { $0.isNumber }
        let limited = String(cleaned.prefix(4))

        if partyCountText != limited {
            partyCountText = limited
        }
    }

    // MARK: - Private Methods

    /// Hides a result or an error that no longer matches the inputs
    private func invalidateResult() {
        calculationResult = nil
        errorMessage = nil
        showResult = false
    }

    /// Whether the text is an amount the calculation accepts
    private func isValidAmount(_ text: String) -> Bool {
        guard let amount = parseAmount(text) else { return false }
        return amount >= ReinstatementConstants.Validation.minimumAmount
    }

    /// Parses amount string to Double with locale awareness
    private func parseAmount(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }

        // Remove formatting and parse with locale awareness
        let locale = LocaleManager.shared.currentLocale
        let decimalSeparator = locale.decimalSeparator ?? ","
        let groupingSeparator = locale.groupingSeparator ?? "."

        let cleanedAmount = trimmed
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")

        return Double(cleanedAmount)
    }
}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension ReinstatementViewModel {

    /// Creates a preview instance for 2026
    static var preview2026: ReinstatementViewModel {
        ReinstatementViewModel(selectedYear: .year2026)
    }

    /// Creates a preview instance for 2025
    static var preview2025: ReinstatementViewModel {
        ReinstatementViewModel(selectedYear: .year2025)
    }

    /// Creates a preview instance with agreement status selected
    static var previewAgreed: ReinstatementViewModel {
        let vm = ReinstatementViewModel(selectedYear: .year2026)
        vm.selectedAgreementStatus = .agreed
        vm.compensationText = "100000"
        vm.idleWageText = "50000"
        vm.otherRightsText = "10000"
        vm.partyCountText = "2"
        return vm
    }

    /// Creates a preview instance for no agreement
    static var previewNotAgreed: ReinstatementViewModel {
        let vm = ReinstatementViewModel(selectedYear: .year2026)
        vm.selectedAgreementStatus = .notAgreed
        vm.partyCountText = "2"
        return vm
    }

    /// Creates a preview instance with agreement result
    static var previewWithAgreementResult: ReinstatementViewModel {
        let vm = ReinstatementViewModel(selectedYear: .year2026)
        vm.selectedAgreementStatus = .agreed
        vm.compensationText = "100000"
        vm.idleWageText = "50000"
        vm.otherRightsText = "10000"
        vm.partyCountText = "2"
        vm.calculationResult = ReinstatementCalculator.calculateAgreed(
            tariffYear: .year2026,
            partyCount: 2,
            nonReinstatementCompensation: 100_000,
            idlePeriodWage: 50_000,
            otherRights: 10_000
        )
        vm.showResult = true
        return vm
    }

    /// Creates a preview instance with no agreement result
    static var previewWithNoAgreementResult: ReinstatementViewModel {
        let vm = ReinstatementViewModel(selectedYear: .year2026)
        vm.selectedAgreementStatus = .notAgreed
        vm.partyCountText = "2"
        vm.calculationResult = ReinstatementCalculator.calculateNotAgreed(
            tariffYear: .year2026,
            partyCount: 2
        )
        vm.showResult = true
        return vm
    }
}
#endif
