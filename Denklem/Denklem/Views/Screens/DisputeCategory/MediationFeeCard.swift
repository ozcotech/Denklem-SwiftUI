//
//  MediationFeeCard.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import SwiftUI

// MARK: - Mediation Fee Card
/// The large Mediation Fee button of the Calculations screen: the handshake photo (a crop of the
/// launch image, asset `MediationCardBackground`) with a glass capsule at the bottom that holds the
/// title, the subtitle and a round chevron. The glass sits on the photo, not on another glass layer.
@available(iOS 26.0, *)
struct MediationFeeCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    let title: String
    let subtitle: String
    let layout: DisputeCategoryLayout
    let action: () -> Void

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DisputeCategoryLayout.cornerRadius, style: .continuous)
    }

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottom) {
                // Photo fills the card; as an overlay of a clear view it cannot widen the layout.
                // Slightly transparent so it does not overpower the rest of the screen.
                Color.clear
                    .overlay {
                        Image("MediationCardBackground")
                            .resizable()
                            .scaledToFill()
                            .opacity(Self.photoOpacity)
                    }
                    .clipped()
                    .accessibilityHidden(true)

                // Soft dark gradient at the bottom keeps the white text readable on the clear
                // glass capsule (stronger in dark mode, as on the start screen)
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [Color.black.opacity(0.15), Color.black.opacity(0.55)]
                        : [Color.clear, Color.black.opacity(0.4)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                capsule
                    .padding(theme.spacingS + theme.spacingXS)
            }
            .clipShape(cardShape)
            .contentShape(cardShape)
        }
        .buttonStyle(PressScaleButtonStyle())
    }

    /// Photo opacity: a light touch of transparency (the screen background shows through a little)
    private static let photoOpacity: Double = 0.85

    /// Clear glass capsule (as the start screen's Enter button) with a thin white rim:
    /// title and subtitle on the left, white round chevron on the right
    private var capsule: some View {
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

            Image(systemName: "chevron.right")
                .font(.system(size: layout.cardChevronSize * 0.4, weight: .semibold))
                .foregroundStyle(.black)
                .frame(width: layout.cardChevronSize, height: layout.cardChevronSize)
                .background(.white, in: Circle())
                .accessibilityHidden(true)
        }
        .padding(.leading, theme.spacingM + theme.spacingXS)
        .padding(.trailing, theme.spacingS)
        .padding(.vertical, theme.spacingS)
        .glassEffect(.clear, in: Capsule())
        .overlay {
            Capsule()
                .strokeBorder(.white.opacity(0.55), lineWidth: 1)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Press Feedback
/// The card is not a glass button (the photo is its surface), so it gets its own press feedback
@available(iOS 26.0, *)
private struct PressScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
