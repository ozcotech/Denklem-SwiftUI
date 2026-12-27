//
//  TenancySelectionView.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import SwiftUI

// MARK: - Focused Field Enum
enum TenancySelectionFocusedField: Hashable {
    case evictionAmount
    case determinationAmount
}

// MARK: - Tenancy Selection View
/// Screen for the attorney or mediation fee of tenancy disputes: one card with the questions, the
/// Calculate button and the fee below it. A tap on the fee opens the details.
/// Eviction and determination of the rent can be chosen together, each has its own amount.
@available(iOS 26.0, *)
struct TenancySelectionView: View {

    // MARK: - Properties

    @StateObject private var viewModel: TenancySelectionViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    @FocusState private var focusedField: TenancySelectionFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: TenancySelectionViewModel(selectedYear: selectedYear))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        FormScreen(focus: $focusedField, onEditingBegan: {
            viewModel.attorneyCalculationResult = nil
            viewModel.mediationCalculationResult = nil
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
                if viewModel.hasResult {
                    proxy.revealFeeResult()
                }
            } onIncomplete: {
                focusedField = nil
                viewModel.markMissingAnswers()
                FormMissingMark.announce(missingLabels)
            }
            .id("calculate")

            if viewModel.hasResult {
                FormResultCard(fees: viewModel.inlineFees, note: viewModel.inlineFeesNote) {
                    viewModel.showResult = true
                }
                .id("feeResult")
                .glassAppear()
            }
        }
        .animation(.glassAppear, value: viewModel.isEvictionSelected)
        .animation(.glassAppear, value: viewModel.isDeterminationSelected)
        .animation(.glassAppear, value: viewModel.hasResult)
        // One fee or two on the result card
        .animation(.glassAppear, value: viewModel.selectedFeeMode)
        .animation(.glassAppear, value: viewModel.inlineFees.count)
        .animation(.glassAppear, value: viewModel.errorMessage)
        .navigationTitle(viewModel.screenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                yearMenu
            }
        }
        .tabBarGrass()
        .animatedBackground()
        .sheet(isPresented: $viewModel.showResult, onDismiss: {
            focusedField = nil
        }) {
            if let result = viewModel.attorneyCalculationResult {
                TenancyAttorneyFeeResultSheet(result: result)
            } else if let result = viewModel.mediationCalculationResult {
                TenancyMediationFeeResultSheet(result: result)
            }
        }
        .onChange(of: viewModel.errorMessage) { _, newValue in
            if let msg = newValue {
                AccessibilityNotification.Announcement(msg).post()
            }
        }
    }

    // MARK: - Year

    /// The attorney fee and the mediation fee have tariffs of their own, with different years
    @ViewBuilder
    private var yearMenu: some View {
        if viewModel.isAttorneyFeeMode {
            YearToolbarMenu(
                availableYears: viewModel.availableAttorneyYears,
                selectedYear: viewModel.selectedAttorneyYear,
                onYearSelected: { viewModel.selectedAttorneyYear = $0 }
            )
        } else {
            YearToolbarMenu(
                availableYears: viewModel.availableYears,
                selectedYear: viewModel.selectedYear,
                onYearSelected: { viewModel.selectedYear = $0 }
            )
        }
    }

    // MARK: - Missing Answers

    private func missingMark(_ isMissing: Bool) -> FormMissingMark? {
        isMissing ? FormMissingMark(attempts: viewModel.incompleteAttempts) : nil
    }

    private var missingLabels: [String] {
        [
            viewModel.isSelectionMissing ? LocalizationKeys.RentSpecial.selectAtLeastOne.localized : nil,
            viewModel.isEvictionAmountMissing ? LocalizationKeys.RentSpecial.evictionAmountLabel.localized : nil,
            viewModel.isDeterminationAmountMissing ? LocalizationKeys.RentSpecial.determinationAmountLabel.localized : nil
        ].compactMap { $0 }
    }

    // MARK: - Form

    private var formCard: some View {
        FormCard {
            FormRow(label: LocalizationKeys.RentSpecial.selectionScreenTitle.localized, isFirst: true) {
                FormSegmentedControl(selection: $viewModel.selectedFeeMode,
                                     options: [.attorneyFee, .mediationFee]) { mode in
                    mode == .attorneyFee
                        ? LocalizationKeys.RentSpecial.pickerAttorneyFee.localized
                        : LocalizationKeys.RentSpecial.pickerMediationFee.localized
                }
            }

            FormRow(label: LocalizationKeys.RentSpecial.selectAtLeastOne.localized,
                    missingMark: missingMark(viewModel.isSelectionMissing)) {
                VStack(spacing: theme.spacingM) {
                    claimRow(.eviction,
                             amountLabel: LocalizationKeys.RentSpecial.evictionAmountLabel.localized,
                             isChecked: viewModel.isEvictionSelected,
                             text: $viewModel.evictionAmountText,
                             field: .evictionAmount,
                             isMissing: viewModel.isEvictionAmountMissing,
                             onToggle: viewModel.toggleEviction)

                    claimRow(.determination,
                             amountLabel: LocalizationKeys.RentSpecial.determinationAmountLabel.localized,
                             isChecked: viewModel.isDeterminationSelected,
                             text: $viewModel.determinationAmountText,
                             field: .determinationAmount,
                             isMissing: viewModel.isDeterminationAmountMissing,
                             onToggle: viewModel.toggleDetermination)
                }
            }
        }
    }

    /// A claim with its checkbox; the amount it is calculated from opens below it
    private func claimRow(
        _ type: TenancyCalculationConstants.TenancyType,
        amountLabel: String,
        isChecked: Bool,
        text: Binding<String>,
        field: TenancySelectionFocusedField,
        isMissing: Bool,
        onToggle: @escaping () -> Void
    ) -> some View {
        FormCheckRow(title: type.displayName, subtitle: amountLabel, isChecked: isChecked, onToggle: onToggle) {
            FormAmountField(
                text: text,
                focus: $focusedField,
                focusValue: field,
                accessibilityLabel: amountLabel,
                missingMark: missingMark(isMissing)
            )
            .onChange(of: text.wrappedValue) { oldValue, newValue in
                var value = newValue
                viewModel.formatAmountInput(&value, previous: oldValue)
                text.wrappedValue = value
            }
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct TenancySelectionView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                TenancySelectionView(selectedYear: .year2026)
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Light Mode")

            NavigationStack {
                TenancySelectionView(selectedYear: .year2026)
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
