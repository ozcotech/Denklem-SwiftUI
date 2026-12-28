//
//  SerialDisputesViewModel.swift
//  Denklem
//
//  Created by ozkan on 31.01.2026.
//

import SwiftUI
import Combine

// MARK: - Focus Field
/// Focus field enum for keyboard handling
enum SerialDisputesFocusedField: Hashable {
    case fileCount
}

// MARK: - Serial Disputes ViewModel
/// ViewModel for SerialDisputesView - manages input state and calculation
@available(iOS 26.0, *)
@MainActor
final class SerialDisputesViewModel: ObservableObject {

    // MARK: - Published Properties

    // Every answer updates a fee that is on the screen. A tap into the field hides it (FormScreen).

    /// Selected dispute type (commercial or non-commercial)
    @Published var selectedDisputeType: SerialDisputesConstants.DisputeType = .commercial {
        didSet { if oldValue != selectedDisputeType { updateResult() } }
    }

    /// File count input
    @Published var fileCountText: String = "" {
        didSet { if oldValue != fileCountText { updateResult() } }
    }

    /// Selected tariff year
    @Published var selectedYear: TariffYear {
        didSet { if oldValue != selectedYear { updateResult() } }
    }

    /// Show the details (opened from the fee under the Calculate button)
    @Published var showResult: Bool = false

    /// Calculation result
    @Published var calculationResult: SerialDisputesResult?

    /// Error message if validation fails
    @Published var errorMessage: String?

    /// Loading state
    @Published var isCalculating: Bool = false

    // MARK: - Computed Properties

    /// Screen title
    var screenTitle: String {
        LocalizationKeys.SerialDisputes.screenTitle.localized
    }

    /// Available tariff years for selection
    var availableYears: [TariffYear] {
        TariffYear.allCases
    }

    /// Whether the fee of the selected tariff depends on the dispute type; if not, there is no such question
    var asksDisputeType: Bool {
        selectedYear.getTariffProtocol().distinguishesDisputeTypes
    }

    static let fileCountLimits =
        SerialDisputesConstants.Validation.minimumFileCount...SerialDisputesConstants.Validation.maximumFileCount

    /// Whether calculate button is enabled
    var isCalculateButtonEnabled: Bool {
        guard let fileCount = Int(fileCountText) else { return false }
        return Self.fileCountLimits.contains(fileCount)
    }

    /// How often Calculate was tapped while the number of files was missing; from the first time on it is marked
    @Published private(set) var incompleteAttempts = 0

    func markMissingAnswers() {
        incompleteAttempts += 1
    }

    /// Marked after a tap on the gray Calculate button, until there is a usable number
    var isFileCountMissing: Bool {
        incompleteAttempts > 0 && !isCalculateButtonEnabled
    }

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        self.selectedYear = selectedYear
    }

    // MARK: - Public Methods

    /// Performs the calculation; the view shows the fee under the Calculate button
    func calculate() {
        // Clear previous error
        errorMessage = nil
        isCalculating = true

        // Parse file count
        guard let fileCount = Int(fileCountText) else {
            errorMessage = LocalizationKeys.Validation.invalidFileCount.localized
            isCalculating = false
            return
        }

        // Create input
        let input = SerialDisputesInput(
            disputeType: selectedDisputeType,
            fileCount: fileCount,
            tariffYear: selectedYear.rawValue
        )

        // Validate input
        let validationResult = SerialDisputesCalculator.calculateWithValidation(input: input)

        switch validationResult {
        case .success(let result):
            calculationResult = result
            isCalculating = false

        case .failure(let validation):
            errorMessage = validation.errorMessage ?? LocalizationKeys.ErrorMessage.calculationFailed.localized
            isCalculating = false
        }
    }

    /// Formats file count input as user types: digits only, no 0 at the start, at most four digits
    func formatFileCountInput() {
        let digits = fileCountText.filter { $0.isNumber }.drop { $0 == "0" }
        let formatted = String(digits.prefix(4))

        if fileCountText != formatted {
            fileCountText = formatted
        }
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
}
