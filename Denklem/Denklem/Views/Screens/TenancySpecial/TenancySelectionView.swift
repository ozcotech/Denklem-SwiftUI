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
/// Unified screen for tenancy fee calculation with segmented picker
/// Combines attorney fee and mediation fee calculation in a single view
/// Segmented picker switches between Attorney Fee / Mediation Fee modes
/// The result appears under the Calculate button; a tap on it opens the details sheet
@available(iOS 26.0, *)
struct TenancySelectionView: View {

    // MARK: - Properties

    @StateObject private var viewModel: TenancySelectionViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @Environment(\.dismiss) private var dismiss

    // MARK: - Focus State
    @FocusState private var focusedField: TenancySelectionFocusedField?

    // MARK: - Initialization

    init(selectedYear: TariffYear) {
        _viewModel = StateObject(wrappedValue: TenancySelectionViewModel(selectedYear: selectedYear))
    }

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        ZStack {
            // Content
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: theme.spacingL) {
                        // Year Picker
                        yearPickerSection

                        // Segmented Picker
                        feeModePicker

                        // Eviction Checkbox + Input
                        evictionSection

                        // Determination Checkbox + Input
                        determinationSection

                        // Error Message
                        if let errorMessage = viewModel.errorMessage {
                            errorMessageView(errorMessage)
                        }

                        // Calculate Button
                        calculateButton
                            .id("calculateButton")

                        // Fee under the Calculate button; opens the details
                        if viewModel.hasResult {
                            inlineResult
                                .id("feeResult")
                                .glassAppear()
                        }
                    }
                    .padding(.horizontal, theme.spacingM)
                    .padding(.top, theme.spacingS)
                    .padding(.bottom, theme.spacingXXL)
                    // On the whole column: the rows below make room smoothly while an input appears
                    .animation(.glassAppear, value: viewModel.isEvictionSelected)
                    .animation(.glassAppear, value: viewModel.isDeterminationSelected)
                    .animation(.glassAppear, value: viewModel.hasResult)
                    .animation(.glassAppear, value: viewModel.errorMessage)
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: focusedField) { _, newValue in
                    guard let field = newValue else { return }
                    withAnimation(.easeInOut(duration: 0.25)) {
                        proxy.scrollTo(field, anchor: .center)
                    }
                }
                .onChange(of: viewModel.isEvictionSelected) { _, isSelected in
                    if isSelected {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            proxy.scrollTo(TenancySelectionFocusedField.evictionAmount, anchor: .center)
                        }
                    }
                }
                .onChange(of: viewModel.hasResult) { _, hasResult in
                    guard hasResult else { return }
                    let fees = viewModel.inlineFees.map { "\($0.title): \(LocalizationHelper.formatCurrency($0.amount))" }
                    AccessibilityNotification.Announcement(fees.joined(separator: ", ")).post()
                    proxy.revealFeeResult()
                }
            }
        }
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
        .animatedBackground()
        .navigationTitle(viewModel.screenTitle)
        .navigationBarTitleDisplayMode(.inline)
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
        .onDisappear {
            focusedField = nil
        }
    }

    // MARK: - Year Picker Section

    /// Attorney fee mode uses the attorney fee tariff years (2025–2027),
    /// mediation fee mode uses the mediation tariff years
    @ViewBuilder
    private var yearPickerSection: some View {
        if viewModel.isAttorneyFeeMode {
            YearPickerSection(
                availableYears: viewModel.availableAttorneyYears,
                selectedYear: viewModel.selectedAttorneyYear,
                onYearSelected: { viewModel.selectedAttorneyYear = $0 }
            )
        } else {
            YearPickerSection(
                availableYears: viewModel.availableYears,
                selectedYear: viewModel.selectedYear,
                onYearSelected: { viewModel.selectedYear = $0 }
            )
        }
    }

    // MARK: - Fee Mode Segmented Picker

    private var feeModePicker: some View {
        // Uses CommonSegmentedPicker with required enum selection.
        CommonSegmentedPicker(
            selection: .required($viewModel.selectedFeeMode),
            options: [
                TenancyCalculationConstants.TenancyFeeMode.attorneyFee,
                TenancyCalculationConstants.TenancyFeeMode.mediationFee
            ],
            accessibilityLabel: LocalizationKeys.RentSpecial.selectionScreenTitle.localized
        ) { mode in
            Text(mode == .attorneyFee
                 ? LocalizationKeys.RentSpecial.pickerAttorneyFee.localized
                 : LocalizationKeys.RentSpecial.pickerMediationFee.localized)
        }
    }

    // MARK: - Eviction Section

    private var evictionSection: some View {
        VStack(spacing: theme.spacingS) {
            // Checkbox
            tenancyTypeCheckbox(
                type: .eviction,
                isSelected: viewModel.isEvictionSelected,
                action: { viewModel.toggleEviction() }
            )

            // Conditional Input
            if viewModel.isEvictionSelected {
                InputField(
                    LocalizationKeys.RentSpecial.evictionAmountLabel.localized,
                    text: $viewModel.evictionAmountText,
                    focus: $focusedField,
                    equals: .evictionAmount,
                    accessibilityLabel: LocalizationKeys.RentSpecial.evictionAmountLabel.localized,
                    accessibilityHint: LocalizationKeys.Accessibility.amountFieldHint.localized,
                    isMissing: viewModel.isEvictionAmountMissing
                )
                .id(TenancySelectionFocusedField.evictionAmount)
                .onChange(of: viewModel.evictionAmountText) { oldValue, newValue in
                    var value = newValue
                    viewModel.formatAmountInput(&value, previous: oldValue)
                    viewModel.evictionAmountText = value
                }
                .glassAppear()
            }
        }
    }

    // MARK: - Determination Section

    private var determinationSection: some View {
        VStack(spacing: theme.spacingS) {
            // Checkbox
            tenancyTypeCheckbox(
                type: .determination,
                isSelected: viewModel.isDeterminationSelected,
                action: { viewModel.toggleDetermination() }
            )

            // Conditional Input
            if viewModel.isDeterminationSelected {
                InputField(
                    LocalizationKeys.RentSpecial.determinationAmountLabel.localized,
                    text: $viewModel.determinationAmountText,
                    focus: $focusedField,
                    equals: .determinationAmount,
                    accessibilityLabel: LocalizationKeys.RentSpecial.determinationAmountLabel.localized,
                    accessibilityHint: LocalizationKeys.Accessibility.amountFieldHint.localized,
                    isMissing: viewModel.isDeterminationAmountMissing
                )
                .id(TenancySelectionFocusedField.determinationAmount)
                .onChange(of: viewModel.determinationAmountText) { oldValue, newValue in
                    var value = newValue
                    viewModel.formatAmountInput(&value, previous: oldValue)
                    viewModel.determinationAmountText = value
                }
                .glassAppear()
            }
        }
    }

    // MARK: - Checkbox Component

    private func tenancyTypeCheckbox(
        type: TenancyCalculationConstants.TenancyType,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: theme.spacingM) {
                // Same round checkbox as the choices on the Dispute Type screen
                GlassCheckbox(isChecked: isSelected,
                              shape: .circle,
                              size: .medium,
                              color: theme.success)

                VStack(alignment: .leading, spacing: theme.spacingXS) {
                    Text(type.displayName)
                        .font(theme.body)
                        .fontWeight(.medium)
                        .foregroundStyle(theme.textPrimary)

                    Text(type.inputDescription)
                        .font(theme.footnote)
                        .foregroundStyle(theme.textSecondary)
                        .lineLimit(2, reservesSpace: true)
                }

                Spacer()
            }
            .padding(theme.spacingM)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            // Selected row: a light tint of the checkbox color on the glass
            .glassEffect((isAnimatedBackground ? Glass.clear : Glass.regular)
                .tint(isSelected ? theme.success.opacity(ToggleButtonPair.selectedTintOpacity) : nil),
                         in: RoundedRectangle(cornerRadius: theme.cornerRadiusXL, style: .continuous))
        }
        // Passes the press to the checkbox, whose glass cap swells
        .buttonStyle(GlassCheckboxButtonStyle())
        .accessibilityLabel(type.displayName)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityRemoveTraits(isSelected ? [] : [.isSelected])
        .accessibilityHint(LocalizationKeys.Accessibility.checkboxHint.localized)
        .animation(.snappy(duration: 0.25), value: isSelected)
    }

    // MARK: - Error Message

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

    // MARK: - Inline Result

    private var inlineResult: some View {
        VStack(spacing: theme.spacingXS) {
            ForEach(viewModel.inlineFees, id: \.title) { fee in
                InlineFeeResult(title: fee.title, amount: fee.amount) {
                    viewModel.showResult = true
                }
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
