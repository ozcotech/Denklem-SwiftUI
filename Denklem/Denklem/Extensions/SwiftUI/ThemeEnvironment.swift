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

// MARK: - Accent Color Modifier

/// Color of menu choices and amounts.
/// Light mode: the navy of the app (what is read is navy, what is tapped is blue). Dark mode: the normal text color. Navy text cannot
/// be read on the dark cards, and a lighter blue beside the blue button looks like a second color.
@available(iOS 26.0, *)
private struct AccentColorModifier: ViewModifier {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var isActive = true

    func body(content: Content) -> some View {
        content.foregroundStyle(!isActive ? theme.textSecondary
                                : colorScheme == .light ? theme.primaryText : theme.textPrimary)
    }
}

// MARK: - View Extension for Theme Injection

@available(iOS 26.0, *)
extension View {

    /// Applies animated sky background or solid theme background based on Settings toggle.
    func animatedBackground() -> some View {
        modifier(AnimatedBackgroundModifier())
    }

    /// A calculated amount: navy in light mode, the normal text color in dark mode.
    func accentText() -> some View {
        modifier(AccentColorModifier())
    }

    /// Text or chevron of a dropdown menu, in the same color as the amounts.
    /// `isChosen` false (nothing chosen yet): the secondary text color.
    func menuText(isChosen: Bool = true) -> some View {
        modifier(AccentColorModifier(isActive: isChosen))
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
