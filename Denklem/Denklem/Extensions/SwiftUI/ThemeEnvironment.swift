//
//  ThemeEnvironment.swift
//  Denklem
//
//  Created by ozkan on 03.11.2025.
//

import SwiftUI

// MARK: - Theme Environment Key

/// Environment key for theme injection
/// Allows theme to be accessed throughout the view hierarchy using @Environment
@available(iOS 26.0, *)
private struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue: ThemeProtocol = LightTheme()
}

// MARK: - Environment Values Extension

@available(iOS 26.0, *)
extension EnvironmentValues {
    /// Access the current theme from the environment
    /// Usage: @Environment(\.theme) var theme
    var theme: ThemeProtocol {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}

// MARK: - Animated Background Environment Key

/// Environment key for animated background state
/// Allows views to check if animated sky background is enabled
/// Usage: @Environment(\.isAnimatedBackground) var isAnimatedBackground
@available(iOS 26.0, *)
private struct AnimatedBackgroundKey: EnvironmentKey {
    static let defaultValue: Bool = false
}

@available(iOS 26.0, *)
extension EnvironmentValues {
    var isAnimatedBackground: Bool {
        get { self[AnimatedBackgroundKey.self] }
        set { self[AnimatedBackgroundKey.self] = newValue }
    }
}

// MARK: - Animated Background Modifier

/// Applies conditional animated sky background based on the isAnimatedBackground environment value.
/// Usage: .animatedBackground()
@available(iOS 26.0, *)
private struct AnimatedBackgroundModifier: ViewModifier {
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) var isAnimatedBackground

    func body(content: Content) -> some View {
        content.background {
            if isAnimatedBackground {
                AnimatedSkyBackground()
            } else {
                theme.background.ignoresSafeArea()
            }
        }
    }
}

// MARK: - Accent Text Modifier

/// Large text in the primary color (the amount under the Calculate button).
/// Light mode with the animated sky: the light blue would vanish on the blue sky, so the text is
/// white with a soft shadow. Everywhere else (dark mode, plain background) it is theme.primaryText.
@available(iOS 26.0, *)
private struct AccentTextModifier: ViewModifier {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    func body(content: Content) -> some View {
        let isOnLightSky = isAnimatedBackground && colorScheme == .light
        content
            .foregroundStyle(isOnLightSky ? Color.white : theme.primaryText)
            // Two layers, a tight edge and a soft one: readable also while a white cloud passes behind
            .shadow(color: isOnLightSky ? .black.opacity(0.35) : .clear, radius: 1, y: 0.5)
            .shadow(color: isOnLightSky ? .black.opacity(0.35) : .clear, radius: 4, y: 1)
    }
}

// MARK: - Menu Text Modifier

/// Text and chevron of the dropdown menus (tariff year, dispute type, court, payer).
/// Light mode: black like the other form texts — neither the light blue nor white is readable enough
/// at this size on the pale glass. Dark mode: theme.primary.
/// `isChosen` false (nothing chosen in the menu yet): the secondary text color.
@available(iOS 26.0, *)
private struct MenuTextModifier: ViewModifier {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    let isChosen: Bool

    func body(content: Content) -> some View {
        content.foregroundStyle(!isChosen ? theme.textSecondary
                                : colorScheme == .light ? theme.textPrimary : theme.primary)
    }
}

// MARK: - View Extension for Theme Injection

@available(iOS 26.0, *)
extension View {

    /// Applies animated sky background or solid theme background based on Settings toggle.
    func animatedBackground() -> some View {
        modifier(AnimatedBackgroundModifier())
    }

    /// Large primary-colored text that stays readable on the animated sky (see AccentTextModifier).
    func accentText() -> some View {
        modifier(AccentTextModifier())
    }

    /// Text or chevron of a dropdown menu: black in light mode, primary in dark mode (see MenuTextModifier).
    func menuText(isChosen: Bool = true) -> some View {
        modifier(MenuTextModifier(isChosen: isChosen))
    }

    /// Injects theme into the view hierarchy
    /// - Parameter theme: The theme to inject
    /// - Returns: View with theme injected
    func injectTheme(_ theme: ThemeProtocol) -> some View {
        self.environment(\.theme, theme)
    }
    
    /// Convenience method to inject theme based on color scheme
    /// - Parameter colorScheme: The color scheme to use
    /// - Returns: View with appropriate theme injected
    func injectTheme(for colorScheme: ColorScheme) -> some View {
        let theme: ThemeProtocol = colorScheme == .dark ? DarkTheme() : LightTheme()
        return self.environment(\.theme, theme)
    }
}
