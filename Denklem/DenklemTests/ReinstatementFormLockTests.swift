//
//  ReinstatementFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks what the Reinstatement screen calculates, from the typed text to the fee.
///
/// The expected values were recorded from the code at cff2961, before the redesign of the form
/// (2026-12-26), and compared with a separate calculation from the tariff. A redesign must never
/// change them: when a test here fails, the screen is wrong, not the table.
@available(iOS 26.0, *)
@MainActor
final class ReinstatementFormLockTests: XCTestCase {

    // MARK: - Recorded Values

    // One column per tariff: 2025, 2026. "m": marked as minimum fee

    private static let years: [TariffYear] = [.year2025, .year2026]

    /// Agreement: compensation, idle wage, other rights ("-": left empty), then the fees.
    /// The totals are at and one lira above every border of the two tariffs, split in different ways.
    private static let agreementFees = """
        1 1 - 6000.00m 9000.00m
        500 250 250 6000.00m 9000.00m
        23_334 66_666 9_999 6000.00m 9000.00m
        60_000 40_000 - 6000.00 9000.00m
        50_000 25_000 25_001 6000.06 9000.00m
        35_001 99_999 14_999 8999.94 9000.00m
        90_000 60_000 - 9000.00 9000.00
        75_000 37_500 37_501 9000.06 9000.06
        37_334 106_666 16_000 9600.00 9600.00
        180_000 120_000 - 18000.00 18000.00
        150_000 75_000 75_001 18000.05 18000.06
        140_000 400_000 60_000 33000.00 36000.00
        360_000 240_001 - 33000.05 36000.05
        390_000 195_000 195_000 42000.00 45000.00
        182_001 520_000 78_000 42000.04 45000.05
        936_000 624_000 - 73200.00 84000.00
        780_000 390_000 390_001 73200.03 84000.04
        728_000 2_080_000 312_000 120000.00 146400.00
        1_872_000 1_248_001 - 120000.02 146400.03
        3_120_000 1_560_000 1_560_000 182400.00 240000.00
        1_456_001 4_160_000 624_000 182400.02 240000.02
        4_680_000 3_120_000 - 213600.00 271200.00
        3_900_000 1_950_000 1_950_001 213600.02 271200.02
        3_276_000 9_360_000 1_404_000 307200.00 396000.00
        8_424_000 5_616_001 - 307200.01 396000.02
        7_800_000 3_900_000 3_900_000 322800.00 427200.00
        3_640_001 10_400_000 1_560_000 322800.01 427200.02
        15_912_000 10_608_000 - 432000.00 591000.00
        13_260_000 6_630_000 6_630_001 432000.01 591000.02
        6_552_000 18_720_000 2_808_000 439800.00 614400.00
        16_848_000 11_232_001 - 439800.01 614400.01
        26_520_000 13_260_000 13_260_000 564600.00 864000.00
        12_376_001 35_360_000 5_304_000 564600.01 864000.01
        36_000_000 24_000_000 - 599400.00 898800.00
        100_000 50_000 10_000 9600.00 9600.00
        80_000 40_000 - 7200.00 9000.00m
        999_999_999 1 - 5299400.00 5598800.00
        1 999_999_999 - 5299400.00 5598800.00
        1 1 999_999_999 5299400.00 5598800.00
        999_999_999 999_999_999 999_999_999 15299399.98 15598799.98
        """

    /// No agreement: party count, then the fees
    private static let noAgreementFees = """
        2 3140.00 4520.00
        3 3300.00 4920.00
        4 3300.00 4920.00
        5 3300.00 4920.00
        6 3500.00 5120.00
        8 3500.00 5120.00
        10 3500.00 5120.00
        11 3700.00 5320.00
        12 3700.00 5320.00
        20 3700.00 5320.00
        100 3700.00 5320.00
        999 3700.00 5320.00
        1_000 3700.00 5320.00
        """

    // MARK: - Set Up

    private var languageBefore: SupportedLanguage?

    override func setUp() async throws {
        languageBefore = LocaleManager.shared.currentLanguage
        LocaleManager.shared.setLanguage(.turkish)
    }

    override func tearDown() async throws {
        if let languageBefore {
            LocaleManager.shared.setLanguage(languageBefore)
        }
    }

    // MARK: - Tests

    func testAgreement() throws {
        for row in rows(of: Self.agreementFees) {
            for (year, fee) in zip(Self.years, row.dropFirst(3)) {
                let form = makeForm(year, compensation: row[0], idleWage: row[1], otherRights: row[2] == "-" ? "" : row[2])
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(year.rawValue) \(row)"
                let result = try XCTUnwrap(form.calculationResult, place)
                let breakdown = try XCTUnwrap(result.breakdown, place)
                XCTAssertEqual(String(format: "%.2f", result.totalFee) + (breakdown.isMinimumApplied ? "m" : ""), fee, place)
                XCTAssertEqual(result.tariffYear, year, place)

                // The details show what was typed
                XCTAssertEqual(breakdown.nonReinstatementCompensation, Double(row[0]), place)
                XCTAssertEqual(breakdown.idlePeriodWage, Double(row[1]), place)
                XCTAssertEqual(breakdown.otherRights, Double(row[2]), place)
                XCTAssertEqual(breakdown.totalAmount, row.prefix(3).compactMap(Double.init).reduce(0, +), place)
            }
        }
    }

    func testNoAgreement() throws {
        for row in rows(of: Self.noAgreementFees) {
            for (year, fee) in zip(Self.years, row.dropFirst()) {
                let form = makeForm(year, partyCount: row[0])
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(year.rawValue) \(row[0]) parties"
                let result = try XCTUnwrap(form.calculationResult, place)
                XCTAssertEqual(String(format: "%.2f", result.totalFee), fee, place)
                XCTAssertEqual(result.partyCount, Int(row[0]), place)
                XCTAssertEqual(result.fixedFeeUsed, result.totalFee / 2, "two hours, \(place)")
                XCTAssertNil(result.breakdown, place)
            }
        }
    }

    /// Answers that are still filled in from the other case, but hidden now, do not change the fee
    func testHiddenAnswersDoNotCount() {
        let form = makeForm(.year2026, compensation: "100000", idleWage: "50000", otherRights: "10000")
        form.partyCountText = "11"
        form.calculate()
        XCTAssertEqual(form.calculationResult?.totalFee, 9_600)

        form.selectedAgreementStatus = .notAgreed
        form.calculate()
        XCTAssertEqual(form.calculationResult?.totalFee, 5_320)

        form.selectedAgreementStatus = .agreed
        form.calculate()
        XCTAssertEqual(form.calculationResult?.totalFee, 9_600)
    }

    /// The same amounts typed digit by digit in the three number formats
    func testNumberFormats() {
        let cases: [(SupportedLanguage, String, String)] = [
            (.turkish, "15008500,50", "15.008.500,50"),
            (.english, "15008500.50", "15,008,500.50"),
            (.swedish, "15008500,50", "15\u{a0}008\u{a0}500,50")
        ]
        for (language, typed, shown) in cases {
            LocaleManager.shared.setLanguage(language)
            let form = makeForm(.year2026, compensation: typed, idleWage: typed, otherRights: typed)
            XCTAssertEqual([form.compensationText, form.idleWageText, form.otherRightsText], [shown, shown, shown], "\(language)")
            form.calculate()
            XCTAssertEqual(form.calculationResult?.breakdown?.totalAmount, 45_025_501.5, "\(language)")
            XCTAssertEqual(form.calculationResult?.totalFee ?? 0, 783_855.015, accuracy: 0.001, "\(language)")
        }
    }

    /// Inputs that must never lead to a fee
    func testRejectedInputs() {
        for amount in ["", "0", "0,00", "1000000000", "999999999,99"] {
            for form in [makeForm(.year2026, compensation: amount, idleWage: "50000"),
                         makeForm(.year2026, compensation: "50000", idleWage: amount)] {
                form.calculate()
                XCTAssertNil(form.calculationResult, "amount '\(amount)'")
            }
        }
        let form = makeForm(.year2026, compensation: "50000", idleWage: "50000", otherRights: "1000000000")
        form.calculate()
        XCTAssertNil(form.calculationResult, "other rights too high")

        for count in ["", "0", "1", "1001", "99999999999999999999"] {
            let form = makeForm(.year2026, partyCount: count)
            form.calculate()
            XCTAssertNil(form.calculationResult, "party count '\(count)'")
        }
    }

    /// The other rights are optional: empty and 0 give the same fee
    func testOtherRightsAreOptional() {
        for other in ["", "0"] {
            let form = makeForm(.year2026, compensation: "100000", idleWage: "60000", otherRights: other)
            XCTAssertTrue(form.isCalculateButtonEnabled)
            form.calculate()
            XCTAssertEqual(form.calculationResult?.totalFee, 9_600, "other rights '\(other)'")
        }
    }

    // MARK: - Helpers

    private func rows(of table: String) -> [[String]] {
        table.split(separator: "\n").map { row in
            row.split(separator: " ").map { $0.replacingOccurrences(of: "_", with: "") }
        }
    }

    private func makeForm(_ year: TariffYear, compensation: String, idleWage: String,
                          otherRights: String = "") -> ReinstatementViewModel {
        let form = ReinstatementViewModel(selectedYear: year)
        form.selectedAgreementStatus = .agreed
        type(compensation, into: \.compensationText, of: form)
        type(idleWage, into: \.idleWageText, of: form)
        type(otherRights, into: \.otherRightsText, of: form)
        return form
    }

    private func makeForm(_ year: TariffYear, partyCount: String) -> ReinstatementViewModel {
        let form = ReinstatementViewModel(selectedYear: year)
        form.selectedAgreementStatus = .notAgreed
        form.partyCountText = partyCount
        form.formatPartyCountInput()
        return form
    }

    /// Types like a user: one character at a time, formatted after each one as on the screen
    private func type(_ text: String, into field: ReferenceWritableKeyPath<ReinstatementViewModel, String>,
                      of form: ReinstatementViewModel) {
        for character in text {
            var value = form[keyPath: field] + String(character)
            form.formatAmountInput(&value)
            form[keyPath: field] = value
        }
    }
}
