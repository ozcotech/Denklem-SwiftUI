//
//  TenancySelectionViewModel.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import SwiftUI
import Combine

// MARK: - Tenancy Selection ViewModel
/// ViewModel for TenancySelectionView
/// Combines attorney fee and mediation fee calculation in a single view
/// Legal basis: Attorney Fee Tariff Art. 9/1, Mediation Fee Tariff Art. 7/5
@available(iOS 26.0, *)
@MainActor
final class TenancySelectionViewModel: ObservableObject {

    // MARK: - Published Properties

    // The tariff year and the kind of fee update a fee on the screen, every other change hides it.

    /// Selected mediation tariff year (mediation fee mode)
    @Published var selectedYear: TariffYear {
        didSet { if oldValue != selectedYear { updateResult() } }
    }

    /// Selected attorney fee tariff year (attorney fee mode).
    /// Independent of `selectedYear`; defaults to the attorney tariff in force today.
    @Published var selectedAttorneyYear: AttorneyFeeTariffYear = .current {
        didSet { if oldValue != selectedAttorneyYear { updateResult() } }
    }

    /// Selected fee mode (segmented picker)
    @Published var selectedFeeMode: TenancyCalculationConstants.TenancyFeeMode = .mediationFee {
        didSet { if oldValue != selectedFeeMode { updateResult() } }
    }

    /// Checkbox selections
    @Published var isEvictionSelected: Bool = false {
        didSet { if oldValue != isEvictionSelected { invalidateResult() } }
    }
    @Published var isDeterminationSelected: Bool = false {
        didSet { if oldValue != isDeterminationSelected { invalidateResult() } }
    }

    /// Input texts
    @Published var evictionAmountText: String = "" {
        didSet { if oldValue != evictionAmountText { invalidateResult() } }
    }
    @Published var determinationAmountText: String = "" {
        didSet { if oldValue != determinationAmountText { invalidateResult() } }
    }

    /// Show result sheet (opened from the result under the Calculate button)
    @Published var showResult: Bool = false

    /// Result of the selected fee mode; never both at once
    @Published var attorneyCalculationResult: TenancyAttorneyFeeResult?
    @Published var mediationCalculationResult: TenancyMediationFeeResult?

    /// Error state
    @Published var errorMessage: String?

    /// Loading state
    @Published var isCalculating: Bool = false

    // MARK: - Computed Properties

    /// Screen title
    var screenTitle: String {
        LocalizationKeys.DisputeType.rent.localized
    }

    /// Available mediation tariff years for selection
    var availableYears: [TariffYear] {
        TariffYear.allCases
    }

    /// Available attorney fee tariff years for selection
    var availableAttorneyYears: [AttorneyFeeTariffYear] {
        AttorneyFeeTariffYear.allCases
    }

    /// Whether the attorney fee mode is active
    var isAttorneyFeeMode: Bool {
        selectedFeeMode == .attorneyFee
    }

    /// Whether at least one checkbox is selected
    var hasSelection: Bool {
        isEvictionSelected || isDeterminationSelected
    }

    /// Whether a result is on screen
    var hasResult: Bool {
        attorneyCalculationResult != nil || mediationCalculationResult != nil
    }

    /// Fees shown under the Calculate button.
    /// Attorney mode with both choices gives two fees, like the details sheet, which shows no total.
    /// Mediation mode with both choices gives two fees when the two views lead to different results.
    var inlineFees: [(title: String, amount: Double)] {
        if let result = mediationCalculationResult {
            guard let separateFees = result.differingSeparateFees else {
                return [(LocalizationKeys.Result.mediationFee.localized, result.totalFee)]
            }
            return [
                (LocalizationKeys.RentSpecial.mediationFeeOnTotal.localized, result.totalFee),
                (LocalizationKeys.RentSpecial.mediationFeeSeparately.localized, separateFees.total)
            ]
        }

        if let result = attorneyCalculationResult {
            let title = LocalizationKeys.RentSpecial.attorneyFeeOption.localized
            guard let evictionFee = result.evictionFee, let determinationFee = result.determinationFee else {
                return [(title, result.fee)]
            }
            return [
                ("\(LocalizationKeys.RentSpecial.eviction.localized) \(title)", evictionFee),
                ("\(LocalizationKeys.RentSpecial.determination.localized) \(title)", determinationFee)
            ]
        }

        return []
    }

    /// Why two mediation fees are shown, nil for all other results
    var inlineFeesNote: String? {
        mediationCalculationResult?.differingSeparateFees == nil
            ? nil
            : LocalizationKeys.RentSpecial.readingsShortNote.localized
    }

    /// Whether calculate button should be enabled
    var isCalculateButtonEnabled: Bool {
        guard hasSelection else { return false }

        if isEvictionSelected && !isValidAmount(evictionAmountText) { return false }
        if isDeterminationSelected && !isValidAmount(determinationAmountText) { return false }

        return true
    }

    /// How often Calculate was tapped while an answer was missing; from the first time on every
    /// missing answer is marked
    @Published private(set) var incompleteAttempts = 0

    func markMissingAnswers() {
        incompleteAttempts += 1
    }

    /// Neither eviction nor determination is chosen
    var isSelectionMissing: Bool {
        incompleteAttempts > 0 && !hasSelection
    }

    var isEvictionAmountMissing: Bool {
        marksMissingAmounts && isEvictionSelected && !isValidAmount(evictionAmountText)
    }

    var isDeterminationAmountMissing: Bool {
        marksMissingAmounts && isDeterminationSelected && !isValidAmount(determinationAmountText)
    }

    /// The amounts are marked as soon as another amount is typed, or after a tap on the gray
    /// Calculate button. An untouched form shows no marks.
    private var marksMissingAmounts: Bool {
        incompleteAttempts > 0 || !(evictionAmountText.isEmpty && determinationAmountText.isEmpty)
    }

    // MARK: - Initialization

    /// Keeps typed amounts right when the app language changes
    private var languageObserver: AnyCancellable?

    init(selectedYear: TariffYear) {
        self.selectedYear = selectedYear
        languageObserver = AmountFormatter.onLanguageChange { [weak self] convert in
            guard let self else { return }
            evictionAmountText = convert(evictionAmountText)
            determinationAmountText = convert(determinationAmountText)
        }
    }

    // MARK: - Public Methods

    /// Toggle eviction checkbox
    func toggleEviction() {
        isEvictionSelected.toggle()
        incompleteAttempts = 0
        if !isEvictionSelected {
            evictionAmountText = ""
        }
    }

    /// Toggle determination checkbox
    func toggleDetermination() {
        isDeterminationSelected.toggle()
        incompleteAttempts = 0
        if !isDeterminationSelected {
            determinationAmountText = ""
        }
    }

    /// Calculate fee based on selected mode; the view shows the result under the Calculate button
    func calculate() {
        errorMessage = nil
        isCalculating = true

        // Build selected types
        var selectedTypes: Set<TenancyCalculationConstants.TenancyType> = []
        if isEvictionSelected { selectedTypes.insert(.eviction) }
        if isDeterminationSelected { selectedTypes.insert(.determination) }

        // Parse amounts
        let evictionAmount = isEvictionSelected ? parseAmount(evictionAmountText) : nil
        let determinationAmount = isDeterminationSelected ? parseAmount(determinationAmountText) : nil

        // Create input
        let input = TenancyCalculationInput(
            feeMode: selectedFeeMode,
            selectedTypes: selectedTypes,
            evictionAmount: evictionAmount,
            determinationAmount: determinationAmount,
            tariffYear: selectedYear,
            attorneyTariffYear: selectedAttorneyYear
        )

        // Calculate with validation
        let result = TenancyCalculator.calculateWithValidation(input: input)

        switch result {
        case .success(let value):
            switch selectedFeeMode {
            case .attorneyFee:
                if let attorneyResult = value as? TenancyAttorneyFeeResult {
                    attorneyCalculationResult = attorneyResult
                }
            case .mediationFee:
                if let mediationResult = value as? TenancyMediationFeeResult {
                    mediationCalculationResult = mediationResult
                }
            }
        case .failure(let validation):
            errorMessage = validation.errorMessage
        }

        isCalculating = false
    }

    // MARK: - Amount Formatting

    /// Format amount input with locale-aware thousand separators
    func formatAmountInput(_ text: inout String, previous: String = "") {
        AmountFormatter.format(&text, previous: previous)
    }

    // MARK: - Private Methods

    /// A tapped answer updates a fee that is on the screen, without another tap on Calculate.
    /// Without a fee nothing is calculated: the first one always comes from the button.
    private func updateResult() {
        let hadResult = hasResult
        invalidateResult()
        if hadResult, isCalculateButtonEnabled { calculate() }
    }

    /// Hides a result or an error that no longer matches the inputs
    private func invalidateResult() {
        attorneyCalculationResult = nil
        mediationCalculationResult = nil
        errorMessage = nil
        showResult = false
    }

    /// Whether the text is an amount the calculation accepts
    private func isValidAmount(_ text: String) -> Bool {
        guard let amount = parseAmount(text) else { return false }
        return amount >= TenancyCalculationConstants.Validation.minimumAmount
    }

    /// Parse amount string to Double with locale awareness
    private func parseAmount(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }

        let locale = LocaleManager.shared.currentLocale
        let decimalSeparator = locale.decimalSeparator ?? ","
        let groupingSeparator = locale.groupingSeparator ?? "."

        var cleaned = trimmed.replacingOccurrences(of: groupingSeparator, with: "")
        cleaned = cleaned.replacingOccurrences(of: decimalSeparator, with: ".")

        return Double(cleaned)
    }
}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension TenancySelectionViewModel {
    static var preview: TenancySelectionViewModel {
        let vm = TenancySelectionViewModel(selectedYear: .year2026)
        vm.isEvictionSelected = true
        vm.isDeterminationSelected = true
        vm.evictionAmountText = "1.000.000"
        vm.determinationAmountText = "200.000"
        return vm
    }
}
#endif
