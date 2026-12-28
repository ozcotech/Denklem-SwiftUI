//
//  OnboardingPhone.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Onboarding Phone
/// The phone of the introduction. The app is drawn at real size (390 points wide) and scaled down as a whole.
/// The phone is longer than a real one and runs on behind the glass panel: its lower end never shows. A camera goes close to what gets tapped and back again.
@available(iOS 26.0, *)
struct OnboardingPhone: View {
    @Environment(\.theme) private var theme

    let moment: OnboardingMoment
    /// False with Reduce Motion: always the whole phone
    let hasCamera: Bool

    static let screenSize = CGSize(width: 390, height: 1_300)
    /// From the top of the phone down to the end of the Mediation Fee button and of the fee card: this much is always visible
    private static let visibleHeight: CGFloat = 715
    private static let bezel: CGFloat = 11
    private static let cornerRadius: CGFloat = 54

    private var bodyWidth: CGFloat { Self.screenSize.width + 2 * Self.bezel }

    var body: some View {
        GeometryReader { space in
            let scale = min(space.size.height / Self.visibleHeight, space.size.width * 0.84 / bodyWidth)
            let zoom = zoom
            phone
                .scaleEffect(scale * zoom, anchor: .top)
                .offset(y: cameraOffset(scale: scale * zoom, height: space.size.height))
                .frame(width: space.size.width, height: space.size.height, alignment: .top)
        }
        // Close up, the phone is higher than its place. Cut off there (the fade of the introduction covers the
        // edge), or it would stick out above the introduction while that slides away.
        .clipShape(OpenBelow())
        .allowsHitTesting(false)
    }

    /// Everything from the upper edge down, also beside and below the view
    private struct OpenBelow: Shape {
        func path(in rect: CGRect) -> Path {
            Path(CGRect(x: rect.minX - 200, y: rect.minY, width: rect.width + 400, height: rect.height + 1_000))
        }
    }

    // MARK: - Camera

    /// Close enough for a button to fill the width of the screen
    private static let closeUp: CGFloat = 1.45

    private var zoom: CGFloat { hasCamera && moment.cameraY != nil ? Self.closeUp : 1 }

    /// Moves the element into the middle of the free space, but the phone never goes below the upper edge
    private func cameraOffset(scale: CGFloat, height: CGFloat) -> CGFloat {
        guard hasCamera, let y = moment.cameraY else { return 0 }
        return min(0, height / 2 - (y + Self.bezel) * scale)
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

// MARK: - Touch Mark

/// Something on the phone that gets tapped
enum OnboardingTouch: Hashable {
    case mediationFee, disputeType, amount, calculate, fee
}

/// Where the elements lie that get tapped
struct OnboardingTouchKey: PreferenceKey {
    struct Place {
        let bounds: Anchor<CGRect>
        /// Where on the element the finger lands
        let point: UnitPoint
    }

    static let defaultValue: [OnboardingTouch: Place] = [:]
    static func reduce(value: inout [OnboardingTouch: Place], nextValue: () -> [OnboardingTouch: Place]) {
        value.merge(nextValue()) { $1 }
    }
}

extension View {
    /// Marks an element that gets tapped: the finger lands at `point`, and the element gives way a little
    func onboardingTouch(_ touch: OnboardingTouch, at point: UnitPoint, during moment: OnboardingMoment) -> some View {
        scaleEffect(moment.touch == touch ? 0.97 : 1)
        .anchorPreference(key: OnboardingTouchKey.self, value: .bounds) {
            [touch: OnboardingTouchKey.Place(bounds: $0, point: point)]
        }
    }
}

extension OnboardingMoment {
    /// What is being tapped in this moment
    var touch: OnboardingTouch? {
        switch self {
        case .touchMediationFee: return .mediationFee
        case .touchDisputeType: return .disputeType
        case .touchAmount: return .amount
        case .touchCalculate: return .calculate
        case .touchFee: return .fee
        default: return nil
        }
    }

    /// Height on the phone screen, in points from its upper edge, that the camera goes close to, nil for the whole phone.
    /// Only the direction of view: it need not be exact, the finger finds its element by itself.
    @available(iOS 26.0, *)
    @MainActor var cameraY: CGFloat? {
        // The form is lower without the question about the dispute type
        let formShift: CGFloat = OnboardingViewModel.asksDisputeType ? 0 : -66
        switch self {
        case .focusMediationFee, .touchMediationFee: return 677
        case .focusDisputeType, .touchDisputeType, .disputeType: return 340
        case .touchAmount, .amountBegun, .amount: return 400 + formShift
        case .touchCalculate: return 480 + formShift
        case .fee, .touchFee: return 570 + formShift
        case .calculations, .form, .details, .detailRows: return nil
        }
    }
}

/// The finger: a soft round mark that comes down on the element and lifts off again
struct OnboardingTouchMark: View {
    var body: some View {
        Circle()
            .fill(Color.gray.opacity(0.45))
            .overlay { Circle().strokeBorder(.white.opacity(0.9), lineWidth: 3) }
            .shadow(color: .black.opacity(0.3), radius: 6, y: 2)
            .frame(width: 58, height: 58)
            .transition(.asymmetric(insertion: .scale(scale: 1.7).combined(with: .opacity),
                                    removal: .scale(scale: 0.8).combined(with: .opacity)))
    }
}
