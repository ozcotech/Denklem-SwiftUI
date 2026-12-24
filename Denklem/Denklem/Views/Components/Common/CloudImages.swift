//
//  CloudImages.swift
//  Denklem
//
//  Created by ozkan on 24.12.2026.
//

import CoreGraphics
import Foundation

// MARK: - Cloud Images

/// The clouds of the animated sky, drawn by code: calculated once per app start in the background
/// (only when the animated background is on) and then only moved, so a frame costs almost nothing.
@MainActor
final class CloudImages: ObservableObject {
    static let shared = CloudImages()

    /// One image per shape in `CloudShape.all`; empty until they are calculated
    @Published private(set) var images: [CGImage] = []

    /// When the images were ready: the clouds fade in from then on
    private(set) var readyTime: TimeInterval = 0

    private var isLoading = false

    private init() {}

    func load() {
        guard images.isEmpty, !isLoading else { return }
        isLoading = true
        Task {
            let shapes = CloudShape.all
            let drawings = shapes.map { shape in
                Task.detached(priority: .userInitiated) { shape.makeImage() }
            }
            var result: [CGImage] = []
            for drawing in drawings {
                if let image = await drawing.value { result.append(image) }
            }
            readyTime = Date().timeIntervalSince1970
            // All or nothing: the sky addresses the images by index
            images = result.count == shapes.count ? result : []
            isLoading = false
        }
    }
}

// MARK: - Cloud Shape

/// A cumulus cloud: a few round puffs melted together, frayed by fractal noise and thinned out at the
/// flat base. White where the light from the upper right reaches it, bluish gray in the shade.
/// Coordinates: x 0…2, y 0…1 (downwards) on an image twice as wide as high.
nonisolated struct CloudShape: Sendable {
    struct Puff: Sendable {
        let x: Float
        let y: Float
        let radius: Float

        init(_ x: Float, _ y: Float, _ radius: Float) {
            self.x = x
            self.y = y
            self.radius = radius
        }
    }

    /// Changes the noise and with it the outline
    let seed: UInt32
    let puffs: [Puff]

    static let all: [CloudShape] = [
        CloudShape(seed: 133, puffs: high),
        CloudShape(seed: 12, puffs: low),
        CloudShape(seed: 118, puffs: high),
        CloudShape(seed: 64, puffs: low),
    ]

    private static let low = [
        Puff(0.44, 0.62, 0.22), Puff(0.74, 0.56, 0.30), Puff(1.04, 0.50, 0.34),
        Puff(1.32, 0.55, 0.29), Puff(1.56, 0.62, 0.21),
    ]

    private static let high = [
        Puff(0.48, 0.60, 0.24), Puff(0.78, 0.48, 0.33), Puff(1.10, 0.44, 0.35),
        Puff(1.38, 0.56, 0.28), Puff(1.00, 0.62, 0.34), Puff(1.58, 0.63, 0.18),
    ]

    // MARK: - Drawing

    private static let height = 220
    private static let shadeColor = (red: Float(178), green: Float(205), blue: Float(230))

    /// Draws the cloud, cropped to its visible part
    func makeImage() -> CGImage? {
        let height = Self.height
        let width = height * 2
        let scale = 1 / Float(height)
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        var (minX, maxX, minY, maxY) = (width, -1, height, -1)

        for row in 0..<height {
            let y = (Float(row) + 0.5) * scale
            for column in 0..<width {
                let x = (Float(column) + 0.5) * scale
                guard isNearPuff(x, y) else { continue }

                // Shifting the point by noise frays the round outlines
                let shiftX = Self.fractalNoise(x * 3, y * 3, seed: seed + 50, octaves: 3) - 0.5
                let shiftY = Self.fractalNoise(x * 3 + 5, y * 3 + 8, seed: seed + 60, octaves: 3) - 0.5
                let density = density(x, y, shiftX, shiftY)
                guard density > 0.02 else { continue }

                let edge = Self.smoothStep(0, 0.06, y) * Self.smoothStep(0, 0.06, 1 - y)
                let alpha = Self.smoothStep(0.02, 0.44, density) * edge
                guard alpha > 0.004 else { continue }

                // Thinner towards the light = lit; the upper part is brighter as well
                let towardsLight = self.density(x + 0.05, y - 0.07, shiftX, shiftY)
                let lit = min(max(0.5 + (density - towardsLight) * 1.5, 0), 1)
                let light = 0.55 * lit + 0.45 * (1 - Self.smoothStep(0.35, 0.85, y))

                // Premultiplied RGBA
                let index = (row * width + column) * 4
                pixels[index] = UInt8((Self.shadeColor.red + (255 - Self.shadeColor.red) * light) * alpha)
                pixels[index + 1] = UInt8((Self.shadeColor.green + (255 - Self.shadeColor.green) * light) * alpha)
                pixels[index + 2] = UInt8((Self.shadeColor.blue + (255 - Self.shadeColor.blue) * light) * alpha)
                pixels[index + 3] = UInt8(255 * alpha)

                minX = min(minX, column)
                maxX = max(maxX, column)
                minY = min(minY, row)
                maxY = max(maxY, row)
            }
        }

        guard maxX >= minX,
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
              let provider = CGDataProvider(data: Data(pixels) as CFData),
              let image = CGImage(
                width: width, height: height,
                bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
                space: colorSpace,
                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
              )
        else { return nil }

        return image.cropping(to: CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1))
    }

    /// Far from every puff there is only sky: skips the expensive noise
    private func isNearPuff(_ x: Float, _ y: Float) -> Bool {
        puffs.contains { puff in
            let (dx, dy, reach) = (x - puff.x, y - puff.y, puff.radius * 1.4 + 0.18)
            return dx * dx + dy * dy < reach * reach
        }
    }

    /// Above 0 inside the cloud
    private func density(_ x: Float, _ y: Float, _ shiftX: Float, _ shiftY: Float) -> Float {
        let (px, py) = (x + shiftX * 0.26, y + shiftY * 0.22)

        // Smooth union of the puffs
        var density: Float = -1
        let blend: Float = 0.18
        for puff in puffs {
            let (dx, dy) = (px - puff.x, (py - puff.y) * 1.12)
            let value = 1 - (dx * dx + dy * dy).squareRoot() / puff.radius
            let share = min(max(0.5 + 0.5 * (value - density) / blend, 0), 1)
            density = density * (1 - share) + value * share + blend * share * (1 - share)
        }

        density += (Self.fractalNoise(x * 4.2, y * 4.2, seed: seed, octaves: 6) - 0.5) * 0.85
        // Flat, thin base
        return density - Self.smoothStep(0.60, 0.86, y + shiftY * 0.10)
    }

    // MARK: - Noise

    private static func smoothStep(_ from: Float, _ to: Float, _ value: Float) -> Float {
        let t = min(max((value - from) / (to - from), 0), 1)
        return t * t * (3 - 2 * t)
    }

    /// Fixed pseudo-random value 0…1 of a grid point
    private static func gridValue(_ x: Int32, _ y: Int32, _ seed: UInt32) -> Float {
        var n = UInt32(bitPattern: x) &* 374_761_393
        n = n &+ UInt32(bitPattern: y) &* 668_265_263 &+ seed &* 144_269_504
        n = (n ^ (n >> 13)) &* 1_274_126_177
        return Float((n ^ (n >> 16)) & 0xFF_FFFF) / Float(0xFF_FFFF)
    }

    private static func noise(_ x: Float, _ y: Float, seed: UInt32) -> Float {
        let (floorX, floorY) = (x.rounded(.down), y.rounded(.down))
        let (fx, fy) = (x - floorX, y - floorY)
        let (ix, iy) = (Int32(floorX), Int32(floorY))
        let (u, v) = (fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy))
        let (a, b) = (gridValue(ix, iy, seed), gridValue(ix + 1, iy, seed))
        let (c, d) = (gridValue(ix, iy + 1, seed), gridValue(ix + 1, iy + 1, seed))
        return (a + (b - a) * u) * (1 - v) + (c + (d - c) * u) * v
    }

    /// Several layers of noise, each finer and weaker (0…1)
    private static func fractalNoise(_ x: Float, _ y: Float, seed: UInt32, octaves: UInt32) -> Float {
        var (x, y) = (x, y)
        var (sum, total, strength): (Float, Float, Float) = (0, 0, 0.5)
        for octave in 0..<octaves {
            sum += strength * noise(x, y, seed: seed + octave)
            total += strength
            strength *= 0.5
            x = x * 2.03 + 17.1
            y = y * 2.03 + 9.2
        }
        return sum / total
    }
}
