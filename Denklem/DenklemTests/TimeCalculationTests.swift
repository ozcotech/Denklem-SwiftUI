//
//  TimeCalculationTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// The end dates always belong to the day above them, and the cards say how much time is left.
@available(iOS 26.0, *)
@MainActor
final class TimeCalculationTests: XCTestCase {

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12) throws -> Date {
        try XCTUnwrap(Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour)))
    }

    private func endDates(_ form: TimeCalculationViewModel) -> [Date] {
        form.results.flatMap { [$0.normalDeadline, $0.extendedDeadline] }
    }

    // MARK: - Dates

    /// Opens with today, the end dates are there without a tap
    func testOpensWithToday() {
        let form = TimeCalculationViewModel()
        XCTAssertTrue(form.isStartToday)
        XCTAssertEqual(form.results.count, 8)
        XCTAssertEqual(form.limits.first?.status(on: form.today), .running(days: 21))
        XCTAssertNil(form.errorMessage)
    }

    /// The screen is a tab and stays open for days: "today" moves along to the new day, a chosen day stays
    func testNewDay() throws {
        let form = TimeCalculationViewModel()
        let calendar = Calendar.current
        let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: form.today))

        form.updateToday(to: tomorrow)
        XCTAssertTrue(form.isStartToday)
        XCTAssertTrue(calendar.isDate(form.startDate, inSameDayAs: tomorrow))
        XCTAssertEqual(form.limits.first?.status(on: form.today), .running(days: 21))

        // Same day: nothing moves, not even the time
        let start = form.startDate
        form.updateToday(to: tomorrow.addingTimeInterval(1))
        XCTAssertEqual(form.startDate, start)

        // A chosen day stays, only the days that are left change
        let chosen = try date(2026, 12, 10)
        form.startDate = chosen
        form.updateToday(to: try XCTUnwrap(calendar.date(byAdding: .day, value: 2, to: tomorrow)))
        XCTAssertEqual(form.startDate, chosen)
        XCTAssertFalse(form.isStartToday)
    }

    func testEndDatesFollowTheDate() throws {
        let form = TimeCalculationViewModel()
        for (year, month, day) in [(2026, 12, 10), (2024, 2, 29), (2025, 10, 31), (2026, 12, 26)] {
            form.startDate = try date(year, month, day)
            let shown = endDates(form)
            form.calculate()
            XCTAssertEqual(shown.count, 16)
            XCTAssertEqual(shown, endDates(form), "\(day).\(month).\(year)")
        }
    }

    /// Labor law, three weeks and one more: 10 December 2026 ends on 31 December and 7 January
    func testLaborLawEndDates() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 10)
        let labor = try XCTUnwrap(form.results.first { $0.disputeType == .workerEmployer })
        XCTAssertTrue(Calendar.current.isDate(labor.normalDeadline, inSameDayAs: try date(2026, 12, 31)))
        XCTAssertTrue(Calendar.current.isDate(labor.extendedDeadline, inSameDayAs: try date(2027, 1, 7)))
    }

    /// Every day that the date field offers can be calculated
    func testBothEndsOfTheDateRange() {
        let form = TimeCalculationViewModel()
        for day in [form.dateRange.lowerBound, form.dateRange.upperBound] {
            form.startDate = day
            XCTAssertEqual(form.results.count, 8, "\(day)")
            XCTAssertNil(form.errorMessage)
        }
        XCTAssertFalse(form.isStartToday)
        form.selectToday()
        XCTAssertTrue(form.isStartToday)
        XCTAssertEqual(form.results.count, 8)
    }

    /// The wheels of the calendar keep the day (or the last day of a shorter month): the calendar stays open.
    /// A tapped day closes it.
    func testMonthAndYearWheels() throws {
        let old = try date(2026, 12, 31)
        for (year, month, day) in [(2025, 12, 31), (2026, 11, 30), (2024, 2, 29), (2027, 1, 31)] {
            XCTAssertTrue(FormDateField.isMonthChange(from: old, to: try date(year, month, day)), "\(day).\(month).\(year)")
        }
        for (year, month, day) in [(2026, 12, 30), (2026, 12, 1), (2026, 11, 29), (2025, 12, 10), (2027, 1, 30)] {
            XCTAssertFalse(FormDateField.isMonthChange(from: old, to: try date(year, month, day)), "\(day).\(month).\(year)")
        }
    }

    // MARK: - Cards

    /// The eight dispute types on three cards, with the same end dates as their results
    func testLimits() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 10)
        XCTAssertEqual(form.limits.map(\.id), ["3-4", "6-8", "2-3"])
        XCTAssertEqual(form.limits.map(\.disputeTypes), [
            [.workerEmployer, .consumer, .rent, .partnershipDissolution, .condominium, .neighbor],
            [.commercial],
            [.agriculturalProduction]
        ])
        for limit in form.limits {
            for type in limit.disputeTypes {
                let result = try XCTUnwrap(form.results.first { $0.disputeType == type })
                XCTAssertEqual(result.normalDeadline, limit.deadline)
                XCTAssertEqual(result.extendedDeadline, limit.extendedDeadline)
            }
        }
    }

    /// Days left over the whole life of a 3 + 1 week limit, whatever the time of day is
    func testStatus() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 10, hour: 18)
        let limit = try XCTUnwrap(form.limits.first)
        let expected: [(Date, Date, TimeLimit.Status)] = [
            (try date(2026, 12, 9, hour: 0), try date(2026, 12, 9, hour: 23), .running(days: 22)),
            (try date(2026, 12, 10, hour: 0), try date(2026, 12, 10, hour: 23), .running(days: 21)),
            (try date(2026, 12, 30, hour: 0), try date(2026, 12, 30, hour: 23), .running(days: 1)),
            (try date(2026, 12, 31, hour: 0), try date(2026, 12, 31, hour: 23), .lastDay),
            (try date(2027, 1, 1, hour: 0), try date(2027, 1, 1, hour: 23), .extended(days: 6)),
            (try date(2027, 1, 6, hour: 0), try date(2027, 1, 6, hour: 23), .extended(days: 1)),
            (try date(2027, 1, 7, hour: 0), try date(2027, 1, 7, hour: 23), .lastExtendedDay),
            (try date(2027, 1, 8, hour: 0), try date(2027, 1, 8, hour: 23), .ended)
        ]
        for (early, late, status) in expected {
            XCTAssertEqual(limit.status(on: early), status, "\(early)")
            XCTAssertEqual(limit.status(on: late), status, "\(late)")
        }
    }

    func testProgress() throws {
        let form = TimeCalculationViewModel()
        form.startDate = try date(2026, 12, 10)
        let limit = try XCTUnwrap(form.limits.first)
        let expected: [(Date, Double, Double)] = [
            (try date(2026, 12, 1), 0, 0), (try date(2026, 12, 10), 0, 0), (try date(2026, 12, 17), 1.0 / 3, 0),
            (try date(2026, 12, 31), 1, 0), (try date(2027, 1, 7), 1, 1), (try date(2027, 3, 1), 1, 1)
        ]
        for (day, normal, extra) in expected {
            XCTAssertEqual(limit.progress(on: day).normal, normal, accuracy: 0.0001, "\(day)")
            XCTAssertEqual(limit.progress(on: day).extension, extra, accuracy: 0.0001, "\(day)")
        }
    }

    /// Names on the cards and in the details, and what the cards say on the two end dates
    func testTexts() throws {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }

        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            for limit in TimeCalculationViewModel().limits {
                for type in limit.disputeTypes {
                    XCTAssertFalse(type.timeLimitName.isEmpty || type.timeLimitName.contains("time_calculation"), type.timeLimitName)
                }
                // Without the bullets the same names as for VoiceOver
                XCTAssertEqual(limit.bulletedNames.replacingOccurrences(of: "\u{A0}• ", with: ", ").replacingOccurrences(of: "\u{A0}", with: " "),
                               limit.spokenNames)
            }
        }

        LocaleManager.shared.setLanguage(.turkish)
        XCTAssertTrue(TimeCalculationViewModel().limits[0].bulletedNames.hasPrefix("İşçi-İşveren\u{A0}• Tüketici\u{A0}• Kira"))
        XCTAssertEqual(LocalizationKeys.TimeCalculation.Result.extendedDeadline.localized, "Son Gün")
        XCTAssertEqual(TimeLimit.Status.lastDay.text, "Süre bugün doluyor")
        XCTAssertEqual(TimeLimit.Status.lastExtendedDay.text, "Bugün son gün")
    }
}
