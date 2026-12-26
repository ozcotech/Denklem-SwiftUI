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
/// Screen for reinstatement (işe iade) mediation fee calculation
/// The result appears under the Calculate button; a tap on it opens the details sheet
/// Legal basis: Labor Courts Law Art. 3/13, Labor Law Art. 20-2, Art. 21/7
@available(iOS 26.0, *)
struct ReinstatementView: View {

    // MARK: - Properties

    @StateObject private var viewModel: ReinstatementViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    // MARK: - Focus State
    @FocusState private var focusedField: ReinstatementFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: ReinstatementViewModel(selectedYear: selectedYear))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        inputView
            .onTapGesture {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
            .animatedBackground()
            .navigationTitle(viewModel.screenTitle)
            .navigationBarTitleDisplayMode(.inline)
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
            .onDisappear {
                focusedField = nil
            }
    }

    // MARK: - Input View

    private var inputView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: theme.spacingM) {

                    // Year Picker Section
                    yearPickerSection

                    // Agreement Status Segmented Picker
                    agreementStatusSection

                    // Conditional Input Fields
                    if viewModel.isAgreedCase {
                        agreementInputFieldsWithFocus
                    } else if viewModel.isNotAgreedCase {
                        noAgreementInputFieldsWithFocus
                    }

                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        errorMessageView(errorMessage)
                    }

                    // Calculate Button (only show after agreement status selected)
                    if viewModel.isAgreementStatusSelected {
                        calculateButton
                            .id("calculateButton")
                    }

                    // Fee under the Calculate button; opens the details
                    if let result = viewModel.calculationResult {
                        InlineFeeResult(title: LocalizationKeys.Reinstatement.totalFee.localized,
                                        amount: result.totalFee) {
                            viewModel.showResult = true
                        }
                        .id("feeResult")
                        .glassAppear()
                    }
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, theme.spacingS)
                .padding(.bottom, theme.spacingXXL)
                // The inputs of the two cases replace each other (not the automatic choice on opening)
                .animation(.glassAppear, value: viewModel.isNotAgreedCase)
                .animation(.glassAppear, value: viewModel.calculationResult != nil)
                .animation(.glassAppear, value: viewModel.errorMessage)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: focusedField) { _, newValue in
                guard let field = newValue else { return }
                withAnimation(.easeInOut(duration: 0.25)) {
                    proxy.scrollTo(field, anchor: .center)
                }
            }
            .onChange(of: viewModel.calculationResult) { _, newValue in
                guard let result = newValue else { return }
                let title = LocalizationKeys.Reinstatement.totalFee.localized
                AccessibilityNotification.Announcement("\(title): \(result.formattedTotalFee)").post()
                proxy.revealFeeResult()
            }
        }
    }

    // MARK: - Year Picker Section

    private var yearPickerSection: some View {
        YearPickerSection(
            availableYears: viewModel.availableYears,
            selectedYear: viewModel.selectedYear,
            legalReferenceText: ReinstatementConstants.getTariffSectionReference(isAgreed: viewModel.selectedAgreementStatus != .notAgreed),
            showTopPadding: false,
            onYearSelected: { viewModel.selectedYear = $0 }
        )
    }

    // MARK: - Agreement Status Section (Segmented Picker)

    private var agreementStatusSection: some View {
        VStack(spacing: theme.spacingM) {
            // Uses CommonSegmentedPicker with optional enum selection.
            CommonSegmentedPicker(
                selection: .optional($viewModel.selectedAgreementStatus),
                options: [.agreed, .notAgreed],
                accessibilityLabel: LocalizationKeys.ScreenTitle.agreementStatus.localized
            ) { status in
                Text(status.displayName)
            }

            // Helper text - shows selected status with color
            if let selected = viewModel.selectedAgreementStatus {
                HStack(spacing: theme.spacingXS) {
                    Image(systemName: selected == .agreed ? "checkmark" : "xmark")
                        .font(theme.footnote)
                        .fontWeight(.semibold)
                    Text(selected.displayName)
                        .font(theme.subheadline)
                        .fontWeight(.medium)
                }
                .foregroundStyle(selected == .agreed ? theme.success : theme.errorText)
                .transition(.opacity.combined(with: .scale))
            } else {
                Text(LocalizationKeys.AgreementStatus.selectPrompt.localized)
                    .font(theme.subheadline)
                    .foregroundStyle(theme.textSecondary)
                    .transition(.opacity)
            }
        }
        .padding(.bottom, theme.spacingM)
        .onAppear {
            // Auto-select first option if none selected (for better UX)
            if viewModel.selectedAgreementStatus == nil {
                viewModel.selectedAgreementStatus = .agreed
            }
        }
    }

    // MARK: - Agreement Input Fields (with Focus tracking)

    private var agreementInputFieldsWithFocus: some View {
        VStack(spacing: theme.spacingM) {
            // Compensation Input (İşe Başlatılmama Tazminatı)
            InputField(
                viewModel.compensationLabel,
                text: $viewModel.compensationText,
                focus: $focusedField,
                equals: .compensation,
                accessibilityLabel: viewModel.compensationLabel,
                accessibilityHint: LocalizationKeys.Accessibility.amountFieldHint.localized,
                isMissing: viewModel.isCompensationMissing
            )
            .id(ReinstatementFocusedField.compensation)
            .onChange(of: viewModel.compensationText) { _, newValue in
                var value = newValue
                viewModel.formatAmountInput(&value)
                viewModel.compensationText = value
            }

            // Idle Wage Input (Boşta Geçen Süre Ücreti)
            InputField(
                viewModel.idleWageLabel,
                text: $viewModel.idleWageText,
                focus: $focusedField,
                equals: .idleWage,
                accessibilityLabel: viewModel.idleWageLabel,
                accessibilityHint: LocalizationKeys.Accessibility.amountFieldHint.localized,
                isMissing: viewModel.isIdleWageMissing
            )
            .id(ReinstatementFocusedField.idleWage)
            .onChange(of: viewModel.idleWageText) { _, newValue in
                var value = newValue
                viewModel.formatAmountInput(&value)
                viewModel.idleWageText = value
            }

            // Other Rights Input (Diğer Haklar)
            InputField(
                viewModel.otherRightsLabel,
                text: $viewModel.otherRightsText,
                focus: $focusedField,
                equals: .otherRights,
                accessibilityLabel: viewModel.otherRightsLabel,
                accessibilityHint: LocalizationKeys.Accessibility.amountFieldHint.localized
            )
            .id(ReinstatementFocusedField.otherRights)
            .onChange(of: viewModel.otherRightsText) { _, newValue in
                var value = newValue
                viewModel.formatAmountInput(&value)
                viewModel.otherRightsText = value
            }

        }
        .glassAppear()
    }

    // MARK: - No Agreement Input Fields (with Focus tracking)

    private var noAgreementInputFieldsWithFocus: some View {
        VStack(spacing: theme.spacingM) {
            // Party Count Input (Taraf Sayısı)
            InputField(
                viewModel.partyCountLabel,
                text: $viewModel.partyCountText,
                keyboardType: .numberPad,
                focus: $focusedField,
                equals: .partyCount,
                accessibilityLabel: viewModel.partyCountLabel,
                accessibilityHint: LocalizationKeys.Accessibility.partyCountFieldHint.localized
            )
            .id(ReinstatementFocusedField.partyCount)
            .onChange(of: viewModel.partyCountText) { _, _ in
                viewModel.formatPartyCountInput()
                }
        }
        .glassAppear()
    }

    // MARK: - Error Message View

    private func errorMessageView(_ message: String) -> some View {
        ErrorBannerView(message: message)
    }

    // MARK: - Calculate Button

    private var calculateButton: some View {
        CalculateButton(
            buttonText: viewModel.calculateButtonText,
            isCalculating: viewModel.isCalculating,
            isEnabled: viewModel.isCalculateButtonEnabled
        ) {
            focusedField = nil
            viewModel.calculate()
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
            .previewDisplayName("2026 - Light Mode")

            NavigationStack {
                ReinstatementView(selectedYear: .year2025)
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("2025 - Dark Mode")
        }
    }
}
