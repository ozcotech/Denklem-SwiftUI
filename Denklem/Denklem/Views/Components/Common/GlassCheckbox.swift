//
//  GlassCheckbox.swift
//  Denklem
//
//  Created by ozkan on 16.12.2026.
//

import SwiftUI

// MARK: - Glass Checkbox
/// A checkbox under a cap of clear Liquid Glass: the box and its mark are always seen through the glass.
/// - Off: an outlined box. On: the box filled with `color` and a white check that draws itself in
///   (SF Symbol draw animation; a plain fade with Reduce Motion).
/// - The cap swells while the button around it is pressed: give that button `GlassCheckboxButtonStyle`.
/// - Decorative for VoiceOver: the button around it carries the label, value and hint.
@available(iOS 26.0, *)
struct GlassCheckbox: View {

    enum BoxShape {
        case rounded
        case circle
    }

    enum Size {
        case small
        case medium
        case large

        /// Edge of the box in points
        var edge: CGFloat {
            switch self {
            case .small: 18
            case .medium: 22
            case .large: 28
            }
        }
    }

    let isChecked: Bool
    var shape: BoxShape = .rounded
    var size: Size = .medium
    /// Fill of the box while checked (default: theme.primary)
    var color: Color? = nil

    /// How much the cap grows while pressed
    static let swell: CGFloat = 1.18

    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.glassCheckboxPressed) private var isPressed

    var body: some View {
        let edge = size.edge
        let fill = color ?? theme.primary

        ZStack {
            boxShape
                .fill(isChecked ? fill : .clear)
            boxShape
                .strokeBorder(isChecked ? fill : theme.textSecondary, lineWidth: max(1.5, edge * 0.08))
            mark(edge: edge)
        }
        .frame(width: edge, height: edge)
        .glassEffect(.clear, in: boxShape)
        .scaleEffect(isPressed ? Self.swell : 1)
        .opacity(isEnabled ? 1 : 0.5)
        .animation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .animation(reduceMotion ? .easeInOut(duration: 0.15) : .snappy(duration: 0.25), value: isChecked)
        .accessibilityHidden(true)
    }

    /// Rounded square or circle; a RoundedRectangle either way, so the border can be drawn inside it
    private var boxShape: RoundedRectangle {
        switch shape {
        case .rounded:
            RoundedRectangle(cornerRadius: size.edge * 0.28, style: .continuous)
        case .circle:
            RoundedRectangle(cornerRadius: size.edge / 2, style: .circular)
        }
    }

    /// White check: drawn off while unchecked, draws itself in when checked
    @ViewBuilder
    private func mark(edge: CGFloat) -> some View {
        let check = Image(systemName: "checkmark")
            .font(.system(size: edge * 0.5, weight: .bold))
            .foregroundStyle(.white)

        if reduceMotion {
            check.opacity(isChecked ? 1 : 0)
        } else {
            check.symbolEffect(.drawOff, isActive: !isChecked)
        }
    }
}

// MARK: - Press State

extension EnvironmentValues {
    /// True while the button around a GlassCheckbox is pressed (set by GlassCheckboxButtonStyle)
    @Entry var glassCheckboxPressed: Bool = false
}

/// Button style for a row that holds a GlassCheckbox: no look of its own; it tells the checkbox
/// when the row is pressed, so the glass cap swells
@available(iOS 26.0, *)
struct GlassCheckboxButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .environment(\.glassCheckboxPressed, configuration.isPressed)
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    VStack(spacing: 16) {
        HStack(spacing: 16) {
            GlassCheckbox(isChecked: true, shape: .circle)
            GlassCheckbox(isChecked: false, shape: .circle)
            GlassCheckbox(isChecked: true, shape: .rounded, size: .large, color: .green)
            GlassCheckbox(isChecked: false, shape: .rounded, size: .small)
        }
    }
    .padding()
}
