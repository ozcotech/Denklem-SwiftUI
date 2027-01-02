//
//  OnboardingRoute.swift
//  Denklem
//
//  Created by ozkan on 02.01.2027.
//

import SwiftUI

// MARK: - Onboarding Place
/// What the paper plane of the introduction flies over
enum OnboardingPlace: Hashable {
    case mediationFee, amount, calculate, fee, detailFee
}

/// Where these elements lie: measured by each screen of the phone for itself, wherever it is moving at the moment,
/// and turned into places on the screen of the introduction by `OnboardingPhone`
struct OnboardingPlacesKey: PreferenceKey {
    static let defaultValue: [OnboardingPlace: CGRect] = [:]
    static func reduce(value: inout [OnboardingPlace: CGRect], nextValue: () -> [OnboardingPlace: CGRect]) {
        value.merge(nextValue()) { $1 }
    }
}

extension View {
    /// Marks an element the plane flies over: it lights up below it
    func onboardingPlace(_ place: OnboardingPlace, during moment: OnboardingMoment) -> some View {
        scaleEffect(moment.passed == place ? 1.03 : 1)
            .brightness(moment.passed == place ? 0.05 : 0)
            .background {
                GeometryReader { space in
                    Color.clear.preference(key: OnboardingPlacesKey.self,
                                           value: [place: space.frame(in: .named("onboardingScreen"))])
                }
            }
    }
}

// MARK: - Onboarding Route
/// The way of the plane in three flights. It never stops and touches nothing: it leaves on one side and comes back from there.
/// Within a flight its speed stays even. It is over each element when that element lights up, see `OnboardingMoment.start`.
struct OnboardingRoute {
    let flights: [Flight]

    init(size: CGSize, places: [OnboardingPlace: CGRect]) {
        func at(_ place: OnboardingPlace, _ x: CGFloat, _ y: CGFloat = 0.5) -> CGPoint? {
            places[place].map { CGPoint(x: $0.minX + $0.width * x, y: $0.minY + $0.height * y) }
        }
        let width = size.width, height = size.height
        var flights: [Flight] = []
        // From the upper left down over the Mediation Fee button, and up again on the right
        if let button = at(.mediationFee, 0.55) {
            let top = height * 0.13
            flights.append(Flight(from: 0.1, to: 1.75, through: [
                CGPoint(x: -70, y: top),
                CGPoint(x: width * 0.2, y: top + (button.y - top) * 0.58),
                button,
                CGPoint(x: width + 80, y: button.y - height * 0.16)
            ]))
        }
        // From the upper right over the amount, Calculate and the fee, down to the left
        if let amount = at(.amount, 0.82), let calculate = at(.calculate, 0.58), let amountFrame = places[.amount] {
            // The fee card appears only while the plane is on its way: as far below Calculate as Calculate is below the amount
            let fee = CGPoint(x: amountFrame.minX + amountFrame.width * 0.16, y: calculate.y + (calculate.y - amount.y) * 1.25)
            flights.append(Flight(from: 1.85, to: 3.85, through: [
                CGPoint(x: width + 70, y: height * 0.08),
                amount,
                calculate,
                fee,
                CGPoint(x: -80, y: fee.y + height * 0.14)
            ]))
        }
        // From the lower left up over the fee in the details, away at the upper right
        if let fee = at(.detailFee, 0.5, 0.62) {
            flights.append(Flight(from: 4.1, to: 5.3, through: [
                CGPoint(x: -80, y: height * 0.74),
                fee,
                CGPoint(x: width + 80, y: -20)
            ]))
        }
        self.flights = flights
    }

    /// Place and direction of the plane (0 = right, clockwise), nil before, between and after the flights
    func plane(at time: Double) -> (point: CGPoint, radians: Double)? {
        flights.first { $0.start <= time && time <= $0.end }?.state(at: time)
    }
}

// MARK: - Flight
extension OnboardingRoute {
    /// One flight through some points, on a curve that is smooth in place and speed (cubic Hermite spline)
    struct Flight: Equatable {
        let start: Double, end: Double
        private let points: [CGPoint]
        /// When the plane is at each point. The time goes by the distance: times set by hand made the plane slow down where two
        /// points lie close together, and it looked stuck there.
        private let times: [Double]

        init(from start: Double, to end: Double, through points: [CGPoint]) {
            var distances = [0.0]
            for (point, next) in zip(points, points.dropFirst()) {
                distances.append(distances.last! + hypot(next.x - point.x, next.y - point.y))
            }
            self.start = start
            self.end = end
            self.points = points
            times = distances.map { start + (end - start) * $0 / distances.last! }
        }

        /// The whole flight in even steps of about 1/120 second
        var states: [(point: CGPoint, radians: Double)] {
            let count = Int(((end - start) * 120).rounded())
            return (0...count).map { state(at: start + (end - start) * Double($0) / Double(count)) }
        }

        /// Place and direction at a second of the film
        func state(at time: Double) -> (point: CGPoint, radians: Double) {
            let index = max(0, (times.firstIndex { $0 >= time } ?? times.count - 1) - 1)
            let from = points[index], to = points[index + 1]
            func tangent(_ i: Int) -> CGPoint {
                let before = max(i - 1, 0), after = min(i + 1, points.count - 1)
                let span = times[after] - times[before]
                return CGPoint(x: (points[after].x - points[before].x) / span, y: (points[after].y - points[before].y) / span)
            }
            let span = times[index + 1] - times[index], t = (time - times[index]) / span
            let m0 = tangent(index), m1 = tangent(index + 1)
            let a = 2 * t * t * t - 3 * t * t + 1, b = (t * t * t - 2 * t * t + t) * span
            let c = -2 * t * t * t + 3 * t * t, d = (t * t * t - t * t) * span
            let da = (6 * t * t - 6 * t) / span, db = 3 * t * t - 4 * t + 1, dc = -da, dd = 3 * t * t - 2 * t
            return (CGPoint(x: a * from.x + b * m0.x + c * to.x + d * m1.x,
                            y: a * from.y + b * m0.y + c * to.y + d * m1.y),
                    atan2(da * from.y + db * m0.y + dc * to.y + dd * m1.y,
                          da * from.x + db * m0.x + dc * to.x + dd * m1.x))
        }
    }
}
