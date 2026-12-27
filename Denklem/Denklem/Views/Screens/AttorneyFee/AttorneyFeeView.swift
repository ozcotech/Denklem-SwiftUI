//
//  AttorneyFeeView.swift
//  Denklem
//
//  Created by ozkan on 12.02.2026.
//

import SwiftUI

// MARK: - Attorney Fee View
/// Unified screen for attorney fee calculation
/// One card with the questions, the Calculate button, one card with the fee; the tariff year is in
/// the navigation bar
@available(iOS 26.0, *)
struct AttorneyFeeView: View {

    // MARK: - Properties

    @StateObject private var viewModel: AttorneyFeeViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    // MARK: - Focus

    @FocusState private var focusedField: AttorneyFeeFocusedField?

    // MARK: - Initialization

    /// - Parameter selectedYear: Defaults to the attorney fee tariff in force today
    ///   (not the start-screen year — attorney tariffs change in November, mediation tariffs in January)
    init(selectedYear: AttorneyFeeTariffYear = .current) {
        _viewModel = StateObject(wrappedValue: AttorneyFeeViewModel(selectedYear: selectedYear))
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
                FormResultCard(title: LocalizationKeys.AttorneyFee.calculatedFee.localized, amount: result.fee) {
                    viewModel.showResult = true
                }
                .id("feeResult")
                .glassAppear()
            }
        }
        .animation(.glassAppear, value: viewModel.selectedDisputeType)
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
                AttorneyFeeResultSheet(result: result)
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
            viewModel.isAmountMissing ? viewModel.amountLabel : nil,
            viewModel.isCourtTypeMissing ? LocalizationKeys.AttorneyFee.courtType.localized : nil
        ].compactMap { $0 }
    }

    // MARK: - Form

    private var formCard: some View {
        FormCard {
            FormRow(label: LocalizationKeys.ScreenTitle.subjectSelection.localized, isFirst: true) {
                FormSegmentedControl(selection: isMonetary, options: [true, false]) {
                    $0 ? LocalizationKeys.CalculationType.monetary.localized
                       : LocalizationKeys.CalculationType.nonMonetary.localized
                }
            }

            FormRow(label: LocalizationKeys.ScreenTitle.agreementStatus.localized) {
                FormSegmentedControl(selection: agreementStatus,
                                     options: AttorneyFeeAgreementStatus.allCases) { $0.shortName }
            }

            // The last question depends on both answers; non-monetary without agreement has a fixed fee
            if viewModel.showAmountInput {
                amountRow
                    .glassAppear()
            } else if viewModel.showCourtTypePicker {
                courtTypeRow
                    .glassAppear()
            }
        }
    }

    private var isMonetary: Binding<Bool> {
        Binding(
            get: { viewModel.isMonetary },
            set: { viewModel.selectedDisputeType = $0 ? .monetary : .nonMonetary }
        )
    }

    private var agreementStatus: Binding<AttorneyFeeAgreementStatus> {
        Binding(
            get: { viewModel.selectedAgreementStatus ?? .agreed },
            set: { viewModel.selectedAgreementStatus = $0 }
        )
    }

    private var amountRow: some View {
        FormRow(label: viewModel.amountLabel) {
            FormAmountField(
                text: $viewModel.amountText,
                focus: $focusedField,
                focusValue: .amount,
                accessibilityLabel: viewModel.amountLabel,
                missingMark: missingMark(viewModel.isAmountMissing)
            )
            .onChange(of: viewModel.amountText) { oldValue, _ in
                viewModel.formatAmountInput(previous: oldValue)
            }
        }
    }

    /// The open menu shows the full name of each court with its fee
    private var courtTypeRow: some View {
        FormMenuRow(
            label: LocalizationKeys.AttorneyFee.courtType.localized,
            prompt: LocalizationKeys.DisputeType.notSelected.localized,
            options: viewModel.availableCourtTypes,
            selection: viewModel.selectedCourtType,
            title: { $0.shortName },
            menuTitle: { $0.displayName },
            menuSubtitle: { LocalizationHelper.formatCurrency($0.feeWithBonus(for: viewModel.tariffYearInt)) },
            accessibilityHint: LocalizationKeys.Accessibility.courtTypeMenuHint.localized,
            missingMark: missingMark(viewModel.isCourtTypeMissing),
            onSelect: { viewModel.selectCourtType($0) }
        )
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct AttorneyFeeView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                AttorneyFeeView()
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Light Mode")

            NavigationStack {
                AttorneyFeeView()
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
