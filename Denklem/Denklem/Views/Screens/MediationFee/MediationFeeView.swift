//
//  MediationFeeView.swift
//  Denklem
//
//  Created by ozkan on 12.02.2026.
//

import SwiftUI

// MARK: - Mediation Fee View
/// Unified screen for mediation fee calculation
/// One card with the questions, the Calculate button, one card with the fee; the tariff year is in
/// the navigation bar
@available(iOS 26.0, *)
struct MediationFeeView: View {

    // MARK: - Properties

    @StateObject private var viewModel: MediationFeeViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    // MARK: - Focus

    @FocusState private var focusedField: MediationFeeFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: MediationFeeViewModel(
            selectedYear: selectedYear
        ))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: theme.spacingM) {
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
                        announceMissingAnswers()
                    }
                    .id("calculate")

                    if let result = viewModel.calculationResult {
                        FormResultCard(title: LocalizationKeys.Result.mediationFee.localized, amount: result.amount) {
                            viewModel.showResult = true
                        }
                        .id("feeResult")
                        .glassAppear()
                    }
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, theme.spacingS)
                .padding(.bottom, theme.spacingXXL)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: focusedField) { _, newValue in
                guard newValue != nil else { return }
                // Clear previous result when user starts editing
                viewModel.calculationResult = nil
                revealCalculateButton(proxy)
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .animation(.glassAppear, value: viewModel.isMonetary)
        .animation(.glassAppear, value: viewModel.selectedAgreement)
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
                MediationFeeResultSheet(result: result, theme: theme, isMonetary: viewModel.isMonetary)
            }
        }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            if let msg = newValue {
                AccessibilityNotification.Announcement(msg).post()
            }
        }
        .onDisappear {
            focusedField = nil
        }
    }

    /// Keeps the Calculate button above the keyboard; scrolls only as far as needed.
    /// Waits for the keyboard: before that the button still counts as visible.
    private func revealCalculateButton(_ proxy: ScrollViewProxy) {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(350))
            guard focusedField != nil else { return }
            withAnimation(.smooth(duration: 0.35)) {
                proxy.scrollTo("calculate")
            }
        }
    }

    // MARK: - Missing Answers

    private func missingMark(_ isMissing: Bool) -> FormMissingMark? {
        isMissing ? FormMissingMark(attempts: viewModel.incompleteAttempts) : nil
    }

    /// VoiceOver says what the orange marks show
    private func announceMissingAnswers() {
        let missing = [
            viewModel.isDisputeTypeMissing ? LocalizationKeys.ScreenTitle.disputeType.localized : nil,
            viewModel.isAmountMissing ? LocalizationKeys.Input.agreementAmount.localized : nil
        ].compactMap { $0 }
        guard !missing.isEmpty else { return }
        AccessibilityNotification.Announcement(
            FormMissingMark.spokenLabel(missing.joined(separator: ", "), isMissing: true)
        ).post()
    }

    // MARK: - Form

    private var formCard: some View {
        FormCard {
            FormRow(label: LocalizationKeys.ScreenTitle.subjectSelection.localized, isFirst: true) {
                FormSegmentedControl(selection: $viewModel.isMonetary, options: [true, false]) {
                    $0 ? LocalizationKeys.CalculationType.monetary.localized
                       : LocalizationKeys.CalculationType.nonMonetary.localized
                }
                .onChange(of: viewModel.isMonetary) { _, _ in
                    viewModel.resetFormForModeChange()
                }
            }

            FormRow(label: LocalizationKeys.ScreenTitle.agreementStatus.localized) {
                FormSegmentedControl(selection: $viewModel.selectedAgreement,
                                     options: AgreementSelectionType.allCases) { $0.shortName }
            }

            FormMenuRow(
                label: LocalizationKeys.ScreenTitle.disputeType.localized,
                prompt: LocalizationKeys.DisputeType.notSelected.localized,
                options: viewModel.availableDisputeTypes,
                selection: viewModel.selectedDisputeType,
                title: { $0.shortName },
                accessibilityHint: LocalizationKeys.Accessibility.disputeTypeMenuHint.localized,
                missingMark: missingMark(viewModel.isDisputeTypeMissing),
                onSelect: { viewModel.selectedDisputeType = $0 }
            )

            // The last question depends on the agreement; a non-monetary agreement needs neither
            if viewModel.showAmountInput {
                amountRow
                    .glassAppear()
            } else if viewModel.showPartyCountInput {
                partyCountRow
                    .glassAppear()
            }
        }
    }

    private var amountRow: some View {
        FormRow(label: LocalizationKeys.Input.agreementAmount.localized) {
            FormAmountField(
                text: $viewModel.amountText,
                focus: $focusedField,
                focusValue: .amount,
                accessibilityLabel: LocalizationKeys.Input.agreementAmount.localized,
                missingMark: missingMark(viewModel.isAmountMissing)
            )
            .onChange(of: viewModel.amountText) { _, _ in
                viewModel.formatAmountInput()
            }
        }
    }

    private var partyCountRow: some View {
        FormRow(label: LocalizationKeys.Input.partyCount.localized) {
            FormPartyCountField(
                text: $viewModel.partyCountText,
                focus: $focusedField,
                focusValue: .partyCount
            )
            .onChange(of: viewModel.partyCountText) { _, _ in
                viewModel.formatPartyCountInput()
            }
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct MediationFeeView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                MediationFeeView(selectedYear: .year2026)
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Light")

            NavigationStack {
                MediationFeeView(selectedYear: .year2026)
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark")
        }
    }
}
