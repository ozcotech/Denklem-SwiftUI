//
//  OnboardingWords.swift
//  Denklem
//
//  Created by ozkan on 02.01.2027.
//

import SwiftUI

// MARK: - Onboarding Words
/// Short words about the app that fall from above when the plane leaves, and stay below the phone
@available(iOS 26.0, *)
struct OnboardingWords: View {
    /// Second of the film
    let time: Double

    /// Two rows of two; the year is the one of the tariff in force
    static var rows: [[String]] {
        typealias Keys = LocalizationKeys.Onboarding
        return [[Keys.free.localized, Keys.noAds.localized],
                [OnboardingViewModel.exampleResult.input.tariffYear.displayName, Keys.openSource.localized]]
    }

    /// Second of the film in which the last word lies still
    static let end = OnboardingMoment.words.start + Double(order.count - 1) * pause + WordFall.duration

    var body: some View {
        let rows = Self.rows

        VStack(spacing: 4) {
            ForEach(rows.indices, id: \.self) { row in
                HStack(spacing: 18) {
                    ForEach(rows[row].indices, id: \.self) { column in
                        let index = row * rows[0].count + column
                        Text(rows[row][column])
                            .font(.system(size: 24, weight: .heavy, design: .rounded))
                            .foregroundStyle(Self.color(index))
                            .lineLimit(1)
                            .fixedSize()
                            .modifier(WordFall(time: time, start: OnboardingMoment.words.start + Double(Self.order[index]) * Self.pause,
                                               tilt: Self.tilts[index]))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rows.joined().joined(separator: ", "))
    }

    /// Seconds from one word to the next
    private static let pause = 0.23
    /// The lower row first: nothing falls through a word that already lies there
    private static let order = [2, 3, 0, 1]
    private static let tilts: [Double] = [-4, 3, 4, -3]

    /// Red, blue, green and orange of the clay icons: calmer than the pure colors, and readable on the light blue
    private static func color(_ index: Int) -> Color {
        let (light, dark): (UInt32, UInt32) = [(0xC23B2A, 0xFF8A78), (0x1F5FAE, 0x8CC2FF), (0x3B7A2E, 0x93D67F), (0xB85A00, 0xFFB35C)][index]
        return Color(UIColor {
            let hex = $0.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: 1)
        })
    }
}

// MARK: - Word Fall
/// Falls from above the screen, a little faster and faster, lands with a small bounce and stays a little tilted
private struct WordFall: ViewModifier, Animatable {
    var time: Double
    let start: Double
    let tilt: Double

    var animatableData: Double {
        get { time }
        set { time = newValue }
    }

    private static let fall = 1.1, bounce = 0.24, height: CGFloat = 860
    static let duration = fall + bounce

    func body(content: Content) -> some View {
        let t = time - start
        let way = min(max(t / Self.fall, 0), 1)
        content
            .rotationEffect(.degrees(tilt * (1 + 4 * (1 - way))))
            .offset(y: offset(t, way))
            .opacity(t < 0 ? 0 : 1)
    }

    private func offset(_ t: Double, _ way: Double) -> CGFloat {
        if way < 1 { return -Self.height * (1 - pow(way, 1.6)) }
        let after = t - Self.fall
        guard after < Self.bounce else { return 0 }
        let half = after / Self.bounce * 2 - 1
        return -11 * (1 - half * half)
    }
}
