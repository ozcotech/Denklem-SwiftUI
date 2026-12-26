//
//  MediationFeeCard.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import SwiftUI

// MARK: - Mediation Fee Card
/// The Mediation Fee button, the main button of the home screen: a blue, see-through Liquid Glass capsule right above the
/// tab bar and of the same size, with the title, the subtitle and a round clay arrow.
/// Also drawn by the introduction.
@available(iOS 26.0, *)
struct MediationFeeCard: View {
    @Environment(\.theme) private var theme

    let title: String
    let subtitle: String
    let accessibilityHint: String
    let layout: DisputeCategoryLayout
    let action: () -> Void

    /// Clay arrow with its own disc (DenklemCardIcons.xcassets), drawn for this size
    private static let arrowImageName = "card-go"
    private static let arrowSize: CGFloat = 44

    /// Colored, but see-through (user's wish). White text needs at least 0.7 on a white background
    /// (compared on 2026-12-27).
    private static let tintOpacity = 0.75

    var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacingS) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: layout.cardTitleFontSize, weight: .bold))
                    Text(subtitle)
                        .font(.system(size: layout.cardSubtitleFontSize, weight: .medium))
                        .opacity(0.9)
                }
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

                Spacer(minLength: 0)

                Image(decorative: Self.arrowImageName)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: Self.arrowSize, height: Self.arrowSize)
                    .accessibilityHidden(true)
            }
            .padding(.leading, theme.spacingL)
            // The same distance to the edge on three sides
            .padding(.trailing, (DisputeCategoryLayout.mainButtonHeight - Self.arrowSize) / 2)
            .frame(height: DisputeCategoryLayout.mainButtonHeight)
            .contentShape(Capsule())
        }
        // The glass gives the press response; the style adds nothing of its own
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(.clear.tint(theme.homeAction.opacity(Self.tintOpacity)).interactive(), in: Capsule())
        .accessibilityLabel(title)
        .accessibilityHint(accessibilityHint)
    }
}

// MARK: - Glass Label Button Style
/// Shows the label as it is: the interactive glass around the button is the press feedback
@available(iOS 26.0, *)
struct GlassLabelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
