//
//  OnboardingPlane.swift
//  Denklem
//
//  Created by ozkan on 02.01.2027.
//

import SwiftUI

// MARK: - Onboarding Plane
/// The paper plane of denklem.org above the phone. Core Animation moves it, not SwiftUI: it flies on evenly also while
/// the app is busy with the next screen of the phone. Redrawn by SwiftUI for every frame, it got stuck there.
@available(iOS 26.0, *)
struct OnboardingPlane: UIViewRepresentable {
    let route: OnboardingRoute
    /// When the film began (`CACurrentMediaTime`); nil before it, and when there is no film
    let filmStart: CFTimeInterval?

    func makeUIView(context: Context) -> OnboardingPlaneView {
        OnboardingPlaneView()
    }

    func updateUIView(_ view: OnboardingPlaneView, context: Context) {
        if let filmStart {
            view.fly(route, filmStart: filmStart)
        }
    }
}

// MARK: - Plane View
final class OnboardingPlaneView: UIView {
    /// Carries the shadow and is never turned itself, so the shadow always falls the same way
    private let plane = CALayer()
    /// Turned into the direction of the flight
    private let paper = CALayer()
    /// The flights already handed over, by their start
    private var flights: [Double: OnboardingRoute.Flight] = [:]

    private static let size = CGSize(width: 66, height: 50)

    init() {
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        for part in [plane, paper] { part.bounds.size = Self.size }
        // Visible only during a flight
        plane.opacity = 0
        // Far below it: the plane flies, it does not touch the phone
        plane.shadowOpacity = 0.25
        plane.shadowRadius = 6
        plane.shadowOffset = CGSize(width: 5, height: 20)
        paper.position = CGPoint(x: Self.size.width / 2, y: Self.size.height / 2)
        paper.contents = Self.picture.cgImage
        paper.allowsEdgeAntialiasing = true
        plane.addSublayer(paper)
        layer.addSublayer(plane)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    /// Hands over each flight once, and again only if its way changes
    func fly(_ route: OnboardingRoute, filmStart: CFTimeInterval) {
        for flight in route.flights where flights[flight.start] != flight {
            flights[flight.start] = flight

            let states = flight.states
            let way = CAKeyframeAnimation(keyPath: "position")
            way.values = states.map { NSValue(cgPoint: $0.point) }
            let turn = CAKeyframeAnimation(keyPath: "transform")
            turn.values = states.map { state in
                // Never upside down
                NSValue(caTransform3D: CATransform3DScale(CATransform3DMakeRotation(state.radians, 0, 0, 1),
                                                          1, cos(state.radians) < 0 ? -1 : 1, 1))
            }
            let visible = CABasicAnimation(keyPath: "opacity")
            visible.fromValue = 1
            visible.toValue = 1

            for animation in [way, turn, visible] {
                animation.beginTime = layer.convertTime(filmStart + flight.start, from: nil)
                animation.duration = flight.end - flight.start
            }
            plane.add(way, forKey: "way \(flight.start)")
            plane.add(visible, forKey: "visible \(flight.start)")
            paper.add(turn, forKey: "turn \(flight.start)")
        }
    }

    /// The paper plane, its nose to the right
    private static let picture = UIGraphicsImageRenderer(size: size).image { context in
        context.cgContext.scaleBy(x: size.width / 58, y: size.height / 44)
        func fold(_ points: [(CGFloat, CGFloat)], _ color: UIColor) {
            let path = UIBezierPath()
            path.move(to: CGPoint(x: points[0].0, y: points[0].1))
            for point in points.dropFirst() { path.addLine(to: CGPoint(x: point.0, y: point.1)) }
            path.close()
            color.setFill()
            path.fill()
        }
        fold([(56, 21), (2, 3), (15, 20)], UIColor(red: 0.80, green: 0.87, blue: 0.94, alpha: 1))
        fold([(56, 21), (15, 20), (20, 39), (28.5, 27)], UIColor(red: 0.50, green: 0.63, blue: 0.77, alpha: 1))
        fold([(56, 21), (15, 20), (5, 34)], .white)
        fold([(56, 21), (20, 39), (24.5, 27.2)], UIColor(red: 0.69, green: 0.79, blue: 0.88, alpha: 1))
    }
}
