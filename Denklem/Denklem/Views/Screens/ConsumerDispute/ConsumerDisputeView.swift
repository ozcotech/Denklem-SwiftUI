//
//  ConsumerDisputeView.swift
//  Denklem
//
//  Created by ozkan on 13.05.2026.
//

import SwiftUI

// MARK: - Focused Field Enum
enum ConsumerDisputeFocusedField: Hashable {
    case amount
    case partyCount
}

// MARK: - Consumer Dispute View
/// Screen for the mediation fee of consumer disputes: one card with the questions, the Calculate
/// button and the fee below it. A tap on the fee opens the details with who pays what.
@available(iOS 26.0, *)
struct ConsumerDisputeView: View {

    // MARK: - Properties

    @StateObject private var viewModel: ConsumerDisputeViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    @FocusState private var focusedField: ConsumerDisputeFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: ConsumerDisputeViewModel(selectedYear: selectedYear))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        FormScreen(focus: $focusedField, firstField: .amount, onEditingBegan: {
            viewModel.calculationResult = nil
        }) { proxy in
            formCard

            if let errorMessage = viewModel.errorMessage {
                ErrorBannerView(message: errorMessage)
            }

            FormCalculateButton(
                isCalculating: viewModel.isLoading,
                isEnabled: viewModel.canCalculate
            ) {
                focusedField = nil
                viewModel.calculate()
                if viewModel.calculationResult != nil {
                    proxy.revealFeeResult()
                }
            } onIncomplete: {
                focusedField = nil
                viewModel.markMissingAnswers()
                // A wrong number of parties says so under its field
                if viewModel.isAmountMissing {
                    FormMissingMark.announce([LocalizationKeys.ConsumerDispute.agreementAmountLabel.localized])
                }
            }
            .id("calculate")

            if let result = viewModel.calculationResult {
                FormResultCard(title: LocalizationKeys.Result.mediationFee.localized, amount: result.totalFee,
                               note: result.hasTwoViews ? LocalizationKeys.Result.twoViewsShortNote.localized : nil) {
                    viewModel.showResults = true
                }
                .id("feeResult")
                .glassAppear()
            }
        }
        .animation(.glassAppear, value: viewModel.asksPartyCount)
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
        .sheet(isPresented: $viewModel.showResults, onDismiss: {
            focusedField = nil
        }) {
            if let result = viewModel.calculationResult {
                ConsumerDisputeResultSheet(result: result)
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
            FormRow(label: LocalizationKeys.ConsumerDispute.payerLabel.localized, isFirst: true) {
                FormSegmentedControl(selection: $viewModel.paymentResponsibility,
                                     options: PaymentResponsibility.allCases) { $0.shortName }
            }

            if viewModel.asksPartyCount {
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
                .glassAppear()
            }

            FormRow(label: LocalizationKeys.ConsumerDispute.agreementAmountLabel.localized) {
                FormAmountField(
                    text: $viewModel.amountText,
                    focus: $focusedField,
                    focusValue: .amount,
                    accessibilityLabel: LocalizationKeys.ConsumerDispute.agreementAmountLabel.localized,
                    missingMark: viewModel.isAmountMissing
                        ? FormMissingMark(attempts: viewModel.incompleteAttempts)
                        : nil
                )
                .onChange(of: viewModel.amountText) { oldValue, _ in
                    viewModel.formatAmountInput(previous: oldValue)
                }
            }
        }
    }
}

// MARK: - Short Name

private extension PaymentResponsibility {

    /// "Satıcı (Karşı Taraf)" is too long for one of three parts beside each other
    var shortName: String {
        switch self {
        case .consumer, .equal: return displayName
        case .seller: return LocalizationKeys.ConsumerDispute.payerSellerShort.localized
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview("Light") {
    NavigationStack {
        ConsumerDisputeView(selectedYear: .year2026)
    }
    .injectTheme(LightTheme())
}

@available(iOS 26.0, *)
#Preview("Dark") {
    NavigationStack {
        ConsumerDisputeView(selectedYear: .year2026)
    }
    .injectTheme(DarkTheme())
    .preferredColorScheme(.dark)
}
