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
/// title, the subtitle and a round chevron.
/// - The capsule is a real button on Apple's interactive Liquid Glass, so it reacts to touch like the
///   glass buttons below it. The photo around it is a plain button with the same action: a tap
///   anywhere on the card opens the screen. VoiceOver sees only the capsule.
/// - Each time the screen appears the chevron nudges forward once (SF Symbol wiggle, about 1 s);
///   skipped when Reduce Motion is on.
@available(iOS 26.0, *)
struct MediationFeeCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let title: String
    let subtitle: String
    let accessibilityHint: String
    let layout: DisputeCategoryLayout
    let action: () -> Void

    /// Toggling it plays the chevron's one-time nudge
    @State private var chevronNudge = false

    /// Photo opacity: a light touch of transparency (the screen background shows through a little)
    private static let photoOpacity: Double = 0.85

    /// Short pause after the screen appears, so the nudge is seen and not lost in the transition
    private static let nudgeDelay: Duration = .milliseconds(500)

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: DisputeCategoryLayout.cornerRadius, style: .continuous)
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Photo area: plain button (dims a little on press); the capsule speaks for the card
            Button(action: action) {
                photo
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)

            capsuleButton
                .padding(theme.spacingS + theme.spacingXS)
        }
        .clipShape(cardShape)
        .task {
            guard !reduceMotion else { return }
            try? await Task.sleep(for: Self.nudgeDelay)
            chevronNudge.toggle()
        }
    }

    /// Photo with a soft dark gradient at the bottom that keeps the white text readable on the
    /// clear glass capsule (stronger in dark mode, as on the start screen)
    private var photo: some View {
        ZStack {
            // As an overlay of a clear view the photo fills the card and cannot widen the layout
            Color.clear
                .overlay {
                    Image("MediationCardBackground")
                        .resizable()
                        .scaledToFill()
                        .opacity(Self.photoOpacity)
                }
                .clipped()

            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color.black.opacity(0.15), Color.black.opacity(0.65)]
                    : [Color.clear, Color.black.opacity(0.5)],
                startPoint: .center,
                endPoint: .bottom
            )
        }
        .contentShape(Rectangle())
    }

    /// Clear interactive glass capsule (the same glass as the start screen's Enter button):
    /// title and subtitle on the left, white round chevron on the right
    private var capsuleButton: some View {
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

                Image(systemName: "chevron.right")
                    .font(.system(size: layout.cardChevronSize * 0.4, weight: .semibold))
                    .foregroundStyle(.black)
                    .symbolEffect(.wiggle.forward, value: chevronNudge)
                    .frame(width: layout.cardChevronSize, height: layout.cardChevronSize)
                    .background(.white, in: Circle())
                    .accessibilityHidden(true)
            }
            .padding(.leading, theme.spacingM + theme.spacingXS)
            .padding(.trailing, theme.spacingS)
            .padding(.vertical, theme.spacingS)
            .contentShape(Capsule())
        }
        // The glass gives the press response; the style adds nothing of its own
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(.clear.interactive(), in: Capsule())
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
