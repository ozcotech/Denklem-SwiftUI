//
//  RectangleButton.swift
//  Denklem
//
//  Created by ozkan on 30.01.2026.
//

import SwiftUI

/// A reusable rectangle-shaped button with icon and text, designed for card layouts.
/// Similar to CapsuleButton but with rounded rectangle shape for better text fitting.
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
    let font: Font
    let cornerRadius: CGFloat
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(iconColor)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(text)
                        .font(font)
                        .fontWeight(.semibold)
                        .foregroundStyle(textColor)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85) // Allow text to shrink slightly to fit within the button without truncation
                    if let subtitle {
                        Text(subtitle)
                            .font(theme.caption2)
                            .foregroundStyle(theme.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                }
            }
            // Fills the height the caller gives with .frame(height:) (see DisputeCategoryLayout)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        // Liquid Glass button style (clear when animated background is on)
        .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
        .buttonBorderShape(.roundedRectangle(radius: cornerRadius))
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    VStack(spacing: 16) {
        RectangleButton(
            systemImage: "turkishlirasign.circle.fill",
            iconColor: .green,
            text: "Parasal Olan Uyuşmazlık",
            textColor: .primary,
            font: .footnote,
            cornerRadius: 12,
            action: {}
        )

        RectangleButton(
            systemImage: "doc.text.fill",
            iconColor: .blue,
            text: "Parasal Olmayan Uyuşmazlık",
            textColor: .primary,
            font: .footnote,
            cornerRadius: 12,
            action: {}
        )
    }
    .padding()
}
