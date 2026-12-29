//
//  ReinstatementView.swift
//  Denklem
//
//  Created by ozkan on 03.02.2026.
//

import SwiftUI

// MARK: - Focused Field Enum
/// Tracks which input field is currently focused
enum ReinstatementFocusedField: Hashable {
    case compensation
    case idleWage
    case otherRights
    case partyCount
}

// MARK: - Reinstatement View
/// Screen for reinstatement (işe iade) mediation fee calculation: one card with the questions, the
/// Calculate button and the fee below it. A tap on the fee opens the details.
/// Legal basis: Labor Courts Law Art. 3/13, Labor Law Art. 20-2, Art. 21/7
@available(iOS 26.0, *)
struct ReinstatementView: View {

    // MARK: - Properties

    @StateObject private var viewModel: ReinstatementViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    @FocusState private var focusedField: ReinstatementFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: ReinstatementViewModel(selectedYear: selectedYear))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        FormScreen(focus: $focusedField, onEditingBegan: { viewModel.calculationResult = nil }) { proxy in
            formCard

            if let errorMessage = viewModel.errorMessage {
                ErrorBannerView(message: errorMessage)
            }

            FormCalculateButton(
                isCalculating: viewModel.isCalculating,
                isEnabled: viewModel.isCalculateButtonEnabled
            ) {
                focusedField = nil
                viewModel.calculate()
                if viewModel.calculationResult != nil {
                    proxy.revealFeeResult()
                }
            } onIncomplete: {
                focusedField = nil
                viewModel.markMissingAnswers()
                FormMissingMark.announce(missingLabels)
            }
            .id("calculate")

            if let result = viewModel.calculationResult {
                FormResultCard(title: LocalizationKeys.Reinstatement.totalFee.localized, amount: result.totalFee) {
                    viewModel.showResult = true
                }
                .id("feeResult")
                .glassAppear()
            }
        }
        .animation(.glassAppear, value: viewModel.selectedAgreementStatus)
        .animation(.glassAppear, value: viewModel.calculationResult != nil)
        .animation(.glassAppear, value: viewModel.errorMessage)
        .navigationTitle(viewModel.screenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                YearToolbarMenu(
                    availableYears: viewModel.availableYears,
                    selectedYear: viewModel.selectedYear,
                    onYearSelected: { viewModel.selectedYear = $0 }
                )
            }
        }
        .tabBarGrass()
        .animatedBackground()
        .sheet(isPresented: $viewModel.showResult, onDismiss: {
            focusedField = nil
        }) {
            if let result = viewModel.calculationResult {
                ReinstatementResultSheet(result: result)
            }
        }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            if let msg = newValue {
                AccessibilityNotification.Announcement(msg).post()
            }
        }
    }

    // MARK: - Missing Answers

    private func missingMark(_ isMissing: Bool) -> FormMissingMark? {
        isMissing ? FormMissingMark(attempts: viewModel.incompleteAttempts) : nil
    }

    private var missingLabels: [String] {
        [
            viewModel.isCompensationMissing ? viewModel.compensationLabel : nil,
            viewModel.isIdleWageMissing ? viewModel.idleWageLabel : nil
        ].compactMap { $0 }
    }

    // MARK: - Form

    private var formCard: some View {
        FormCard {
            FormRow(label: LocalizationKeys.ScreenTitle.agreementStatus.localized, isFirst: true) {
                FormSegmentedControl(selection: $viewModel.selectedAgreementStatus,
                                     options: [.agreed, .notAgreed]) { $0?.shortName ?? "" }
            }

            // Agreement: the three amounts it is made of. No agreement: the number of parties
            if viewModel.isAgreedCase {
                Group {
                    amountRow(viewModel.compensationLabel, text: $viewModel.compensationText, field: .compensation,
                              isMissing: viewModel.isCompensationMissing)
                    amountRow(viewModel.idleWageLabel, text: $viewModel.idleWageText, field: .idleWage,
                              isMissing: viewModel.isIdleWageMissing)
                    amountRow(viewModel.otherRightsLabel, text: $viewModel.otherRightsText, field: .otherRights)
                }
                .glassAppear()
            } else {
                partyCountRow
                    .glassAppear()
            }
        }
    }

    private func amountRow(_ label: String, text: Binding<String>, field: ReinstatementFocusedField,
                           isMissing: Bool = false) -> some View {
        FormRow(label: label) {
            FormAmountField(
                text: text,
                focus: $focusedField,
                focusValue: field,
                accessibilityLabel: label,
                missingMark: missingMark(isMissing)
            )
            .onChange(of: text.wrappedValue) { oldValue, newValue in
                var value = newValue
                viewModel.formatAmountInput(&value, previous: oldValue)
                text.wrappedValue = value
            }
        }
    }

    private var partyCountRow: some View {
        FormRow(label: viewModel.partyCountLabel) {
            FormPartyCountField(
                label: viewModel.partyCountLabel,
                text: $viewModel.partyCountText,
                focus: $focusedField,
                focusValue: .partyCount,
                limits: viewModel.selectedYear.partyCountLimits
            )
            .onChange(of: viewModel.partyCountText) { _, _ in
                viewModel.formatPartyCountInput()
            }
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct ReinstatementView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                ReinstatementView(selectedYear: .year2026)
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Light")

            NavigationStack {
                ReinstatementView(selectedYear: .year2026)
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark")
        }
    }
}
