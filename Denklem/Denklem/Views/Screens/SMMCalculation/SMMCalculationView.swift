//
//  SMMCalculationView.swift
//  Denklem
//
//  Created by ozkan on 09.01.2026.
//

import SwiftUI

// MARK: - SMM Calculation View
/// Screen for the freelance receipt (SMM): one card with the questions, the Calculate button and below
/// it what is collected from a real and from a legal person. A tap on the result opens the details.
@available(iOS 26.0, *)
struct SMMCalculationView: View {

    // MARK: - Properties

    @StateObject private var viewModel = SMMCalculationViewModel()
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    @FocusState private var focusedField: SMMFocusedField?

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
                FormMissingMark.announce([viewModel.amountLabel])
            }
            .id("calculate")

            if viewModel.calculationResult != nil {
                FormResultCard(fees: viewModel.inlineFees) {
                    viewModel.showResult = true
                }
                .id("feeResult")
                .glassAppear()
            }

            reminder
        }
        .animation(.glassAppear, value: viewModel.calculationResult != nil)
        .animation(.glassAppear, value: viewModel.errorMessage)
        .navigationTitle(viewModel.screenTitle)
        .navigationBarTitleDisplayMode(.inline)
        .tabBarGrass()
        .animatedBackground()
        .sheet(isPresented: $viewModel.showResult, onDismiss: {
            focusedField = nil
        }) {
            if let result = viewModel.calculationResult {
                SMMResultSheet(result: result)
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
            // Beside each other: the choices and the result they update fit on every screen together
            HStack(spacing: 0) {
                taxRow(label: LocalizationKeys.SMMResult.vat.localized, isIncluded: $viewModel.isVATIncluded)
                    .padding(.trailing, -theme.spacingXS)
                taxRow(label: LocalizationKeys.SMMResult.withholding.localized, isIncluded: $viewModel.isWithholdingIncluded)
                    .padding(.leading, -theme.spacingXS)
            }

            FormRow(label: viewModel.amountLabel) {
                FormAmountField(
                    text: $viewModel.amountText,
                    focus: $focusedField,
                    focusValue: .amount,
                    accessibilityLabel: viewModel.amountLabel,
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

    private func taxRow(label: String, isIncluded: Binding<Bool>) -> some View {
        FormRow(label: label, isFirst: true) {
            FormSegmentedControl(selection: isIncluded, options: [true, false]) {
                $0 ? LocalizationKeys.SMMCalculation.included.localized
                   : LocalizationKeys.SMMCalculation.excluded.localized
            }
        }
        // "Withholding Tax (20%)" is wider than its half: a second line would push its control down
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    // MARK: - Reminder

    /// A reminder, not a warning: no icon; capsule like the fields and buttons
    private var reminder: some View {
        Text(LocalizationKeys.SMMCalculation.note.localized)
            .font(theme.footnote)
            .foregroundStyle(theme.textPrimary)
            .multilineTextAlignment(.center)
            .padding(.horizontal, theme.spacingL)
            .padding(.vertical, theme.spacingS)
            .frame(maxWidth: .infinity, minHeight: theme.buttonHeight)
            .background(Color.orange.opacity(0.1), in: Capsule())
            .overlay(Capsule().stroke(Color.orange, lineWidth: theme.borderWidth))
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview("Light") {
    NavigationStack {
        SMMCalculationView()
    }
    .injectTheme(LightTheme())
}

@available(iOS 26.0, *)
#Preview("Dark") {
    NavigationStack {
        SMMCalculationView()
    }
    .injectTheme(DarkTheme())
    .preferredColorScheme(.dark)
}
