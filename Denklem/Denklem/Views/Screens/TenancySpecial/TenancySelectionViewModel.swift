//
//  TenancySelectionViewModel.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import SwiftUI
import Combine

// MARK: - Tenancy Selection ViewModel
/// ViewModel for TenancySelectionView - unified screen with segmented picker
/// Combines attorney fee and mediation fee calculation in a single view
/// Legal basis: Attorney Fee Tariff Art. 9/1, Mediation Fee Tariff Art. 7/5
@available(iOS 26.0, *)
@MainActor
final class TenancySelectionViewModel: ObservableObject {

    // MARK: - Published Properties

    /// Selected mediation tariff year (mediation fee mode)
    @Published var selectedYear: TariffYear

    /// Selected attorney fee tariff year (attorney fee mode).
    /// Independent of `selectedYear`; defaults to the attorney tariff in force today.
    @Published var selectedAttorneyYear: AttorneyFeeTariffYear = .current

    /// Selected fee mode (segmented picker)
    @Published var selectedFeeMode: TenancyCalculationConstants.TenancyFeeMode = .mediationFee

    /// Checkbox selections
    @Published var isEvictionSelected: Bool = false
    @Published var isDeterminationSelected: Bool = false

    /// Input texts
    @Published var evictionAmountText: String = ""
    @Published var determinationAmountText: String = ""

    /// Result states - Attorney Fee
    @Published var showAttorneyResultSheet: Bool = false
    @Published var attorneyCalculationResult: TenancyAttorneyFeeResult?

    /// Result states - Mediation Fee
    @Published var showMediationResultSheet: Bool = false
    @Published var mediationCalculationResult: TenancyMediationFeeResult?

    /// Error state
    @Published var errorMessage: String?

    /// Loading state
    @Published var isCalculating: Bool = false

    // MARK: - Computed Properties

    /// Screen title
    var screenTitle: String {
        LocalizationKeys.RentSpecial.selectionScreenTitle.localized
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

    /// Calculate button label
    var calculateButtonText: String {
        LocalizationKeys.General.calculate.localized
    }

    /// Whether at least one checkbox is selected
    var hasSelection: Bool {
        isEvictionSelected || isDeterminationSelected
    }

    /// Whether calculate button should be enabled
    var isCalculateButtonEnabled: Bool {
        guard hasSelection else { return false }

        if isEvictionSelected && !isValidAmount(evictionAmountText) { return false }
        if isDeterminationSelected && !isValidAmount(determinationAmountText) { return false }

        return true
    }

    /// Eviction is ticked and still has no amount, although the user has started to fill the form
    var isEvictionAmountMissing: Bool {
        hasStartedAmounts && isEvictionSelected && !isValidAmount(evictionAmountText)
    }

    /// Determination is ticked and still has no amount, although the user has started to fill the form
    var isDeterminationAmountMissing: Bool {
        hasStartedAmounts && isDeterminationSelected && !isValidAmount(determinationAmountText)
    }

    /// An untouched form shows no marks: they start with the first amount
    private var hasStartedAmounts: Bool {
        !(evictionAmountText.isEmpty && determinationAmountText.isEmpty)
    }

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        self.selectedYear = selectedYear
    }

    // MARK: - Public Methods

    /// Toggle eviction checkbox
    func toggleEviction() {
        isEvictionSelected.toggle()
        if !isEvictionSelected {
            evictionAmountText = ""
        }
        errorMessage = nil
    }

    /// Toggle determination checkbox
    func toggleDetermination() {
        isDeterminationSelected.toggle()
        if !isDeterminationSelected {
            determinationAmountText = ""
        }
        errorMessage = nil
    }

    /// Switch fee mode via segmented picker
    func switchFeeMode(_ mode: TenancyCalculationConstants.TenancyFeeMode) {
        selectedFeeMode = mode
        errorMessage = nil
    }

    /// Calculate fee based on selected mode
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
                    showAttorneyResultSheet = true
                }
            case .mediationFee:
                if let mediationResult = value as? TenancyMediationFeeResult {
                    mediationCalculationResult = mediationResult
                    showMediationResultSheet = true
                }
            }
        case .failure(let validation):
            errorMessage = validation.errorMessage
        }

        isCalculating = false
    }

    // MARK: - Amount Formatting

    /// Format amount input with locale-aware thousand separators
    func formatAmountInput(_ text: inout String) {
        AmountFormatter.format(&text)
    }

    // MARK: - Private Methods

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
