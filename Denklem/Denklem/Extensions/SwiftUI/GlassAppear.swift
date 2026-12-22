//
//  GlassAppear.swift
//  Denklem
//
//  Created by ozkan on 22.12.2026.
//

import SwiftUI

// MARK: - Glass Appear
/// The one way inputs and results appear and disappear inside a screen: they come into focus in
/// place, like glass taking shape, and do not slide in from an edge.
/// Change the look or the speed here and every screen follows.
///
/// Usage: `.glassAppear()` on the view inside the `if`, and
/// `.animation(.glassAppear, value: …)` on the container for the value that shows it.
@available(iOS 26.0, *)
extension View {
    func glassAppear() -> some View {
        modifier(GlassAppearModifier())
    }
}

@available(iOS 26.0, *)
extension Animation {
    /// Soft start and end, no bounce
    static let glassAppear: Animation = .smooth(duration: 0.4)
}

/// Blur, light scale and fade; a plain fade with Reduce Motion
@available(iOS 26.0, *)
private struct GlassAppearModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.transition(reduceMotion ? .opacity : AnyTransition(.blurReplace))
    }
}
