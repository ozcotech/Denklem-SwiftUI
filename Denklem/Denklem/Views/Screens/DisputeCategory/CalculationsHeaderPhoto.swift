//
//  CalculationsHeaderPhoto.swift
//  Denklem
//
//  Created by ozkan on 20.12.2026.
//

import SwiftUI

// MARK: - Photo Focus
/// Where a photo taller than its frame is held: three quarters of the surplus height is cut from
/// the top, one quarter from the bottom. Keeps the hands below the title on iPhone SE.
private extension VerticalAlignment {
    enum PhotoFocus: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { context.height * 0.75 }
    }
    static let photoFocus = VerticalAlignment(PhotoFocus.self)
}

// MARK: - Calculations Header Photo
/// The handshake photo behind the top of the Calculations screen: edge to edge, from behind the
/// status bar down to the Mediation Fee card, with rounded bottom corners.
/// A background only: not a button, does not scroll, hidden from VoiceOver.
@available(iOS 26.0, *)
struct CalculationsHeaderPhoto: View {
    @Environment(\.colorScheme) private var colorScheme

    /// Full height, including the part behind the status bar and the navigation bar
    let height: CGFloat
    /// Smaller in the onboarding's miniature of the screen
    var bottomCornerRadius: CGFloat = 32

    var body: some View {
        // As an overlay of a clear view the photo fills the header and cannot widen the layout
        Color.clear
            .frame(height: height)
            .overlay(alignment: Alignment(horizontal: .center, vertical: .photoFocus)) {
                Image("CalculationsHeader")
                    .resizable()
                    .scaledToFill()
            }
            .overlay { shade }
            .clipShape(UnevenRoundedRectangle(
                bottomLeadingRadius: bottomCornerRadius,
                bottomTrailingRadius: bottomCornerRadius,
                style: .continuous
            ))
            .accessibilityHidden(true)
    }

    /// Top: a wash of the screen's own tone (light or dark), so the title and the status bar keep
    /// their normal colors and stay readable. Bottom: darker, for the white text on the clear glass
    /// card. The hands in between stay clear.
    private var shade: some View {
        let isDark = colorScheme == .dark
        return ZStack {
            LinearGradient(
                stops: [
                    .init(color: isDark ? .black.opacity(0.6) : .white.opacity(0.75), location: 0),
                    .init(color: isDark ? .black.opacity(0.4) : .white.opacity(0.55), location: 0.25),
                    .init(color: isDark ? .black.opacity(0.15) : .white.opacity(0), location: 0.5)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            LinearGradient(
                colors: [.black.opacity(isDark ? 0.15 : 0), .black.opacity(isDark ? 0.6 : 0.45)],
                startPoint: UnitPoint(x: 0.5, y: 0.6),
                endPoint: .bottom
            )
        }
    }
}
