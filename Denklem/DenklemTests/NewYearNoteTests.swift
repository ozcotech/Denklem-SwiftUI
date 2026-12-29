//
//  NewYearNoteTests.swift
//  DenklemTests
//
//  Created by ozkan on 29.12.2026.
//

import XCTest
@testable import Denklem

/// The mark on the year button in December, January and February (`YearToolbarMenu`)
@MainActor
final class NewYearNoteTests: XCTestCase {

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try XCTUnwrap(Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
    }

    /// In December only when the app has the tariff of the next year
    func testMarkedYears() throws {
        let cases: [(date: Date, marked: TariffYear?)] = [
            (try date(2026, 1, 1), .year2026),
            (try date(2026, 3, 1), nil),
            (try date(2025, 12, 1), .year2025),
            (try date(2026, 11, 30), nil),
            (try date(2026, 12, 1), .year2026),
            (try date(2026, 12, 31), .year2026),
            (try date(2027, 1, 1), .year2027),
            (try date(2027, 2, 28), .year2027),
            (try date(2027, 3, 1), nil),
            (try date(2027, 12, 31), nil),
            (try date(2028, 1, 15), nil)
        ]
        for (date, marked) in cases {
            for year in TariffYear.allCases {
                XCTAssertEqual(year.newYearNote(on: date) != nil, year == marked, "\(date) \(year)")
            }
        }
    }

    /// The attorney tariff changes in November
    func testAttorneyFeeYears_haveNoNote() throws {
        for year in AttorneyFeeTariffYear.allCases {
            for month in 1...12 {
                XCTAssertNil(year.newYearNote(on: try date(year.rawValue, month, 15)))
            }
        }
    }

    func testNote_inAllLanguages() throws {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        var notes: Set<String> = []
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            notes.insert(try XCTUnwrap(TariffYear.year2027.newYearNote(on: try date(2027, 1, 5))))
        }
        XCTAssertEqual(notes.count, SupportedLanguage.allCases.count)
        XCTAssertTrue(notes.contains("Arabuluculuk süreci hangi yıl sonuçlandıysa o yılın tarifesi uygulanır."))
    }
}
