//
//  OnboardingView.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI

// MARK: - Onboarding View
/// Short introduction to the mediation fee calculation on one screen: a paper plane flies over the phone, and each step
/// of the calculation happens where it passes. Presented by TabBarView once per `AppConstants.Onboarding.version`, and on
/// request from Settings.
@available(iOS 26.0, *)
struct OnboardingView: View {

    /// Skip, or Start after the film: closes the introduction, the home screen is behind it
    let onFinish: () -> Void

    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @StateObject private var viewModel = OnboardingViewModel()

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        VStack(spacing: theme.spacingM) {
            OnboardingPhone(moment: viewModel.moment)
                // A picture, not a screen: nothing in it can be used. VoiceOver reads one sentence about it instead.
                .accessibilityHidden(true)
                .overlay {
                    Color.clear
                        .accessibilityElement()
                        .accessibilityLabel(LocalizationKeys.Accessibility.onboardingFilm.localized)
                }

            OnboardingWords(time: viewModel.time)
                .zIndex(1)

            button
        }
        .padding(.top, theme.spacingS)
        .padding(.bottom, theme.spacingS)
        .overlayPreferenceValue(OnboardingPlacesKey.self) { places in
            GeometryReader { space in
                OnboardingPlane(route: OnboardingRoute(size: space.size, places: places), filmStart: viewModel.filmStart)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        .coordinateSpace(.named("onboarding"))
        .background { backdrop }
        // The phone shows the app on its plain background, whatever is set in Settings
        .environment(\.isAnimatedBackground, false)
        .task { await viewModel.play(reduceMotion: reduceMotion) }
    }

    // MARK: - Backdrop

    /// The blue of the app, light enough for the white phone screen to stand out
    private var backdrop: some View {
        LinearGradient(
            colors: [theme.iconBlue.opacity(colorScheme == .dark ? 0.30 : 0.34),
                     theme.iconBlue.opacity(colorScheme == .dark ? 0.10 : 0.12)],
            startPoint: .top,
            endPoint: .bottom
        )
        .background(theme.background)
        .ignoresSafeArea()
    }

    // MARK: - Button

    /// One button: Skip during the film, small and without color; afterwards it grows into Start
    private var button: some View {
        let isOver = viewModel.isOver

        return Button(action: onFinish) {
            ZStack {
                Text(LocalizationKeys.Onboarding.skip.localized)
                    .foregroundStyle(theme.textPrimary)
                    .opacity(isOver ? 0 : 1)
                Text(LocalizationKeys.Onboarding.start.localized)
                    .foregroundStyle(.white)
                    .opacity(isOver ? 1 : 0)
            }
            .font(.system(size: 18, weight: .semibold))
            .lineLimit(1)
            .frame(maxWidth: isOver ? 360 : 120)
            .frame(height: theme.buttonHeightLarge)
            // The text stays in the middle while the button grows
            .geometryGroup()
            .contentShape(Capsule())
        }
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(.regular.tint(isOver ? theme.action.opacity(MainActionButton.tintOpacity) : nil).interactive(), in: Capsule())
        .padding(.horizontal, theme.spacingL)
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
