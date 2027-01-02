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
    @Environment(\.colorScheme) private var colorScheme

    let moment: OnboardingMoment

    /// The amount field needs one; nothing is ever typed here
    @FocusState private var focus: Int?

    /// Status bar and navigation bar
    private let barHeight: CGFloat = 104
    /// Tab bar with the space below it
    private let tabBarHeight: CGFloat = 83
    private let size = OnboardingPhone.screenSize

    var body: some View {
        ZStack(alignment: .top) {
            calculationsScreen
                .coordinateSpace(.named("onboardingScreen"))
                // Moves as one piece, with everything on it
                .geometryGroup()
                // The screen below moves a little to the side, as in a real navigation
                .offset(x: moment >= .form ? -size.width * 0.3 : 0)

            // Always there, so that the plane knows its way before the screen arrives
            formScreen
                .coordinateSpace(.named("onboardingScreen"))
                .geometryGroup()
                .offset(x: moment >= .form ? 0 : size.width)

            tabBar
                .frame(height: size.height, alignment: .bottom)

            Color.black
                .opacity(moment >= .details ? 0.2 : 0)

            // Always there too, below the screen
            detailsSheet
                .coordinateSpace(.named("onboardingScreen"))
                .geometryGroup()
                .offset(y: moment >= .details ? 0 : size.height)
        }
        .frame(width: size.width, height: size.height, alignment: .top)
        .background(theme.background)
    }

    // MARK: - Calculations

    private var calculationsScreen: some View {
        // Between the navigation bar and the tab bar
        let layout = DisputeCategoryLayout(availableHeight: size.height - barHeight - tabBarHeight, availableWidth: size.width, theme: theme)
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
            .onboardingPlace(.mediationFee, during: moment)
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

                FormRow(label: LocalizationKeys.Input.agreementAmount.localized) {
                    FormAmountField(text: .constant(amountText), focus: $focus, focusValue: 0, accessibilityLabel: "")
                        .onboardingPlace(.amount, during: moment)
                }
            }

            FormCalculateButton(isCalculating: false, isEnabled: moment >= .amount, action: {}, onIncomplete: {})
                .onboardingPlace(.calculate, during: moment)

            if moment >= .fee {
                FormResultCard(
                    title: LocalizationKeys.Result.mediationFee.localized,
                    amount: OnboardingViewModel.exampleResult.amount,
                    announcesFees: false,
                    action: {}
                )
                .onboardingPlace(.fee, during: moment)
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
                .onboardingPlace(.detailFee, during: moment)

            DetailsCard {
                DetailsCardHeader(title: LocalizationKeys.Result.calculationInfo.localized)
                    .modifier(RowReveal(isRevealed: isRevealed, order: 0))
                row(LocalizationKeys.Result.agreementStatus, result.agreementStatus.displayName, order: 1, isFirst: true, isRevealed)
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

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases) { tab in
                let isSelected = tab == .home
                VStack(spacing: 1) {
                    Group {
                        if tab == .time {
                            TimeTabIcon.image(named: tab.imageName(isSelected: false), isSelected: false,
                                              day: Calendar.current.component(.day, from: Date()), colorScheme: colorScheme)
                        } else {
                            Image(tab.imageName(isSelected: isSelected))
                        }
                    }
                    .frame(height: 30)
                    Text(tab.title(currentLanguage: LocaleManager.shared.currentLanguage))
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(isSelected ? theme.tabSelected : theme.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(isSelected ? Color.gray.opacity(0.16) : .clear, in: Capsule())
            }
        }
        .padding(4)
        .glassEffect(.regular, in: Capsule())
        .padding(.horizontal, 21)
        .padding(.bottom, 21)
    }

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
