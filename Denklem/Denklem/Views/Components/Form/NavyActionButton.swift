//
//  NavyActionButton.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Navy Action Button
/// The main action of a screen: navy glass with the text on the left and a round arrow on the right, like the
/// Mediation Fee card of the Calculations screen, and the same interactive glass.
/// Used by the forms (`FormCalculateButton`) and by the introduction.
@available(iOS 26.0, *)
struct NavyActionButton: View {
    @Environment(\.theme) private var theme

    let title: String
    var isBusy = false
    /// Gray when false; it can still be tapped, see `onInactiveTap`
    var isEnabled = true
    let action: () -> Void
    /// Tap on the gray button
    var onInactiveTap: () -> Void = {}

    /// Larger than the fields above it (50): the main action of the screen
    private var height: CGFloat { theme.buttonHeightLarge }

    /// Navy glass: below about 0.9 the color turns gray on a white background and the button looks
    /// switched off (compared on 2026-12-25)
    private static let tintOpacity = 0.9

    /// Text and arrow of the gray button: clearly inactive, but still easy to read
    static let inactiveColor = Color(.secondaryLabel)

    /// Regular, also on the animated sky: clear glass draws a bright line along the edge that stands
    /// out on the dark color
    private var glass: Glass {
        isEnabled ? .regular.tint(theme.action.opacity(Self.tintOpacity)).interactive()
                  : .clear.tint(.gray.opacity(0.2))
    }

    var body: some View {
        Button(action: isEnabled ? action : onInactiveTap) {
            HStack {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))

                Spacer()

                if isBusy {
                    ProgressView()
                } else {
                    ActionArrow(isEnabled: isEnabled)
                }
            }
            .foregroundStyle(isEnabled ? .white : Self.inactiveColor)
            // In line with the questions above and the fee below
            .padding(.leading, theme.spacingM)
            // The same distance to the edge on three sides
            .padding(.trailing, (height - ActionArrow.size) / 2)
            .frame(height: height)
            .contentShape(Capsule())
        }
        // The glass gives the press response
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(glass, in: Capsule())
        .disabled(isBusy)
        .animation(.easeInOut(duration: 0.2), value: isEnabled)
        .accessibilityLabel(title)
    }
}

// MARK: - Action Arrow
/// The round arrow on the right end of a main button, also on the start screen
@available(iOS 26.0, *)
struct ActionArrow: View {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var isEnabled = true

    static let size: CGFloat = 40

    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 17, weight: .heavy))
            .foregroundStyle(arrowColor)
            // Centers the visible part of the chevron
            .offset(x: 1)
            .frame(width: Self.size, height: Self.size)
            .background(discStyle, in: Circle())
            .accessibilityHidden(true)
    }

    private var arrowColor: Color {
        guard isEnabled else { return NavyActionButton.inactiveColor }
        return colorScheme == .dark ? .white : theme.action
    }

    /// White in light mode. In dark mode a white disc is the brightest spot of the screen and draws
    /// the eye away from the text and the fee: only a light shade there.
    private var discStyle: AnyShapeStyle {
        guard isEnabled else { return AnyShapeStyle(.fill.quaternary) }
        return AnyShapeStyle(colorScheme == .dark ? Color.white.opacity(0.18) : .white)
    }
}
