//
//  SMMCalculationViewModel.swift
//  Denklem
//
//  Created by ozkan on 09.01.2026.
//

import SwiftUI
import Combine

// MARK: - Focus Field
/// Focus field enum for keyboard handling
enum SMMFocusedField: Hashable {
    case amount
}

// MARK: - SMM Calculation ViewModel
/// ViewModel for SMMCalculationView - manages SMM receipt calculation
@available(iOS 26.0, *)
@MainActor
final class SMMCalculationViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // The calculation type updates a result on the screen, another amount hides it.

    /// SMM amount input
    @Published var amountText: String = "" {
        didSet { if oldValue != amountText { invalidateResult() } }
    }

    /// Selected calculation type, chosen as two answers: `isVATIncluded` and `isWithholdingIncluded`
    @Published var selectedCalculationType: SMMCalculationType = .vatIncludedWithholdingIncluded {
        didSet { if oldValue != selectedCalculationType { updateResult() } }
    }

    /// Show the details (opened from the result under the Calculate button)
    @Published var showResult: Bool = false
    
    /// Calculation result
    @Published var calculationResult: SMMCalculationResult?
    
    /// Error message if calculation fails
    @Published var errorMessage: String?
    
    /// Loading state
    @Published var isCalculating: Bool = false
    
    // MARK: - Computed Properties
    
    /// Screen title
    var screenTitle: String {
        LocalizationKeys.ScreenTitle.smmCalculation.localized
    }
    
    /// Amount input label
    var amountLabel: String {
        LocalizationKeys.SMMCalculation.amountLabel.localized
    }
    
    /// Whether the typed amount includes the VAT
    var isVATIncluded: Bool {
        get { [.vatIncludedWithholdingIncluded, .vatIncludedWithholdingExcluded].contains(selectedCalculationType) }
        set { selectedCalculationType = Self.type(vat: newValue, withholding: isWithholdingIncluded) }
    }

    /// Whether the typed amount includes the income tax withholding
    var isWithholdingIncluded: Bool {
        get { [.vatIncludedWithholdingIncluded, .vatExcludedWithholdingIncluded].contains(selectedCalculationType) }
        set { selectedCalculationType = Self.type(vat: isVATIncluded, withholding: newValue) }
    }

    private static func type(vat: Bool, withholding: Bool) -> SMMCalculationType {
        switch (vat, withholding) {
        case (true, true): return .vatIncludedWithholdingIncluded
        case (true, false): return .vatIncludedWithholdingExcluded
        case (false, true): return .vatExcludedWithholdingIncluded
        case (false, false): return .vatExcludedWithholdingExcluded
        }
    }

    /// Amounts shown under the Calculate button: what is collected from a real and from a legal person
    var inlineFees: [(title: String, amount: Double)] {
        guard let calculationResult else { return [] }
        return [calculationResult.realPersonResult, calculationResult.legalPersonResult].map {
            ("\($0.personType.displayName): \(LocalizationKeys.SMMResult.totalCollected.localized)", $0.tahsilEdilecekTutar)
        }
    }

    /// Whether calculate button is enabled
    var isCalculateButtonEnabled: Bool {
        !amountText.isEmpty
    }

    /// How often Calculate was tapped while the amount was missing; from the first time on it is marked
    @Published private(set) var incompleteAttempts = 0

    func markMissingAnswers() {
        incompleteAttempts += 1
    }

    /// Marked after a tap on the gray Calculate button, until an amount is typed
    var isAmountMissing: Bool {
        incompleteAttempts > 0 && amountText.isEmpty
    }
    
    // MARK: - Initialization

    /// Keeps typed amounts right when the app language changes
    private var languageObserver: AnyCancellable?

    init() {
        languageObserver = AmountFormatter.onLanguageChange { [weak self] convert in
            guard let self else { return }
            amountText = convert(amountText)
        }
    }

    // MARK: - Public Methods
    
    /// Performs SMM calculation; the view shows the result under the Calculate button
    func calculate() {
        // Clear previous error
        errorMessage = nil
        isCalculating = true
        
        // Parse amount (locale-aware)
        let locale = LocaleManager.shared.currentLocale
        let decimalSeparator = locale.decimalSeparator ?? ","
        let groupingSeparator = locale.groupingSeparator ?? "."

        let cleanedAmount = amountText
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "₺", with: "")
            .replacingOccurrences(of: groupingSeparator, with: "")
            .replacingOccurrences(of: decimalSeparator, with: ".")

        guard let amount = Double(cleanedAmount) else {
            errorMessage = LocalizationKeys.Validation.invalidAmount.localized
            isCalculating = false
            return
        }
        
        // Validate amount
        let amountValidation = ValidationConstants.validateSMMAmount(amount)
        guard amountValidation.isValid else {
            errorMessage = amountValidation.errorMessage
            isCalculating = false
            return
        }
        
        // Create calculation input
        let input = SMMCalculationInput(
            amount: amount,
            calculationType: selectedCalculationType
        )
        
        // Validate input
        let validation = input.validate()
        guard validation.isValid else {
            errorMessage = validation.errorMessage
            isCalculating = false
            return
        }
        
        // Perform calculation
        let result = SMMCalculator.calculateSMM(input: input)
        
        // Check result
        isCalculating = false
        
        if result.isSuccess {
            calculationResult = result
        } else {
            errorMessage = result.errorMessage ?? LocalizationKeys.Error.calculationFailed.localized
        }
    }
    
    /// Formats currency input as user types
    func formatAmountInput(previous: String = "") {
        AmountFormatter.format(&amountText, previous: previous)
    }

    // MARK: - Private Methods

    /// A tapped answer updates a result that is on the screen, without another tap on Calculate.
    /// Without a result nothing is calculated: the first one always comes from the button.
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
}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension SMMCalculationViewModel {
    static var preview: SMMCalculationViewModel {
        let vm = SMMCalculationViewModel()
        vm.amountText = "10 000"
        return vm
    }
}
#endif
