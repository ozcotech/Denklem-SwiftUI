//
//  OnboardingView.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI

// MARK: - Onboarding View
/// Short introduction to the steps of the mediation fee calculation (3 pages).
/// Presented by TabBarView once per `AppConstants.Onboarding.version`, and on request from Settings.
@available(iOS 26.0, *)
struct OnboardingView: View {

    /// Skip, or Start on the last page: closes the introduction and opens the mediation fee calculation
    let onFinish: () -> Void

    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @StateObject private var viewModel = OnboardingViewModel()

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        ZStack {
            TabView(selection: $viewModel.page) {
                OnboardingPage(number: 1,
                               title: LocalizationKeys.Onboarding.step1Title.localized,
                               text: LocalizationKeys.Onboarding.step1Text.localized,
                               designSize: OpenCalculationIllustration.designSize) {
                    OpenCalculationIllustration()
                }
                .tag(0)

                OnboardingPage(number: 2,
                               title: LocalizationKeys.Onboarding.step2Title.localized,
                               text: LocalizationKeys.Onboarding.step2Text.localized,
                               designSize: EnterDetailsIllustration.designSize) {
                    EnterDetailsIllustration()
                }
                .tag(1)

                OnboardingPage(number: 3,
                               title: LocalizationKeys.Onboarding.step3Title.localized,
                               text: LocalizationKeys.Onboarding.step3Text.localized,
                               designSize: ResultIllustration.designSize) {
                    ResultIllustration()
                }
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            controls
        }
        .animatedBackground()
    }

    /// Skip at the top, page dots and Next/Start at the bottom, over the full-screen pages
    private var controls: some View {
        VStack(spacing: theme.spacingM) {
            HStack {
                Spacer()
                Button(LocalizationKeys.Onboarding.skip.localized, action: onFinish)
                    .font(theme.body)
                    .foregroundStyle(theme.primary)
                    .frame(minWidth: 44, minHeight: 44)
            }

            Spacer()

            pageDots

            Button {
                withAnimation { viewModel.next(onFinish: onFinish) }
            } label: {
                HStack(spacing: theme.spacingM) {
                    Text(viewModel.isLastPage ? LocalizationKeys.Onboarding.start.localized : LocalizationKeys.General.next.localized)
                        .font(theme.body)
                        .fontWeight(.semibold)

                    if !viewModel.isLastPage {
                        // Plain chevron in a circle, as on the Calculate button
                        Image(systemName: "chevron.right.circle.fill")
                            .font(theme.body)
                            .fontWeight(.semibold)
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(theme.textPrimary)
                .frame(maxWidth: .infinity)
                .frame(height: theme.buttonHeight)
            }
            .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
        }
        .padding(.horizontal, theme.spacingM)
        .padding(.bottom, theme.spacingM)
    }

    private var pageDots: some View {
        HStack(spacing: theme.spacingS) {
            ForEach(0..<viewModel.pageCount, id: \.self) { index in
                Capsule()
                    .fill(index == viewModel.page ? theme.primary : theme.textTertiary)
                    .frame(width: index == viewModel.page ? 20 : 8, height: 8)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.easeInOut(duration: theme.fastAnimationDuration), value: viewModel.page)
        .accessibilityHidden(true)
    }
}

// MARK: - Onboarding Page

/// One step as a full screen: the illustration at phone size, the step text below it.
/// Top and bottom insets keep both clear of the floating Skip and Next controls.
@available(iOS 26.0, *)
private struct OnboardingPage<Illustration: View>: View {
    let number: Int
    let title: String
    let text: String
    let designSize: CGSize
    @ViewBuilder let illustration: Illustration

    @Environment(\.theme) var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacingL) {
            FitToSpace(designSize: designSize) { illustration }
                .allowsHitTesting(false)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: theme.spacingS) {
                HStack(spacing: theme.spacingS) {
                    Text("\(number)")
                        .font(theme.subheadline)
                        .fontWeight(.bold)
                        .foregroundStyle(theme.primary)
                        .frame(width: 28, height: 28)
                        .background(theme.primary.opacity(0.16), in: Circle())
                        .accessibilityHidden(true)

                    Text(title)
                        .font(theme.title3)
                        .foregroundStyle(theme.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                }

                Text(text)
                    .font(theme.body)
                    .foregroundStyle(theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, theme.spacingL)
        .padding(.top, 52)
        .padding(.bottom, 124)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Layout & Animation Helpers

/// Draws content at its design size and scales it down to the space available (never above 1:1)
private struct FitToSpace<Content: View>: View {
    let designSize: CGSize
    @ViewBuilder let content: Content

    var body: some View {
        GeometryReader { proxy in
            let scale = min(1, proxy.size.width / designSize.width, proxy.size.height / designSize.height)
            content
                .frame(width: designSize.width, height: designSize.height)
                .clipped()
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}

/// Advances `step` through 0..<count in a loop and keeps the last step on screen for `hold` seconds;
/// each change animates for `animation` seconds. Shows the last step without motion when Reduce Motion is on
private struct StepLoop: ViewModifier {
    @Binding var step: Int
    let count: Int
    let interval: Double
    var hold: Double = 2.5
    var animation: Double = 0.4

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.task {
            guard !reduceMotion else {
                step = count - 1
                return
            }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(step == count - 1 ? hold : interval))
                withAnimation(.easeInOut(duration: animation)) { step = (step + 1) % count }
            }
        }
    }
}

/// Glowing outline around the element to tap
@available(iOS 26.0, *)
private struct TapHint: ViewModifier {
    let isActive: Bool
    let cornerRadius: CGFloat

    @Environment(\.theme) var theme

    func body(content: Content) -> some View {
        content.overlay {
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(theme.primary, lineWidth: 2)
                .shadow(color: theme.primary.opacity(0.6), radius: 6)
                .opacity(isActive ? 1 : 0)
        }
    }
}

// MARK: - Page 1: Open the Calculation

/// The two ways in: the Enter button on the start screen, or Mediation Fee in Calculations
@available(iOS 26.0, *)
private struct OpenCalculationIllustration: View {
    static let designSize = CGSize(width: 340, height: 300)

    @Environment(\.theme) var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0

    var body: some View {
        // No "or" between the phones: the alternating tap hint already shows the two ways
        // (the word did not fit and broke into "vey / a")
        HStack(spacing: theme.spacingL) {
            startScreen
            toolsScreen
        }
        .modifier(StepLoop(step: $step, count: 2, interval: 1.4, hold: 1.4))
    }

    private var startScreen: some View {
        ZStack {
            Image("AppStartBackground")
                .resizable()
                .scaledToFill()
                .frame(width: 150, height: 300)
            LinearGradient(colors: [.black.opacity(0.25), .black.opacity(0.65)], startPoint: .top, endPoint: .bottom)

            VStack(spacing: 10) {
                Text(LocalizationKeys.AppInfo.name.localized)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.top, theme.spacingL)
                Spacer()
                Text(LocalizationKeys.Start.enterButton.localized)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(.white.opacity(0.15), in: Capsule())
                    .overlay(Capsule().stroke(.white.opacity(0.3), lineWidth: 1))
                    .modifier(TapHint(isActive: step == 0 || reduceMotion, cornerRadius: 18))
                miniTabBar(selected: .home, background: .black.opacity(0.4))
            }
            .padding(12)
        }
        .frame(width: 150, height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 28))
    }

    /// The Calculations screen in miniature: the handshake card, then the 2 × 4 buttons
    /// (icon tiles in the screen's row colors, bars in place of the titles)
    private var toolsScreen: some View {
        VStack(spacing: 6) {
            Text(LocalizationKeys.Tools.title.localized)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(theme.textPrimary)

            mediationCard
                .modifier(TapHint(isActive: step == 1 || reduceMotion, cornerRadius: 12))

            // Blue group, slightly wider gap, green group (as on the screen)
            VStack(spacing: 7) {
                let groupSize = 2 * DisputeCategoryLayout.rowsPerGroup
                miniGrid(Array(categories.prefix(groupSize)))
                miniGrid(Array(categories.dropFirst(groupSize)))
            }

            Spacer(minLength: 0)
            miniTabBar(selected: .tools, background: theme.surfaceElevated)
                .overlay(Capsule().stroke(theme.outline.opacity(0.3), lineWidth: 1))
        }
        .padding(12)
        .frame(width: 150, height: 300)
        .background(theme.background, in: RoundedRectangle(cornerRadius: 28))
        .overlay(RoundedRectangle(cornerRadius: 28).stroke(theme.outline.opacity(0.3), lineWidth: 1))
    }

    /// Mediation Fee card: the photo, a dark fade at the bottom, the capsule with the title
    /// and the white round chevron
    private var mediationCard: some View {
        Color.clear
            .frame(height: 84)
            .overlay {
                Image("MediationCardBackground")
                    .resizable()
                    .scaledToFill()
                    .opacity(0.85)
            }
            .overlay {
                LinearGradient(colors: [.clear, .black.opacity(0.5)], startPoint: .center, endPoint: .bottom)
            }
            .overlay(alignment: .bottom) {
                HStack(spacing: 4) {
                    Text(DisputeCategoryType.mediationFee.displayName)
                        .font(.system(size: 8, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 6, weight: .bold))
                        .foregroundStyle(.black)
                        .frame(width: 14, height: 14)
                        .background(.white, in: Circle())
                }
                .padding(.leading, 7)
                .padding(.trailing, 3)
                .padding(.vertical, 3)
                .background(.white.opacity(0.18), in: Capsule())
                .padding(5)
            }
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    /// The screen's buttons with their indexes (the row colors follow the index)
    private var categories: [(offset: Int, element: DisputeCategoryType)] {
        Array(DisputeCategoryViewModel.calculationCategories.enumerated())
    }

    private func miniGrid(_ items: [(offset: Int, element: DisputeCategoryType)]) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 5), GridItem(.flexible())], spacing: 5) {
            ForEach(items, id: \.element) { index, category in
                miniButton(systemImage: category.capsuleSystemImage,
                           color: DisputeSectionCard.iconColor(at: index, theme: theme))
            }
        }
    }

    /// One small button: tinted icon tile and two bars in place of the title
    private func miniButton(systemImage: String, color: Color) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 7, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 15, height: 15)
                .background(color.opacity(0.22), in: RoundedRectangle(cornerRadius: 4))
            VStack(alignment: .leading, spacing: 3) {
                Capsule().frame(width: 26, height: 3)
                Capsule().frame(width: 16, height: 3)
            }
            .foregroundStyle(theme.textTertiary.opacity(0.5))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 5)
        .frame(height: 28)
        .background(theme.surfaceElevated, in: RoundedRectangle(cornerRadius: 8))
        // Outline: in light mode the white button would vanish on the white screen
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(theme.outline.opacity(0.3), lineWidth: 1))
    }

    private func miniTabBar(selected: TabItem, background: Color) -> some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases) { tab in
                Image(systemName: tab.systemImage)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(tab == selected ? theme.primary : theme.textSecondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .frame(height: 26)
        .background(background, in: Capsule())
    }
}

// MARK: - Page 2: Enter the Details

/// The mediation fee screen filling in step by step, drawn with the app's own components
@available(iOS 26.0, *)
private struct EnterDetailsIllustration: View {
    static let designSize = CGSize(width: 320, height: 330)

    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @State private var step = 0

    var body: some View {
        VStack(spacing: 0) {
            YearPickerSection(
                availableYears: [OnboardingViewModel.exampleResult.input.tariffYear],
                selectedYear: OnboardingViewModel.exampleResult.input.tariffYear,
                onYearSelected: { _ in }
            )

            Group {
                CableConnector(mode: .fork(leftActive: true, rightActive: false,
                                           leftColor: theme.primary, rightColor: theme.primary, from: .center))
                ToggleButtonPair(leftTitle: LocalizationKeys.CalculationType.monetary.localized,
                                 rightTitle: LocalizationKeys.CalculationType.nonMonetary.localized,
                                 isLeftSelected: true, onLeftTap: {}, onRightTap: {})
            }
            .opacity(step >= 1 ? 1 : 0)

            Group {
                CableConnector(mode: .fork(leftActive: true, rightActive: false,
                                           leftColor: theme.success, rightColor: theme.error,
                                           from: .left, hideInactive: true))
                ToggleButtonPair(leftTitle: AgreementSelectionType.agreed.displayName,
                                 rightTitle: AgreementSelectionType.notAgreed.displayName,
                                 isLeftSelected: true, leftColor: theme.success, rightColor: theme.error,
                                 onLeftTap: {}, onRightTap: {})
            }
            .opacity(step >= 2 ? 1 : 0)

            Group {
                CableConnector(mode: .bend(active: true, color: theme.success, from: .left))
                HStack {
                    Text(OnboardingViewModel.exampleDisputeType.displayName)
                        .font(theme.subheadline)
                        .fontWeight(.medium)
                        .foregroundStyle(theme.primary)
                    Spacer()
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption2)
                        .foregroundStyle(theme.primary)
                }
                .padding(.horizontal, theme.spacingM)
                .frame(height: theme.buttonHeight)
                .glassEffect(isAnimatedBackground ? .clear : .regular)
            }
            .opacity(step >= 3 ? 1 : 0)

            Group {
                CableConnector(mode: .straight(active: true, color: theme.success))
                Text(LocalizationHelper.formatNumber(OnboardingViewModel.exampleAmount))
                    .font(theme.body)
                    .fontWeight(.medium)
                    .foregroundStyle(theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .frame(height: theme.buttonHeight)
                    .glassEffect(isAnimatedBackground ? .clear : .regular)
            }
            .opacity(step >= 4 ? 1 : 0)

            Group {
                CableConnector(mode: .straight(active: true, color: theme.success))
                CalculateButton(buttonText: LocalizationKeys.General.calculate.localized,
                                isCalculating: false, isEnabled: true, action: {})
                    .modifier(TapHint(isActive: step >= 5, cornerRadius: theme.buttonHeight / 2))
            }
            .opacity(step >= 5 ? 1 : 0)
        }
        // Brisk fill-in (user: 0.6 s per step was too slow), then a short look at the full form
        .modifier(StepLoop(step: $step, count: 6, interval: 0.35, hold: 1.8, animation: 0.25))
    }
}

// MARK: - Page 3: Review the Result

/// The fee card is tapped and the calculation details slide up
@available(iOS 26.0, *)
private struct ResultIllustration: View {
    static let designSize = CGSize(width: 330, height: 380)

    @Environment(\.theme) var theme
    @State private var step = 0

    private var breakdown: CalculationBreakdown {
        OnboardingViewModel.exampleResult.mediationFee.calculationBreakdown
    }

    var body: some View {
        ZStack(alignment: .top) {
            FeeResultCard(title: LocalizationKeys.Result.mediationFee.localized,
                          formattedAmount: LocalizationHelper.formatCurrency(OnboardingViewModel.exampleResult.amount),
                          amountFontSize: 32,
                          showShadow: true)
                .overlay {
                    Circle()
                        .stroke(theme.textPrimary, lineWidth: 2)
                        .frame(width: 44, height: 44)
                        .scaleEffect(step == 1 ? 1 : 0.6)
                        .opacity(step == 1 ? 0.8 : 0)
                }
                .padding(.top, theme.spacingS)

            detailSheet
                .frame(maxHeight: .infinity, alignment: .bottom)
                .offset(y: step >= 2 ? 0 : 280)
        }
        .modifier(StepLoop(step: $step, count: 4, interval: 1.1))
    }

    private var detailSheet: some View {
        VStack(spacing: theme.spacingS) {
            Capsule()
                .fill(theme.textTertiary)
                .frame(width: 36, height: 5)

            DetailRow(label: LocalizationKeys.Result.agreementStatus.localized,
                      value: AgreementStatus.agreed.displayName)
            Divider()
            DetailRow(label: LocalizationKeys.Result.disputeType.localized,
                      value: OnboardingViewModel.exampleDisputeType.displayName)
            Divider()
            DetailRow(label: LocalizationKeys.Result.tariffYear.localized,
                      value: OnboardingViewModel.exampleResult.input.tariffYear.displayName)
            Divider()
            DetailRow(label: LocalizationKeys.Input.agreementAmount.localized,
                      value: LocalizationHelper.formatCurrency(OnboardingViewModel.exampleAmount))
            Divider()
            if breakdown.usedMinimumFee, let minimumFee = breakdown.minimumFeeThreshold {
                DetailRow(label: LocalizationKeys.Result.minimumFee.localized,
                          value: LocalizationHelper.formatCurrency(minimumFee))
            } else {
                DetailRow(label: LocalizationKeys.Result.bracketTotal.localized,
                          value: LocalizationHelper.formatCurrency(breakdown.bracketTotal ?? OnboardingViewModel.exampleResult.amount))
            }
        }
        .padding(theme.spacingM)
        .background(theme.surfaceElevated,
                    in: UnevenRoundedRectangle(topLeadingRadius: 22, topTrailingRadius: 22))
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    OnboardingView(onFinish: {})
        .injectTheme(DarkTheme())
        .preferredColorScheme(.dark)
}
