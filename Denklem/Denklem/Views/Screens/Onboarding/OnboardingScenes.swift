//
//  OnboardingScenes.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Onboarding Scenes
/// The screens on the phone of the introduction: Calculations, the Mediation Fee form and the details of the fee.
/// Built from the app's own components, so they always look like the app. Only the bars are drawn here.
@available(iOS 26.0, *)
struct OnboardingScenes: View {
    @Environment(\.theme) private var theme

    let moment: OnboardingMoment

    /// The amount field needs one; nothing is ever typed here
    @FocusState private var focus: Int?

    /// Status bar and navigation bar
    private let barHeight: CGFloat = 104
    private let size = OnboardingPhone.screenSize

    var body: some View {
        ZStack(alignment: .top) {
            calculationsScreen
                // The screen below moves a little to the side, as in a real navigation
                .offset(x: moment >= .form ? -size.width * 0.3 : 0)

            if moment >= .form {
                formScreen
                    .transition(.move(edge: .trailing))
            }

            Color.black
                .opacity(moment >= .details ? 0.2 : 0)

            if moment >= .details {
                detailsSheet
                    .transition(.move(edge: .bottom))
            }
        }
        .frame(width: size.width, height: size.height, alignment: .top)
        .overlayPreferenceValue(OnboardingTouchKey.self) { places in
            GeometryReader { space in
                if let touch = moment.touch, let place = places[touch] {
                    let bounds = space[place.bounds]
                    OnboardingTouchMark()
                        .position(x: bounds.minX + bounds.width * place.point.x, y: bounds.minY + bounds.height * place.point.y)
                        .id(touch)
                }
            }
        }
        .background(theme.background)
    }

    // MARK: - Calculations

    private var calculationsScreen: some View {
        // Low enough for the Mediation Fee button at the lower end to stay above the panel
        let layout = DisputeCategoryLayout(availableHeight: 620, availableWidth: size.width, theme: theme)
        return VStack(spacing: layout.sectionSpacing) {
            Color.clear
                .frame(height: layout.headerHeight)

            DisputeSectionCard(
                categories: DisputeCategoryViewModel.calculationCategories,
                layout: layout,
                onCategoryTap: { _ in }
            )

            MediationFeeCard(
                title: DisputeCategoryType.mediationFee.displayName,
                subtitle: LocalizationKeys.DisputeCategory.mediationFeeSubtitle.localized,
                accessibilityHint: "",
                layout: layout,
                action: {}
            )
            // Right of the title, so the mark does not cover it
            .onboardingTouch(.mediationFee, at: UnitPoint(x: 0.91, y: 0.5), during: moment)
        }
        .padding(.horizontal, theme.spacingM)
        .padding(.top, barHeight)
        .frame(width: size.width, height: size.height, alignment: .top)
        .background(alignment: .top) { CalculationsHeaderPhoto(height: barHeight + layout.headerHeight) }
        .overlay(alignment: .top) { bar(title: LocalizationKeys.AppInfo.name.localized) }
        .background(theme.background)
    }

    // MARK: - Form

    private var formScreen: some View {
        VStack(spacing: theme.spacingM) {
            FormCard {
                FormRow(label: LocalizationKeys.ScreenTitle.subjectSelection.localized, isFirst: true) {
                    FormSegmentedControl(selection: .constant(true), options: [true, false]) {
                        $0 ? LocalizationKeys.CalculationType.monetary.localized
                           : LocalizationKeys.CalculationType.nonMonetary.localized
                    }
                }

                FormRow(label: LocalizationKeys.ScreenTitle.agreementStatus.localized) {
                    FormSegmentedControl(selection: .constant(AgreementSelectionType.agreed),
                                         options: AgreementSelectionType.allCases) { $0.shortName }
                }

                if OnboardingViewModel.asksDisputeType {
                    FormMenuRow(
                        label: LocalizationKeys.ScreenTitle.disputeType.localized,
                        prompt: LocalizationKeys.DisputeType.notSelected.localized,
                        options: [OnboardingViewModel.exampleDisputeType],
                        selection: moment >= .disputeType ? OnboardingViewModel.exampleDisputeType : nil,
                        title: { $0.shortName },
                        accessibilityHint: "",
                        onSelect: { _ in }
                    )
                    .onboardingTouch(.disputeType, at: UnitPoint(x: 0.8, y: 0.5), during: moment)
                }

                FormRow(label: LocalizationKeys.Input.agreementAmount.localized) {
                    FormAmountField(text: .constant(amountText), focus: $focus, focusValue: 0, accessibilityLabel: "")
                        .onboardingTouch(.amount, at: UnitPoint(x: 0.4, y: 0.5), during: moment)
                }
            }

            FormCalculateButton(isCalculating: false, isEnabled: moment >= .amount, action: {}, onIncomplete: {})
                .onboardingTouch(.calculate, at: UnitPoint(x: 0.6, y: 0.5), during: moment)

            if moment >= .fee {
                FormResultCard(
                    title: LocalizationKeys.Result.mediationFee.localized,
                    amount: OnboardingViewModel.exampleResult.amount,
                    announcesFees: false,
                    action: {}
                )
                // On the last line: the finger must not cover the fee
                .onboardingTouch(.fee, at: UnitPoint(x: 0.6, y: 0.84), during: moment)
                .glassAppear()
            }
        }
        .padding(.horizontal, theme.spacingM)
        .padding(.top, barHeight)
        .frame(width: size.width, height: size.height, alignment: .top)
        .overlay(alignment: .top) {
            bar(title: LocalizationKeys.ScreenTitle.mediationFee.localized,
                leading: "chevron.left",
                year: OnboardingViewModel.exampleResult.input.tariffYear.displayName)
        }
        .background(theme.background)
    }

    private var amountText: String {
        if moment >= .amount { return LocalizationHelper.formatNumber(OnboardingViewModel.exampleAmount) }
        return moment >= .amountBegun ? LocalizationHelper.formatNumber(OnboardingViewModel.exampleAmount / 1_000) : ""
    }

    // MARK: - Details

    private var detailsSheet: some View {
        let result = OnboardingViewModel.exampleResult
        let breakdown = result.mediationFee.calculationBreakdown
        let isRevealed = moment >= .detailRows

        return VStack(spacing: theme.spacingL) {
            HStack {
                barButton("square.and.arrow.up")
                Spacer()
                barButton("checkmark")
            }
            .foregroundStyle(theme.textSecondary)

            FeeResultCard(title: LocalizationKeys.Result.mediationFee.localized,
                          formattedAmount: LocalizationHelper.formatCurrency(result.amount))

            DetailsCard {
                DetailsCardHeader(title: LocalizationKeys.Result.calculationInfo.localized)
                    .modifier(RowReveal(isRevealed: isRevealed, order: 0))
                row(LocalizationKeys.Result.agreementStatus, result.agreementStatus.displayName, order: 1, isFirst: true, isRevealed)
                if OnboardingViewModel.asksDisputeType {
                    row(LocalizationKeys.Result.disputeType, result.disputeType.shortName, order: 2, isRevealed)
                }
                row(LocalizationKeys.Result.tariffYear, result.input.tariffYear.displayName, order: 3, isRevealed)
                row(LocalizationKeys.Input.agreementAmount,
                    LocalizationHelper.formatCurrency(OnboardingViewModel.exampleAmount), order: 4, isRevealed)
            }

            DetailsCard {
                DetailsCardHeader(title: LocalizationKeys.Result.calculationMethod.localized)
                    .modifier(RowReveal(isRevealed: isRevealed, order: 5))
                if let total = breakdown.bracketTotal {
                    row(LocalizationKeys.Result.bracketTotal, LocalizationHelper.formatCurrency(total), order: 6, isFirst: true, isRevealed)
                }
                if let minimum = breakdown.minimumFeeThreshold {
                    row(LocalizationKeys.Result.minimumFee, LocalizationHelper.formatCurrency(minimum), order: 7, isRevealed)
                }
            }
        }
        .padding(theme.spacingM)
        .frame(width: size.width, height: size.height - 58, alignment: .top)
        .background(theme.background, in: UnevenRoundedRectangle(topLeadingRadius: 38, topTrailingRadius: 38, style: .continuous))
        .overlay(alignment: .top) {
            Capsule()
                .fill(theme.textTertiary)
                .frame(width: 36, height: 5)
                .padding(.top, 6)
        }
        .padding(.top, 58)
    }

    private func row(_ key: String, _ value: String, order: Int, isFirst: Bool = false, _ isRevealed: Bool) -> some View {
        VStack(spacing: theme.spacingS) {
            if !isFirst {
                Divider()
                    .background(theme.outline.opacity(0.2))
            }
            DetailRow(label: key.localized, value: value)
        }
        .modifier(RowReveal(isRevealed: isRevealed, order: order))
    }

    // MARK: - Bars

    /// Navigation bar below the status bar
    private func bar(title: String, leading: String? = nil, year: String? = nil) -> some View {
        ZStack {
            // Like in the app: in the center only on the home screen, which has no back button
            if leading == nil {
                barTitle(title)
            }

            HStack {
                if let leading {
                    barButton(leading)
                    barTitle(title)
                }
                Spacer()
                if let year {
                    HStack(spacing: theme.spacingXS) {
                        Text(year)
                            .font(theme.callout)
                            .fontWeight(.medium)
                        Image(systemName: "chevron.down")
                            .font(theme.caption)
                            .fontWeight(.semibold)
                    }
                    .padding(.horizontal, 12)
                    .frame(height: 44)
                    .glassEffect(.regular, in: Capsule())
                }
            }
        }
        .foregroundStyle(theme.textPrimary)
        .padding(.horizontal, theme.spacingM)
        .frame(height: 44)
        .padding(.top, 52)
    }

    private func barTitle(_ title: String) -> some View {
        Text(title)
            .font(theme.headline)
            .lineLimit(1)
    }

    private func barButton(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 18, weight: .medium))
            .frame(width: 44, height: 44)
            .glassEffect(.regular, in: Circle())
    }
}
