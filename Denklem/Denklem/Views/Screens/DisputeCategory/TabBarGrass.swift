//
//  TabBarGrass.swift
//  Denklem
//
//  Created by ozkan on 24.12.2026.
//

import SwiftUI

// MARK: - Tab Bar Grass
/// Strip of clay grass at the lower edge of the Calculations screen (image in DenklemTabIcons.xcassets).
/// The native tab bar lies on it, so its Liquid Glass bends the grass and becomes visible.
/// Part of the animated sky scene: the screen shows it only while the animated background is on.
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

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    TabBarGrass()
        .background { AnimatedSkyBackground() }
}
