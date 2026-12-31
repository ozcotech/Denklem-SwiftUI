//
//  MediationFeeCard.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import SwiftUI

// MARK: - Mediation Fee Card
/// The Mediation Fee button, the main button of the home screen: a blue, see-through Liquid Glass card right above the
/// tab bar, as wide as the small buttons above it, with a clay calculator, the title, the subtitle and a thin arrow.
/// The calculator stands in the column of the icons above, the texts start under the texts above.
/// Also drawn by the introduction.
@available(iOS 26.0, *)
struct MediationFeeCard: View {
    @Environment(\.theme) private var theme

    let title: String
    let subtitle: String
    let accessibilityHint: String
    let layout: DisputeCategoryLayout
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: DisputeCategoryLayout.cornerRadius, style: .continuous)

    var body: some View {
        Button(action: action) {
            HStack(spacing: layout.iconSpacing) {
                CardIcon(category: .mediationFee, size: layout.cardIconSize)
                    .frame(width: layout.iconSize)

                VStack(alignment: .leading, spacing: 3) {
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

                Image(systemName: "chevron.right")
                    .font(.system(size: DisputeCategoryLayout.cardArrowFontSize, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.trailing, DisputeCategoryLayout.cardArrowInset)
                    .accessibilityHidden(true)
            }
            // The same side padding as the glass button style gives the small buttons
            .padding(.horizontal, DisputeCategoryLayout.glassHorizontalPadding / 2)
            .frame(height: layout.mainButtonHeight)
            .contentShape(shape)
        }
        // The glass gives the press response; the style adds nothing of its own.
        // Regular glass, as on the small buttons and MainActionButton: it brings Apple's soft shadow, clear glass has none
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(.regular.tint(theme.action.opacity(MainActionButton.tintOpacity)).interactive(), in: shape)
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
