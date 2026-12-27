//
//  TimeCalculationLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks the end dates of the Time Calculation screen. The expected days come from a separate calculation, not from
/// the app: 3 + 1 weeks (Law 6325 Art. 18/A-9), 6 + 2 weeks (Commercial Code Art. 5/A-2), 2 + 1 weeks (agricultural production).
@available(iOS 26.0, *)
@MainActor
final class TimeCalculationLockTests: XCTestCase {

    /// Assignment date, then the end dates after 3 and 4, 6 and 8, 2 and 3 weeks
    private static let table = """
        2017-01-01 2017-01-22 2017-01-29 2017-02-12 2017-02-26 2017-01-15 2017-01-22
        2018-02-28 2018-03-21 2018-03-28 2018-04-11 2018-04-25 2018-03-14 2018-03-21
        2019-12-31 2020-01-21 2020-01-28 2020-02-11 2020-02-25 2020-01-14 2020-01-21
        2020-02-08 2020-02-29 2020-03-07 2020-03-21 2020-04-04 2020-02-22 2020-02-29
        2020-02-29 2020-03-21 2020-03-28 2020-04-11 2020-04-25 2020-03-14 2020-03-21
        2021-03-27 2021-04-17 2021-04-24 2021-05-08 2021-05-22 2021-04-10 2021-04-17
        2022-10-30 2022-11-20 2022-11-27 2022-12-11 2022-12-25 2022-11-13 2022-11-20
        2023-02-01 2023-02-22 2023-03-01 2023-03-15 2023-03-29 2023-02-15 2023-02-22
        2024-01-31 2024-02-21 2024-02-28 2024-03-13 2024-03-27 2024-02-14 2024-02-21
        2024-02-01 2024-02-22 2024-02-29 2024-03-14 2024-03-28 2024-02-15 2024-02-22
        2024-02-08 2024-02-29 2024-03-07 2024-03-21 2024-04-04 2024-02-22 2024-02-29
        2024-02-29 2024-03-21 2024-03-28 2024-04-11 2024-04-25 2024-03-14 2024-03-21
        2024-12-31 2025-01-21 2025-01-28 2025-02-11 2025-02-25 2025-01-14 2025-01-21
        2025-01-31 2025-02-21 2025-02-28 2025-03-14 2025-03-28 2025-02-14 2025-02-21
        2025-02-28 2025-03-21 2025-03-28 2025-04-11 2025-04-25 2025-03-14 2025-03-21
        2025-06-30 2025-07-21 2025-07-28 2025-08-11 2025-08-25 2025-07-14 2025-07-21
        2025-10-31 2025-11-21 2025-11-28 2025-12-12 2025-12-26 2025-11-14 2025-11-21
        2025-11-20 2025-12-11 2025-12-18 2026-01-01 2026-01-15 2025-12-04 2025-12-11
        2025-12-03 2025-12-24 2025-12-31 2026-01-14 2026-01-28 2025-12-17 2025-12-24
        2026-02-01 2026-02-22 2026-03-01 2026-03-15 2026-03-29 2026-02-15 2026-02-22
        2026-08-31 2026-09-21 2026-09-28 2026-10-12 2026-10-26 2026-09-14 2026-09-21
        2026-11-05 2026-11-26 2026-12-03 2026-12-17 2026-12-31 2026-11-19 2026-11-26
        2026-12-01 2026-12-22 2026-12-29 2027-01-12 2027-01-26 2026-12-15 2026-12-22
        2026-12-10 2026-12-31 2027-01-07 2027-01-21 2027-02-04 2026-12-24 2026-12-31
        2026-12-14 2027-01-04 2027-01-11 2027-01-25 2027-02-08 2026-12-28 2027-01-04
        2026-12-26 2027-01-16 2027-01-23 2027-02-06 2027-02-20 2027-01-09 2027-01-16
        """

    private static let threeWeeks: [DisputeType] = [.workerEmployer, .consumer, .rent, .partnershipDissolution, .condominium, .neighbor]

    private static let days: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    func testEndDates() throws {
        for row in Self.table.split(separator: "\n") {
            let day = row.split(separator: " ").map(String.init)
            // Early and late in the day: the time must not move the end date
            for hour in [0, 12, 23] {
                let start = try XCTUnwrap(Self.days.date(from: day[0])).addingTimeInterval(Double(hour) * 3_600 + 60)
                let form = TimeCalculationViewModel()
                form.startDate = start
                form.calculate()

                XCTAssertEqual(form.results.count, 8, day[0])
                for result in form.results {
                    let (first, weeks): (Int, [Int]) = Self.threeWeeks.contains(result.disputeType) ? (1, [3, 4])
                        : result.disputeType == .commercial ? (3, [6, 8]) : (5, [2, 3])
                    let label = "\(day[0]) \(hour):01 \(result.disputeType)"
                    XCTAssertEqual(Self.days.string(from: result.normalDeadline), day[first], label)
                    XCTAssertEqual(Self.days.string(from: result.extendedDeadline), day[first + 1], label)
                    XCTAssertEqual([result.normalWeeks, result.extendedWeeks], weeks, label)
                }
            }
        }
    }

    /// The eight dispute types with a time limit, each of them once
    func testDisputeTypes() {
        let form = TimeCalculationViewModel()
        form.calculate()
        XCTAssertEqual(Set(form.results.map(\.disputeType)), Set(Self.threeWeeks + [.commercial, .agriculturalProduction]))
    }
}
