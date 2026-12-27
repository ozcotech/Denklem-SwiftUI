//
//  RectangleButton.swift
//  Denklem
//
//  Created by ozkan on 30.01.2026.
//

import SwiftUI

/// A Liquid Glass button for the home screen: the category's clay icon
/// on the left, the title (and an optional small subtitle) on its right. No chevron: only the
/// Mediation Fee button has one.
/// Sizes come from the caller (see DisputeCategoryLayout), so the content grows with the button.
@available(iOS 26.0, *)
struct RectangleButton: View {
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let category: DisputeCategoryType
    let text: String
    /// Optional small second line under the text (e.g. "Tahliye / Tespit" under "Kira")
    var subtitle: String? = nil
    let textColor: Color
    let iconSize: CGFloat
    let iconSpacing: CGFloat
    let titleFontSize: CGFloat
    let subtitleFontSize: CGFloat
    let cornerRadius: CGFloat
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(alignment: .center, spacing: iconSpacing) {
                CardIcon(category: category, size: iconSize)

                VStack(alignment: .leading, spacing: 1) {
                    Text(text)
                        // Medium: a step lighter than the bold Mediation Fee title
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
                // Room for the longest words
                .padding(.trailing, -DisputeCategoryLayout.titleOverhang)
            }
            // Fills the height the caller gives with .frame(height:) (see DisputeCategoryLayout);
            // icon and text sit side by side, vertically centered
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        // Liquid Glass button style (clear when animated background is on)
        .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
        .buttonBorderShape(.roundedRectangle(radius: cornerRadius))
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    HStack(spacing: 8) {
        RectangleButton(
            category: .rentSpecial,
            text: "Kira",
            subtitle: "Tahliye / Tespit",
            textColor: .primary,
            iconSize: 52,
            iconSpacing: 8,
            titleFontSize: 16,
            subtitleFontSize: 12,
            cornerRadius: 16,
            action: {}
        )
        RectangleButton(
            category: .smmCalculation,
            text: "SMM Hesaplama",
            textColor: .primary,
            iconSize: 52,
            iconSpacing: 8,
            titleFontSize: 16,
            subtitleFontSize: 12,
            cornerRadius: 16,
            action: {}
        )
    }
    .frame(height: 106)
    .padding()
}
