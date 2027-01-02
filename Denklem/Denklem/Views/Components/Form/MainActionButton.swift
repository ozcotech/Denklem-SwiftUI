//
//  MainActionButton.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Main Action Button
/// The main action of a screen: blue glass with the text on the left and a round arrow on the right, in the same
/// color as the Mediation Fee button of the home screen.
/// Used by the forms (`FormCalculateButton`); the introduction and the Mediation Fee card take its color.
@available(iOS 26.0, *)
struct MainActionButton: View {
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

    /// Colored, but see-through (user's wish), also for the Mediation Fee button. White text needs at least 0.7
    /// on a white background (compared on 2026-12-27).
    static let tintOpacity = 0.75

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
/// The round arrow on the right end of a main button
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
        guard isEnabled else { return MainActionButton.inactiveColor }
        return colorScheme == .dark ? .white : theme.action
    }

    /// White in light mode. In dark mode a white disc is the brightest spot of the screen and draws
    /// the eye away from the text and the fee: only a light shade there.
    private var discStyle: AnyShapeStyle {
        guard isEnabled else { return AnyShapeStyle(.fill.quaternary) }
        return AnyShapeStyle(colorScheme == .dark ? Color.white.opacity(0.18) : .white)
    }
}
