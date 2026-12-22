//
//  RectangleButton.swift
//  Denklem
//
//  Created by ozkan on 30.01.2026.
//

import SwiftUI

/// A Liquid Glass button for the Calculations screen: a tinted rounded-square icon tile
/// on the left, the title (and an optional small subtitle) on its right.
/// Sizes come from the caller (see DisputeCategoryLayout), so the content grows with the button.
@available(iOS 26.0, *)
struct RectangleButton: View {
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let systemImage: String
    let iconColor: Color
    let text: String
    /// Optional small second line under the text (e.g. "Tahliye / Tespit" under "Kira")
    var subtitle: String? = nil
    let textColor: Color
    let tileSize: CGFloat
    let tileSpacing: CGFloat
    let titleFontSize: CGFloat
    let subtitleFontSize: CGFloat
    let cornerRadius: CGFloat
    let action: () -> Void

    private static let chevronSize: CGFloat = 11

    var body: some View {
        Button {
            action()
        } label: {
            HStack(alignment: .center, spacing: tileSpacing) {
                // Icon tile: outline symbol in full color on a tint of the same color
                Image(systemName: systemImage)
                    .font(.system(size: tileSize * 0.5, weight: .semibold))
                    .foregroundStyle(iconColor)
                    .frame(width: tileSize, height: tileSize)
                    .background(
                        iconColor.opacity(0.22),
                        in: RoundedRectangle(cornerRadius: tileSize * 0.28, style: .continuous)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 1) {
                    Text(text)
                        // Medium: a step lighter than the bold Mediation Fee card title
                        .font(.system(size: titleFontSize, weight: .medium))
                        .foregroundStyle(textColor)
                        .multilineTextAlignment(.leading)
                        .lineLimit(DisputeCategoryLayout.titleLineLimit)
                        .minimumScaleFactor(0.85) // Safety net: shrink slightly instead of truncating
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: subtitleFontSize))
                            .foregroundStyle(theme.textSecondary)
                            .multilineTextAlignment(.leading)
                            .lineLimit(2)
                            .minimumScaleFactor(0.85)
                    }
                }
            }
            // Fills the height the caller gives with .frame(height:) (see DisputeCategoryLayout);
            // tile and text sit side by side, vertically centered
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            // An overlay: the chevron takes no room from the title
            .overlay(alignment: .bottomTrailing) { chevron }
            .contentShape(Rectangle())
        }
        // Liquid Glass button style (clear when animated background is on)
        .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
        .buttonBorderShape(.roundedRectangle(radius: cornerRadius))
    }

    /// Small plain chevron at the bottom right: the button opens a screen.
    /// (Not in the middle: there it would cover the end of one-line titles like "Süre Hesaplama".)
    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: Self.chevronSize, weight: .semibold))
            .foregroundStyle(theme.textSecondary)
            .accessibilityHidden(true)
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    HStack(spacing: 8) {
        RectangleButton(
            systemImage: "house",
            iconColor: .blue,
            text: "Kira",
            subtitle: "Tahliye / Tespit",
            textColor: .primary,
            tileSize: 40,
            tileSpacing: 6,
            titleFontSize: 16,
            subtitleFontSize: 12,
            cornerRadius: 16,
            action: {}
        )
        RectangleButton(
            systemImage: "doc.text",
            iconColor: .green,
            text: "SMM Hesaplama",
            textColor: .primary,
            tileSize: 40,
            tileSpacing: 6,
            titleFontSize: 16,
            subtitleFontSize: 12,
            cornerRadius: 16,
            action: {}
        )
    }
    .frame(height: 106)
    .padding()
}
