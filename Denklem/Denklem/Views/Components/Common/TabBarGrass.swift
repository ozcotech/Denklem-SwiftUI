//
//  TabBarGrass.swift
//  Denklem
//
//  Created by ozkan on 24.12.2026.
//

import SwiftUI

// MARK: - Tab Bar Grass
/// Strip of clay grass at the lower edge of the screen (image in DenklemTabIcons.xcassets).
/// The native tab bar lies on it, so its Liquid Glass bends the grass and becomes visible.
/// Part of the animated sky scene. Screens add it with `.tabBarGrass()`.
@available(iOS 26.0, *)
struct TabBarGrass: View {
    /// Height of the image; its blades reach into the lower half of the tab bar
    static let height: CGFloat = 64

    var body: some View {
        Image(decorative: "tab-grass")
            // Repeated sideways on wide screens, never stretched
            .resizable(resizingMode: .tile)
            .frame(height: Self.height)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - Modifier

@available(iOS 26.0, *)
extension View {
    /// Grass under the animated sky, behind the tab bar; stays in place while the content scrolls.
    /// Apply it before `.animatedBackground()`.
    func tabBarGrass() -> some View {
        modifier(TabBarGrassModifier())
    }
}

/// Only with the animated sky, and only where the tab bar is at the bottom: on iPhone Duo it is a
/// side column
@available(iOS 26.0, *)
private struct TabBarGrassModifier: ViewModifier {
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    func body(content: Content) -> some View {
        content.background {
            if isAnimatedBackground {
                GeometryReader { geometry in
                    if geometry.safeAreaInsets.bottom >= TabBarGrass.height {
                        TabBarGrass()
                    }
                }
                // The keyboard neither moves the grass nor counts as a tab bar
                .ignoresSafeArea(.keyboard)
            }
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    TabBarGrass()
        .background { AnimatedSkyBackground() }
}
