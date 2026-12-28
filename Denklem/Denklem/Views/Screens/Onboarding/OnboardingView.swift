//
//  OnboardingView.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI

// MARK: - Onboarding View
/// Short introduction to the mediation fee calculation: one phone tells the story in three steps, the glass
/// panel over its lower end says what happens. Presented by TabBarView once per `AppConstants.Onboarding.version`, and on
/// request from Settings.
@available(iOS 26.0, *)
struct OnboardingView: View {

    /// Skip, or Start on the last step: closes the introduction, the home screen is behind it
    let onFinish: () -> Void

    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var viewModel = OnboardingViewModel()

    /// VoiceOver goes to the text of the new step
    @AccessibilityFocusState private var focusedStep: Int?

    /// The panel floats at this distance from the edges of the screen, like the sheets of iOS 26
    private let panelMargin: CGFloat = 10
    private let panelCornerRadius: CGFloat = 38

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        VStack(spacing: 0) {
            skipButton
                .background(alignment: .bottom) { topFade }
                .zIndex(1)

            OnboardingPhone(moment: viewModel.moment, hasCamera: !reduceMotion)
                // A picture, not a screen: nothing in it can be used
                .accessibilityHidden(true)

            panel
                .zIndex(1)
        }
        // The panel reaches down to the edge, around the home indicator
        .ignoresSafeArea(edges: .bottom)
        .background { backdrop }
        // The phone shows the app on its plain background, whatever is set in Settings
        .environment(\.isAnimatedBackground, false)
        .contentShape(Rectangle())
        .gesture(swipe)
        .task(id: viewModel.page) { await viewModel.play(reduceMotion: reduceMotion) }
        .onChange(of: viewModel.page) { _, page in
            Task {
                // The new text must be there first
                try? await Task.sleep(for: .milliseconds(300))
                focusedStep = page
            }
        }
    }

    // MARK: - Backdrop

    private var topColor: Color { theme.iconBlue.opacity(colorScheme == .dark ? 0.30 : 0.34) }

    /// The blue of the app, light enough for the white phone screen to stand out
    private var backdrop: some View {
        LinearGradient(
            colors: [topColor, theme.iconBlue.opacity(colorScheme == .dark ? 0.10 : 0.12)],
            startPoint: .top,
            endPoint: .bottom
        )
        .background(theme.background)
        .ignoresSafeArea()
    }

    /// Close up, the phone reaches behind the status bar and the Skip button: it fades out there
    private var topFade: some View {
        topColor
            .background(theme.background)
            .mask {
                LinearGradient(stops: [.init(color: .black, location: 0.74), .init(color: .clear, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            .padding(.bottom, -28)
            // The whole phone stands below the button: its upper edge must stay clear
            .opacity(!reduceMotion && viewModel.moment.cameraY != nil ? 1 : 0)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
    }

    // MARK: - Skip

    private var skipButton: some View {
        Button(LocalizationKeys.Onboarding.skip.localized, action: onFinish)
            .font(theme.callout)
            .fontWeight(.medium)
            .foregroundStyle(theme.textPrimary)
            .frame(minWidth: 44, minHeight: 44)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, theme.spacingL)
    }

    // MARK: - Panel

    private var panel: some View {
        VStack(spacing: theme.spacingL) {
            ZStack(alignment: .top) {
                // Room for the longest of the three texts: the panel keeps its height
                ForEach(0..<viewModel.pageCount, id: \.self) { index in
                    stepText(index).hidden()
                }

                stepText(viewModel.page)
                    .accessibilityFocused($focusedStep, equals: viewModel.page)
                    .id(viewModel.page)
                    .glassAppear()
            }
            .animation(.glassAppear, value: viewModel.page)

            pageDots

            MainActionButton(
                title: viewModel.isLastPage ? LocalizationKeys.Onboarding.start.localized : LocalizationKeys.General.next.localized
            ) {
                viewModel.next(onFinish: onFinish)
            }
        }
        .frame(maxWidth: 480)
        .padding(.horizontal, theme.spacingL)
        .padding(.vertical, theme.spacingL)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: panelCornerRadius, style: .continuous))
        .padding(.horizontal, panelMargin)
        .padding(.bottom, panelMargin)
    }

    private func stepText(_ index: Int) -> some View {
        VStack(spacing: theme.spacingS) {
            Text(steps[index].title)
                .font(theme.title2)
                .foregroundStyle(theme.textPrimary)

            Text(steps[index].text)
                .font(theme.body)
                .foregroundStyle(theme.textSecondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var steps: [(title: String, text: String)] {
        typealias Keys = LocalizationKeys.Onboarding
        return [
            (Keys.step1Title.localized, Keys.step1Text.localized),
            (Keys.step2Title.localized,
             (OnboardingViewModel.asksDisputeType ? Keys.step2Text : Keys.step2TextWithoutType).localized),
            (Keys.step3Title.localized, Keys.step3Text.localized)
        ]
    }

    private var pageDots: some View {
        HStack(spacing: theme.spacingS) {
            ForEach(0..<viewModel.pageCount, id: \.self) { index in
                Capsule()
                    .fill(index == viewModel.page ? theme.primary : theme.textTertiary)
                    .frame(width: index == viewModel.page ? 20 : 8, height: 8)
            }
        }
        .animation(.glassAppear, value: viewModel.page)
        .accessibilityHidden(true)
    }

    // MARK: - Swipe

    /// Steps can be turned with the finger too; the last one closes only with its button
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                guard abs(value.translation.width) > max(40, abs(value.translation.height)) else { return }
                if value.translation.width > 0 {
                    viewModel.previous()
                } else if !viewModel.isLastPage {
                    viewModel.next(onFinish: onFinish)
                }
            }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview("Light") {
    OnboardingView(onFinish: {})
        .injectTheme(LightTheme())
}

@available(iOS 26.0, *)
#Preview("Dark") {
    OnboardingView(onFinish: {})
        .injectTheme(DarkTheme())
        .preferredColorScheme(.dark)
}
