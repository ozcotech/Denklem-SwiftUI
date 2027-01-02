//
//  OnboardingPhone.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Onboarding Phone
/// The phone of the introduction: a whole one with its real proportions. The app is drawn at real size
/// (390 x 844 points) and scaled down as a whole.
@available(iOS 26.0, *)
struct OnboardingPhone: View {
    @Environment(\.theme) private var theme

    let moment: OnboardingMoment

    static let screenSize = CGSize(width: 390, height: 844)
    private static let bezel: CGFloat = 11
    private static let cornerRadius: CGFloat = 54

    private var bodySize: CGSize {
        CGSize(width: Self.screenSize.width + 2 * Self.bezel, height: Self.screenSize.height + 2 * Self.bezel)
    }

    var body: some View {
        GeometryReader { space in
            let scale = min(space.size.height / bodySize.height, space.size.width * 0.84 / bodySize.width)
            let frame = space.frame(in: .named("onboarding"))
            phone
                .scaleEffect(scale)
                .frame(width: space.size.width, height: space.size.height)
                // From the phone to the screen of the introduction
                .transformPreference(OnboardingPlacesKey.self) { places in
                    places = places.mapValues {
                        CGRect(x: frame.midX + ($0.minX - Self.screenSize.width / 2) * scale,
                               y: frame.midY + ($0.minY - Self.screenSize.height / 2) * scale,
                               width: $0.width * scale, height: $0.height * scale)
                    }
                }
        }
        .allowsHitTesting(false)
    }

    // MARK: - Phone

    private var phone: some View {
        OnboardingScenes(moment: moment)
            .frame(width: Self.screenSize.width, height: Self.screenSize.height)
            .overlay(alignment: .top) { statusBar }
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous))
            .padding(Self.bezel)
            .background {
                let shape = RoundedRectangle(cornerRadius: Self.cornerRadius + Self.bezel, style: .continuous)
                shape.fill(.black)
                    .shadow(color: .black.opacity(0.28), radius: 26, y: 12)
                // Metal frame around the glass
                shape.strokeBorder(
                    LinearGradient(colors: [Color(white: 0.72), Color(white: 0.38), Color(white: 0.62)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 3
                )
            }
    }

    private var statusBar: some View {
        HStack {
            Text(verbatim: "9:41")
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 110)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "cellularbars")
                Image(systemName: "wifi")
                Image(systemName: "battery.100percent")
            }
            .font(.system(size: 15, weight: .medium))
            .frame(width: 110)
        }
        .foregroundStyle(theme.textPrimary)
        .overlay {
            Capsule()
                .fill(.black)
                .frame(width: 118, height: 34)
        }
        .frame(height: 34)
        .padding(.top, 12)
    }
}
