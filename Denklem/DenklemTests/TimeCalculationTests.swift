//
//  TimeCalculationTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// The end dates always belong to the date above them, also when another day is tapped in the
/// calendar while the results are open.
@available(iOS 26.0, *)
@MainActor
final class TimeCalculationTests: XCTestCase {

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try XCTUnwrap(Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
    }

    private func endDates(_ form: TimeCalculationViewModel) -> [Date] {
        form.results.flatMap { [$0.normalDeadline, $0.extendedDeadline] }
    }

    func testEndDatesFollowTheDateWhileTheResultsAreOpen() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 26)
        form.calculate()
        XCTAssertTrue(form.showResults)

        for (year, month, day) in [(2026, 12, 10), (2024, 2, 29), (2025, 10, 31), (2026, 12, 26)] {
            form.startDate = try date(year, month, day)
            let newForm = TimeCalculationViewModel()
            newForm.startDate = form.startDate
            newForm.calculate()
            XCTAssertFalse(newForm.results.isEmpty)
            XCTAssertEqual(endDates(form), endDates(newForm), "\(day).\(month).\(year)")
            XCTAssertTrue(form.showResults)
        }
    }

    /// Labor law, three weeks and one more: 10 December 2026 ends on 31 December and 7 January
    func testLaborLawEndDates() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 26)
        form.calculate()
        form.startDate = try date(2026, 12, 10)
        let labor = try XCTUnwrap(form.results.first { $0.disputeType == .workerEmployer })
        XCTAssertTrue(Calendar.current.isDate(labor.normalDeadline, inSameDayAs: try date(2026, 12, 31)))
        XCTAssertTrue(Calendar.current.isDate(labor.extendedDeadline, inSameDayAs: try date(2027, 1, 7)))
    }

    /// The calculation accepts dates up to a year ahead: a later one closes the results instead of emptying them
    func testDateOutsideTheLimitsClosesTheResults() throws {
        let form = TimeCalculationViewModel()
        form.calculate()
        XCTAssertTrue(form.showResults)
        form.startDate = try XCTUnwrap(Calendar.current.date(byAdding: .year, value: 2, to: Date()))
        XCTAssertTrue(form.results.isEmpty)
        XCTAssertFalse(form.showResults)
    }

    /// With closed results a tapped day opens nothing
    func testClosedResultsStayClosed() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 10)
        XCTAssertFalse(form.showResults)
        form.calculate()
        form.showResults = false
        form.startDate = try date(2026, 12, 11)
        XCTAssertFalse(form.showResults)
    }
}
