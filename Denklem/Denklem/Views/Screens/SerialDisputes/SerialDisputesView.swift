//
//  SerialDisputesView.swift
//  Denklem
//
//  Created by ozkan on 31.01.2026.
//

import SwiftUI

// MARK: - Serial Disputes View
/// Screen for the mediation fee of serial disputes (Tariff Art. 7/4, from 2027 on 6/2): one card with the questions, the
/// Calculate button and the fee below it. A tap on the fee opens the details.
@available(iOS 26.0, *)
struct SerialDisputesView: View {

    // MARK: - Properties

    @StateObject private var viewModel: SerialDisputesViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    @FocusState private var focusedField: SerialDisputesFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: SerialDisputesViewModel(selectedYear: selectedYear))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        FormScreen(focus: $focusedField, firstField: .fileCount, onEditingBegan: {
            viewModel.calculationResult = nil
        }) { proxy in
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
                FormMissingMark.announce([LocalizationKeys.SerialDisputes.fileCountLabel.localized])
            }
            .id("calculate")

            if let result = viewModel.calculationResult {
                FormResultCard(title: LocalizationKeys.Result.mediationFee.localized, amount: result.totalFee) {
                    viewModel.showResult = true
                }
                .id("feeResult")
                .glassAppear()
            }
        }
        .animation(.glassAppear, value: viewModel.asksDisputeType)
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
                SerialDisputesResultSheet(result: result)
            }
        }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            if let msg = newValue {
                AccessibilityNotification.Announcement(msg).post()
            }
        }
    }

    // MARK: - Form

    private var formCard: some View {
        FormCard {
            if viewModel.asksDisputeType {
                FormRow(label: LocalizationKeys.SerialDisputes.disputeTypeLabel.localized, isFirst: true) {
                    FormSegmentedControl(selection: $viewModel.selectedDisputeType,
                                         options: SerialDisputesConstants.DisputeType.allCases) { $0.shortName }
                }
                .glassAppear()
            }

            FormRow(label: LocalizationKeys.SerialDisputes.fileCountLabel.localized, isFirst: !viewModel.asksDisputeType) {
                FormCountField(
                    text: $viewModel.fileCountText,
                    focus: $focusedField,
                    focusValue: .fileCount,
                    limits: SerialDisputesViewModel.fileCountLimits,
                    texts: FormCountTexts(
                        label: LocalizationKeys.SerialDisputes.fileCountLabel.localized,
                        hint: LocalizationKeys.Accessibility.fileCountFieldHint.localized,
                        decrease: LocalizationKeys.Accessibility.fileCountDecrease.localized,
                        increase: LocalizationKeys.Accessibility.fileCountIncrease.localized,
                        tooFew: LocalizationKeys.Validation.FileCount.tooFew.localized,
                        tooMany: LocalizationKeys.Validation.FileCount.tooMany.localized
                    ),
                    hasDefault: false,
                    missingMark: viewModel.isFileCountMissing
                        ? FormMissingMark(attempts: viewModel.incompleteAttempts)
                        : nil
                )
                .onChange(of: viewModel.fileCountText) { _, _ in
                    viewModel.formatFileCountInput()
                }
            }
        }
    }
}

// MARK: - Short Name

private extension SerialDisputesConstants.DisputeType {

    /// "Ticari Harici Uyuşmazlıklar" is too long for one of two parts beside each other
    var shortName: String {
        switch self {
        case .commercial: return LocalizationKeys.SerialDisputes.commercialShort.localized
        case .nonCommercial: return LocalizationKeys.SerialDisputes.nonCommercialShort.localized
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview("Light") {
    NavigationStack {
        SerialDisputesView(selectedYear: .year2026)
    }
    .injectTheme(LightTheme())
}

@available(iOS 26.0, *)
#Preview("Dark") {
    NavigationStack {
        SerialDisputesView(selectedYear: .year2025)
    }
    .injectTheme(DarkTheme())
    .preferredColorScheme(.dark)
}
