//
//  AnimatedSkyBackground.swift
//  Denklem
//
//  Created by ozkan on 27.02.2026.
//

import SwiftUI

// MARK: - Cloud Model

private struct Cloud {
    /// Upper edge as a share of the screen height
    let baseY: CGFloat
    /// Width in points; the height follows the image
    let width: CGFloat
    /// Points per second
    let speed: CGFloat
    let opacity: Double
    /// Start position as a share of the way
    let seed: CGFloat
    /// Index in `CloudShape.all`
    let shape: Int
}

// MARK: - Animated Sky Background

/// A reusable animated sky background with parallax cloud layers.
/// Uses `TimelineView` + `Canvas`; the clouds are calculated once (`CloudImages`), so a frame only moves them.
///
/// Usage:
/// ```swift
/// .background {
///     AnimatedSkyBackground()
/// }
/// ```
@available(iOS 26.0, *)
struct AnimatedSkyBackground: View {

    // MARK: - Properties

    @Environment(\.colorScheme) var colorScheme
    @ObservedObject private var cloudImages = CloudImages.shared

    // MARK: - Cloud Data

    /// Seconds
    private static let cloudFadeIn: TimeInterval = 0.8

    private static let clouds: [Cloud] = [
        // Distant clouds: small, very slow, faint
        Cloud(baseY: 0.15, width: 58, speed: 3, opacity: 0.50, seed: 0.0, shape: 0),
        Cloud(baseY: 0.25, width: 50, speed: 4, opacity: 0.45, seed: 0.35, shape: 1),
        // Mid clouds: medium, slow
        Cloud(baseY: 0.35, width: 96, speed: 6, opacity: 0.75, seed: 0.10, shape: 2),
        Cloud(baseY: 0.50, width: 88, speed: 7, opacity: 0.70, seed: 0.45, shape: 3),
        Cloud(baseY: 0.42, width: 108, speed: 5.5, opacity: 0.80, seed: 0.70, shape: 1),
        // Near clouds: large, moderate
        Cloud(baseY: 0.60, width: 150, speed: 10, opacity: 0.90, seed: 0.20, shape: 0),
        Cloud(baseY: 0.72, width: 165, speed: 12, opacity: 0.92, seed: 0.55, shape: 2),
        // Low clouds: pass behind the tab bar, so its Liquid Glass shows.
        // Light mode only: at night the lower edge stays free (see NightClouds)
        Cloud(baseY: 0.93, width: 100, speed: 8, opacity: 0.85, seed: 0.30, shape: 3),
        Cloud(baseY: 0.90, width: 150, speed: 11, opacity: 0.90, seed: 0.75, shape: 0),
        Cloud(baseY: 0.92, width: 130, speed: 9, opacity: 0.90, seed: 0.05, shape: 1),
    ]

    // MARK: - Body

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince1970

            Canvas { context, size in
                drawSkyGradient(in: &context, size: size)
                if colorScheme == .dark {
                    drawStars(in: context, size: size, elapsed: elapsed)
                    drawCrescentMoon(in: context, size: size)
                }

                // Empty for a moment after the first start; then the clouds fade in
                guard !cloudImages.images.isEmpty else { return }
                let images = cloudImages.images.map { context.resolve(Image(decorative: $0, scale: 1)) }
                var cloudContext = context
                cloudContext.opacity = min(max((elapsed - cloudImages.readyTime) / Self.cloudFadeIn, 0), 1)
                for cloud in Self.clouds {
                    drawCloud(in: cloudContext, size: size, cloud: cloud, image: images[cloud.shape], elapsed: elapsed)
                }
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
        .onAppear { cloudImages.load() }
    }

    // MARK: - Sky Gradient

    private func drawSkyGradient(in context: inout GraphicsContext, size: CGSize) {
        let colors: [Color]

        if colorScheme == .dark {
            // Near-black with subtle dark blue hint
            colors = [
                Color(red: 0.04, green: 0.04, blue: 0.08),
                Color(red: 0.06, green: 0.06, blue: 0.10),
                Color(red: 0.03, green: 0.03, blue: 0.06)
            ]
        } else {
            // Apple-style soft sky blue, slightly lighter
            colors = [
                Color(red: 0.75, green: 0.88, blue: 0.97),
                Color(red: 0.62, green: 0.82, blue: 0.96),
                Color(red: 0.52, green: 0.76, blue: 0.95)
            ]
        }

        let gradient = Gradient(colors: colors)
        let rect = CGRect(origin: .zero, size: size)

        context.fill(
            Path(rect),
            with: .linearGradient(
                gradient,
                startPoint: CGPoint(x: size.width / 2, y: 0),
                endPoint: CGPoint(x: size.width / 2, y: size.height)
            )
        )
    }

    // MARK: - Night Sky (Stars / Crescent Moon)

    /// Position as a share of the screen, brightness 0…1.
    /// None behind the navigation title or left of the form labels: next to letters a star looks like a stray dot
    private static let stars: [(x: CGFloat, y: CGFloat, brightness: Double)] = [
        (0.06, 0.035, 0.55), (0.36, 0.122, 0.90), (0.47, 0.030, 0.50), (0.62, 0.128, 0.70),
        (0.78, 0.060, 0.85), (0.94, 0.120, 0.55), (0.48, 0.168, 0.60), (0.86, 0.195, 0.75),
        (0.55, 0.235, 0.50), (0.21, 0.265, 0.70), (0.95, 0.310, 0.60),
    ]

    /// A few small stars in the upper third; their light changes very slowly
    private func drawStars(in context: GraphicsContext, size: CGSize, elapsed: TimeInterval) {
        let color = Color(red: 0.89, green: 0.92, blue: 1)
        for (index, star) in Self.stars.enumerated() {
            let center = CGPoint(x: star.x * size.width, y: star.y * size.height)
            let glimmer = 0.85 + 0.15 * sin(elapsed * 0.8 + Double(index) * 2.4)
            let brightness = star.brightness * glimmer
            drawGlow(in: context, center: center, radius: 4, color: color, opacity: brightness * 0.28, falloff: 2)
            context.fill(circle(center: center, radius: 0.8), with: .color(color.opacity(brightness)))
        }
    }

    /// Thin crescent in the gap between the back button and the navigation title
    private func drawCrescentMoon(in context: GraphicsContext, size: CGSize) {
        let center = CGPoint(x: size.width * 0.24, y: size.height * 0.09)
        let radius: CGFloat = 16
        let disc = circle(center: center, radius: radius)

        // Moonlight comes from the lit lower left edge; the dark part of the disc gets little of it
        context.drawLayer { layer in
            drawGlow(in: layer, center: CGPoint(x: center.x - 7, y: center.y + 4), radius: 84,
                     color: Color(red: 0.69, green: 0.77, blue: 0.92), opacity: 0.16, falloff: 2)
            drawGlow(in: layer, center: CGPoint(x: center.x - 11, y: center.y + 7), radius: 30,
                     color: Color(red: 0.86, green: 0.89, blue: 0.98), opacity: 0.28, falloff: 2)
            layer.blendMode = .destinationOut
            layer.addFilter(.blur(radius: 2))
            layer.fill(disc, with: .color(.white.opacity(0.55)))
        }

        // The full disc, then a larger circle cut out of it, shifted to the upper right:
        // only a thin crescent remains
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: 0.4))
            layer.fill(disc, with: .color(Color(red: 1, green: 0.98, blue: 0.92)))
            layer.blendMode = .destinationOut
            layer.fill(
                circle(center: CGPoint(x: center.x + radius * 0.40, y: center.y - radius * 0.22), radius: radius * 1.35),
                with: .color(.white)
            )
        }
    }

    /// Round glow that fades out as (1 − distance)^falloff
    private func drawGlow(in context: GraphicsContext, center: CGPoint, radius: CGFloat,
                          color: Color, opacity: Double, falloff: Double) {
        let steps = 8
        let stops = (0...steps).map { step in
            let distance = Double(step) / Double(steps)
            return Gradient.Stop(color: color.opacity(opacity * pow(1 - distance, falloff)), location: distance)
        }
        context.fill(
            circle(center: center, radius: radius),
            with: .radialGradient(Gradient(stops: stops), center: center, startRadius: 0, endRadius: radius)
        )
    }

    private func circle(center: CGPoint, radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }

    // MARK: - Cloud Drawing

    /// Dark mode: faint bluish clouds that fade out above the grass and the tab bar
    private enum NightClouds {
        static let color = Color(red: 138 / 255, green: 155 / 255, blue: 184 / 255)
        /// Share of the light mode opacity: the texts stay readable while a cloud passes behind them
        static let opacityFactor = 0.33
        /// No clouds in this strip at the lower edge
        static let clearHeight: CGFloat = 120
        /// Above the strip they fade in over this distance
        static let fadeHeight: CGFloat = 80
    }

    private func drawCloud(in context: GraphicsContext, size: CGSize, cloud: Cloud,
                           image: GraphicsContext.ResolvedImage, elapsed: TimeInterval) {
        let totalTravel = size.width + cloud.width * 2
        let distance = cloud.seed * totalTravel + CGFloat(elapsed) * cloud.speed
        let rect = CGRect(
            x: distance.truncatingRemainder(dividingBy: totalTravel) - cloud.width,
            y: cloud.baseY * size.height,
            width: cloud.width,
            height: cloud.width * image.size.height / image.size.width
        )

        var cloudContext = context
        cloudContext.opacity *= cloud.opacity

        if colorScheme == .dark {
            let fadeEnd = size.height - NightClouds.clearHeight
            let fadeStart = fadeEnd - NightClouds.fadeHeight
            // Completely inside the clear strip: nothing to draw
            guard rect.minY < fadeEnd else { return }

            cloudContext.opacity *= NightClouds.opacityFactor
            if rect.maxY > fadeStart {
                cloudContext.clipToLayer { mask in
                    mask.fill(Path(rect), with: .linearGradient(
                        Gradient(colors: [.black, .clear]),
                        startPoint: CGPoint(x: 0, y: fadeStart),
                        endPoint: CGPoint(x: 0, y: fadeEnd)
                    ))
                }
            }
            cloudContext.addFilter(.colorMultiply(NightClouds.color))
        }

        cloudContext.draw(image, in: rect)
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview("Light Mode") {
    AnimatedSkyBackground()
        .environment(\.colorScheme, .light)
}

@available(iOS 26.0, *)
#Preview("Dark Mode") {
    AnimatedSkyBackground()
        .environment(\.colorScheme, .dark)
}
