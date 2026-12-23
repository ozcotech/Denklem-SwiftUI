//
//  MediationFeeCard.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import SwiftUI

// MARK: - Mediation Fee Card
/// The large Mediation Fee button of the Calculations screen: a clear Liquid Glass card that lies on
/// the header photo (CalculationsHeaderPhoto), with the title, the subtitle and a round clay arrow.
/// - Apple's interactive glass: it bends the photo behind it and reacts to touch like the glass
///   buttons below it.
@available(iOS 26.0, *)
struct MediationFeeCard: View {
    @Environment(\.theme) private var theme

    let title: String
    let subtitle: String
    let accessibilityHint: String
    let layout: DisputeCategoryLayout
    let action: () -> Void

    /// Clay arrow with its own disc (DenklemCardIcons.xcassets), also drawn in miniature by the onboarding
    static let arrowImageName = "card-go"

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DisputeCategoryLayout.cornerRadius, style: .continuous)
    }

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
                // Clear glass lets the photo through: a soft shadow keeps the text crisp on light areas
                .shadow(color: .black.opacity(0.3), radius: 3, y: 1)

                Spacer(minLength: 0)

                Image(decorative: Self.arrowImageName)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: layout.iconSize, height: layout.iconSize)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, theme.spacingM)
            .frame(height: layout.cardHeight)
            .contentShape(cardShape)
        }
        // The glass gives the press response; the style adds nothing of its own
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(.clear.interactive(), in: cardShape)
        .accessibilityLabel(title)
        .accessibilityHint(accessibilityHint)
    }
}

// MARK: - Glass Label Button Style
/// Shows the label as it is: the interactive glass around the button is the press feedback
@available(iOS 26.0, *)
private struct GlassLabelButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
