//
//  OnboardingTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// The film of the introduction, the way of its plane, its words and its example
@available(iOS 26.0, *)
@MainActor
final class OnboardingTests: XCTestCase {

    /// Everything happens one after the other, and Start comes when the last word has landed
    func testMomentsFollowEachOther() {
        let starts = OnboardingMoment.allCases.map(\.start)
        XCTAssertEqual(starts.first, 0)
        for (start, next) in zip(starts, starts.dropFirst()) {
            XCTAssertGreaterThan(next, start)
        }
        XCTAssertLessThan(OnboardingMoment.end.start, OnboardingWords.end)
        XCTAssertEqual(OnboardingMoment.end.start, OnboardingWords.end, accuracy: 0.3)
        XCTAssertLessThan(OnboardingWords.end, 7.5, "nobody waits longer for an introduction")
    }

    /// The plane is over each element when it lights up, on small and on large screens
    func testPlanePassesOverEachElement() throws {
        for size in [CGSize(width: 375, height: 647), CGSize(width: 402, height: 778), CGSize(width: 700, height: 640)] {
            let (route, places) = try makeRoute(size: size)
            for moment in OnboardingMoment.allCases {
                guard let place = moment.passed else { continue }
                let plane = try XCTUnwrap(route.plane(at: moment.start + 0.05), "\(moment)")
                let frame = try XCTUnwrap(places[place])
                XCTAssertTrue(frame.insetBy(dx: -35, dy: -35).contains(plane.point), "\(moment) at \(size): \(plane.point), \(frame)")
            }
        }
    }

    /// It keeps its speed: nowhere does it slow down as if it were stuck, and it makes no jump.
    /// It comes and goes beside the screen.
    func testPlaneKeepsItsSpeed() throws {
        for size in [CGSize(width: 375, height: 647), CGSize(width: 402, height: 778), CGSize(width: 700, height: 640)] {
            let (route, _) = try makeRoute(size: size)
            let frame = 1.0 / 60
            var flights: [[CGPoint]] = [[]]
            for time in stride(from: 0, through: OnboardingWords.end, by: frame) {
                if let point = route.plane(at: time)?.point {
                    flights[flights.count - 1].append(point)
                } else if flights.last?.isEmpty == false {
                    flights.append([])
                }
            }
            flights.removeAll(where: \.isEmpty)
            XCTAssertEqual(flights.count, 3)

            for flight in flights {
                let speeds = zip(flight, flight.dropFirst()).map { hypot($1.x - $0.x, $1.y - $0.y) / frame }
                let slowest = try XCTUnwrap(speeds.min()), fastest = try XCTUnwrap(speeds.max())
                XCTAssertGreaterThan(slowest, 280, "\(size)")
                XCTAssertLessThan(fastest, 950, "\(size)")
                XCTAssertLessThan(fastest / slowest, 1.6, "\(size)")
                for (speed, next) in zip(speeds, speeds.dropFirst()) {
                    XCTAssertEqual(next / speed, 1, accuracy: 0.08, "sudden change at \(size)")
                }
                for end in [flight.first, flight.last] {
                    let point = try XCTUnwrap(end)
                    XCTAssertFalse(CGRect(origin: .zero, size: size).insetBy(dx: -20, dy: -20).contains(point), "appears or vanishes on the screen")
                }
            }
        }
    }

    /// Without the places of the elements there is no flight, and no crash
    func testRouteWithoutPlaces() {
        XCTAssertNil(OnboardingRoute(size: CGSize(width: 402, height: 778), places: [:]).plane(at: 1))
    }

    /// The film plays once and stops at its last moment
    func testFilmPlaysOnce() async {
        let film = OnboardingViewModel()
        XCTAssertFalse(film.isOver)
        await film.play(reduceMotion: false)
        XCTAssertTrue(film.isOver)
        XCTAssertEqual(film.time, OnboardingWords.end)
    }

    /// Closed during the film: nothing goes on behind it
    func testFilmStopsWhenClosed() async {
        let film = OnboardingViewModel()
        let task = Task { await film.play(reduceMotion: false) }
        try? await Task.sleep(for: .seconds(0.6))
        task.cancel()
        await task.value
        XCTAssertLessThan(film.moment, .form)
    }

    /// Reduce Motion: the last picture at once, with the words and without the plane
    func testReduceMotion() async {
        let film = OnboardingViewModel()
        await film.play(reduceMotion: true)
        XCTAssertTrue(film.isOver)
        XCTAssertNil(film.filmStart)
    }

    /// The plane gets the flights of the route as they are, from beginning to end
    func testFlightStates() throws {
        let (route, _) = try makeRoute(size: CGSize(width: 402, height: 778))
        XCTAssertEqual(route.flights.count, 3)
        for flight in route.flights {
            let states = flight.states
            XCTAssertEqual(Double(states.count - 1), (flight.end - flight.start) * 120, accuracy: 1)
            for (index, state) in states.enumerated() {
                let time = flight.start + (flight.end - flight.start) * Double(index) / Double(states.count - 1)
                XCTAssertEqual(state.point.x, flight.state(at: time).point.x, accuracy: 0.01)
                XCTAssertEqual(state.point.y, flight.state(at: time).point.y, accuracy: 0.01)
            }
            // It does not turn over on its way
            XCTAssertEqual(Set(states.map { cos($0.radians) < 0 }).count, 1)
        }
    }

    /// Four short words in every language, with the year of the tariff in force; the longer row fits on iPhone SE
    func testWords() throws {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        let expected: [SupportedLanguage: [[String]]] = [
            .turkish: [["Ücretsiz", "Reklamsız"], ["2027", "Açık kaynak"]],
            .english: [["Free", "No ads"], ["2027", "Open source"]],
            .swedish: [["Gratis", "Reklamfri"], ["2027", "Öppen källkod"]]
        ]
        let font = UIFont.systemFont(ofSize: 24, weight: .heavy)
        for (language, words) in expected {
            LocaleManager.shared.setLanguage(language)
            let year = TariffYear.current.displayName
            XCTAssertEqual(OnboardingWords.rows, words.map { $0.map { $0 == "2027" ? year : $0 } })
            for row in OnboardingWords.rows {
                let width = row.reduce(18) { $0 + ($1 as NSString).size(withAttributes: [.font: font]).width }
                XCTAssertLessThan(width, 375 - 40, "\(row)")
            }
            XCTAssertFalse(LocalizationKeys.Accessibility.onboardingFilm.localized.hasPrefix("a11y"))
        }
    }

    /// The example must stay above the minimum fee, also with the next tariff: its note is not drawn
    func testExample() throws {
        let result = OnboardingViewModel.exampleResult
        let breakdown = result.mediationFee.calculationBreakdown
        XCTAssertNil(result.minimumFeeNote)
        XCTAssertEqual(result.amount, try XCTUnwrap(breakdown.bracketTotal), accuracy: 0.001)
        XCTAssertGreaterThan(result.amount, try XCTUnwrap(breakdown.minimumFeeThreshold))
        XCTAssertEqual(result.input.tariffYear, .current)
    }

    // MARK: - Helper

    /// The elements where the phone shows them: in the middle, as high as the space above the words and the button
    private func makeRoute(size: CGSize) throws -> (route: OnboardingRoute, places: [OnboardingPlace: CGRect]) {
        let scale = (size.height - 170) / 866, left = size.width / 2 - 195 * scale
        func frame(_ y: CGFloat, _ height: CGFloat, inset: CGFloat = 16) -> CGRect {
            CGRect(x: left + inset * scale, y: 8 + (y + 11) * scale, width: (390 - 2 * inset) * scale, height: height * scale)
        }
        let places: [OnboardingPlace: CGRect] = [
            .mediationFee: frame(655, 90), .amount: frame(310, 50, inset: 32), .calculate: frame(392, 56),
            .fee: frame(464, 130), .detailFee: frame(142, 130)
        ]
        return (OnboardingRoute(size: size, places: places), places)
    }
}
