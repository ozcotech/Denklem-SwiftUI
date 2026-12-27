//
//  AttorneyFeeFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks what the Attorney Fee screen calculates, from the typed text to the fee.
///
/// The expected values were recorded from the code at c26b163, before the redesign of the form
/// (2026-12-26), and compared with a separate calculation from the tariff. A redesign must never
/// change them: when a test here fails, the screen is wrong, not the table.
@available(iOS 26.0, *)
@MainActor
final class AttorneyFeeFormLockTests: XCTestCase {

    // MARK: - Recorded Values

    // One column per tariff: 2025, 2026, 2027.
    // "m": marked as minimum fee, "x": limited to the amount itself

    /// Monetary, agreement: amounts at and one lira above or below every border of the three tariffs
    private static let agreementFees = """
        1 1.00mx 1.00mx 1.00mx
        5_000 5000.00mx 5000.00mx 5000.00mx
        6_999 6999.00mx 6999.00mx 6999.00mx
        7_000 7000.00mx 7000.00mx 7000.00mx
        7_001 7001.00mx 7001.00mx 7001.00mx
        7_999 7999.00mx 7999.00mx 7999.00mx
        8_000 8000.00mx 8000.00mx 8000.00mx
        8_001 8001.00mx 8001.00mx 8001.00mx
        8_749 8749.00mx 8749.00mx 8749.00mx
        8_750 8750.00m 8750.00mx 8750.00mx
        8_751 8750.00m 8751.00mx 8751.00mx
        9_999 8750.00m 9999.00mx 9999.00mx
        10_000 8750.00m 10000.00m 10000.00mx
        10_001 8750.00m 10000.00m 10001.00mx
        12_499 8750.00m 10000.00m 12499.00mx
        12_500 8750.00m 10000.00m 12500.00m
        12_501 8750.00m 10000.00m 12500.00m
        43_749 8750.00m 10000.00m 12500.00m
        43_750 8750.00 10000.00m 12500.00m
        49_999 9999.80 10000.00m 12500.00m
        50_000 10000.00 10000.00 12500.00m
        62_499 12499.80 12499.80 12500.00m
        62_500 12500.00 12500.00 12500.00
        400_000 80000.00 80000.00 80000.00
        400_001 80000.19 80000.20 80000.20
        600_000 117500.00 120000.00 120000.00
        600_001 117500.19 120000.19 120000.20
        800_000 155000.00 157500.00 160000.00
        800_001 155000.17 157500.19 160000.19
        1_200_000 225000.00 232500.00 235000.00
        1_200_001 225000.18 232500.18 235000.19
        1_600_000 295000.00 302500.00 310000.00
        1_600_001 295000.14 302500.18 310000.18
        2_400_000 405000.00 442500.00 450000.00
        2_400_001 405000.14 442500.16 450000.18
        2_800_000 460000.00 507500.00 520000.00
        2_800_001 460000.10 507500.16 520000.18
        3_200_000 500000.00 572500.00 590000.00
        3_200_001 500000.10 572500.16 590000.16
        3_600_000 540000.00 637500.00 655000.00
        3_600_001 540000.10 637500.14 655000.16
        4_400_000 620000.00 747500.00 785000.00
        4_400_001 620000.06 747500.14 785000.16
        4_800_000 645000.00 802500.00 850000.00
        4_800_001 645000.06 802500.14 850000.14
        5_400_000 682500.00 885000.00 932500.00
        5_400_001 682500.06 885000.10 932500.14
        6_400_000 745000.00 985000.00 1070000.00
        6_400_001 745000.04 985000.10 1070000.14
        7_200_000 775000.00 1065000.00 1180000.00
        7_200_001 775000.04 1065000.10 1180000.10
        7_800_000 797500.00 1125000.00 1240000.00
        7_800_001 797500.04 1125000.06 1240000.10
        8_800_000 835000.00 1187500.00 1340000.00
        8_800_001 835000.03 1187500.06 1340000.10
        10_400_000 875000.00 1287500.00 1500000.00
        10_400_001 875000.03 1287500.06 1500000.06
        10_800_000 885000.00 1312500.00 1525000.00
        10_800_001 885000.03 1312500.04 1525000.06
        11_600_000 905000.00 1342500.00 1575000.00
        11_600_001 905000.01 1342500.04 1575000.06
        14_400_000 940000.00 1447500.00 1750000.00
        14_400_001 940000.01 1447500.02 1750000.04
        18_600_000 992500.00 1552500.00 1907500.00
        18_600_001 992500.01 1552500.01 1907500.04
        19_200_000 1000000.00 1560000.00 1930000.00
        19_200_001 1000000.01 1560000.01 1930000.02
        24_800_000 1070000.00 1630000.00 2070000.00
        24_800_001 1070000.01 1630000.01 2070000.01
        999_999_999 13259999.99 13819999.99 14259999.99
        """

    /// Monetary, no agreement: the fixed fee, never more than the claim
    private static let noAgreementFees = """
        1 1.00x 1.00x 1.00x
        5_000 5000.00x 5000.00x 5000.00x
        6_999 6999.00x 6999.00x 6999.00x
        7_000 7000.00m 7000.00x 7000.00x
        7_001 7000.00m 7001.00x 7001.00x
        7_999 7000.00m 7999.00x 7999.00x
        8_000 7000.00m 8000.00m 8000.00x
        8_001 7000.00m 8000.00m 8001.00x
        8_749 7000.00m 8000.00m 8749.00x
        8_750 7000.00m 8000.00m 8750.00x
        8_751 7000.00m 8000.00m 8751.00x
        9_999 7000.00m 8000.00m 9999.00x
        10_000 7000.00m 8000.00m 10000.00m
        10_001 7000.00m 8000.00m 10000.00m
        12_499 7000.00m 8000.00m 10000.00m
        12_500 7000.00m 8000.00m 10000.00m
        12_501 7000.00m 8000.00m 10000.00m
        50_000 7000.00m 8000.00m 10000.00m
        1_000_000 7000.00m 8000.00m 10000.00m
        999_999_999 7000.00m 8000.00m 10000.00m
        """

    /// Non-monetary, agreement: fee per court
    private static let courtFees = """
        civil_peace 22500.00 37500.00 50000.00
        first_instance 37500.00 56250.00 77500.00
        consumer 18750.00 28125.00 37500.00
        intellectual_property 50000.00 68750.00 87500.00
        """

    /// Non-monetary, no agreement: one fixed fee
    private static let fixedFees = "7000.00m 8000.00m 10000.00m"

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

    func testMonetaryAgreement() throws {
        try check(Self.agreementFees, type: .monetaryAgreement) { form, amount in
            type(amount, into: form)
        }
    }

    func testMonetaryNoAgreement() throws {
        try check(Self.noAgreementFees, type: .monetaryNoAgreement) { form, amount in
            form.selectedAgreementStatus = .notAgreed
            type(amount, into: form)
        }
    }

    func testNonMonetaryAgreement() throws {
        try check(Self.courtFees, type: .nonMonetaryAgreement) { form, court in
            form.selectedDisputeType = .nonMonetary
            form.selectCourtType(try XCTUnwrap(AttorneyFeeConstants.CourtType(rawValue: court)))
        }
        XCTAssertEqual(Self.courtFees.split(separator: "\n").count, AttorneyFeeConstants.CourtType.allCases.count)
    }

    func testNonMonetaryNoAgreement() throws {
        try check("fixed " + Self.fixedFees, type: .nonMonetaryNoAgreement) { form, _ in
            form.selectedDisputeType = .nonMonetary
            form.selectedAgreementStatus = .notAgreed
        }
    }

    /// The fee shown beside each court in the menu is the fee that is calculated
    func testCourtMenuShowsTheCalculatedFee() {
        for year in AttorneyFeeTariffYear.allCases {
            for court in AttorneyFeeConstants.CourtType.allCases {
                let form = AttorneyFeeViewModel(selectedYear: year)
                form.selectedDisputeType = .nonMonetary
                form.selectCourtType(court)
                form.calculate()
                XCTAssertEqual(form.calculationResult?.fee, court.feeWithBonus(for: year.rawValue), "\(year) \(court)")
            }
        }
    }

    /// An answer that is still filled in from another choice, but hidden now, does not change the fee
    func testHiddenAnswersDoNotCount() {
        let form = AttorneyFeeViewModel(selectedYear: .year2026)
        type("1000000", into: form)
        form.selectedDisputeType = .nonMonetary
        form.selectCourtType(.firstInstance)
        form.calculate()
        XCTAssertEqual(form.calculationResult?.fee, 56_250)

        form.selectedAgreementStatus = .notAgreed
        form.calculate()
        XCTAssertEqual(form.calculationResult?.fee, 8_000)

        form.selectedDisputeType = .monetary
        form.selectedAgreementStatus = .agreed
        form.calculate()
        XCTAssertEqual(form.calculationResult?.fee, 195_000)
        XCTAssertNil(form.calculationResult?.breakdown.courtType)
    }

    /// The same amount typed digit by digit in the three number formats
    func testNumberFormats() {
        let cases: [(SupportedLanguage, String, String)] = [
            (.turkish, "1000000,80", "1.000.000,80"),
            (.english, "1000000.80", "1,000,000.80"),
            (.swedish, "1000000,80", "1\u{a0}000\u{a0}000,80")
        ]
        for (language, typed, shown) in cases {
            LocaleManager.shared.setLanguage(language)
            let form = AttorneyFeeViewModel(selectedYear: .year2026)
            type(typed, into: form)
            XCTAssertEqual(form.amountText, shown, "\(language)")
            form.calculate()
            XCTAssertEqual(form.calculationResult?.fee ?? 0, 195_000.15, accuracy: 0.001, "\(language)")
        }
    }

    /// Inputs that must never lead to a fee
    func testRejectedInputs() {
        for status in AttorneyFeeAgreementStatus.allCases {
            for amount in ["", "0", "1000000000", "12345678901234"] {
                let form = AttorneyFeeViewModel(selectedYear: .year2026)
                form.selectedAgreementStatus = status
                form.amountText = amount
                form.formatAmountInput()
                form.calculate()
                XCTAssertNil(form.calculationResult, "\(status) amount '\(amount)'")
            }
        }
        let form = AttorneyFeeViewModel(selectedYear: .year2026)
        form.selectedDisputeType = .nonMonetary
        XCTAssertFalse(form.isCalculateButtonEnabled)
        form.calculate()
        XCTAssertNil(form.calculationResult, "no court")
    }

    // MARK: - Helpers

    /// Types like a user: one character at a time, formatted after each one as on the screen
    private func type(_ text: String, into form: AttorneyFeeViewModel) {
        for character in text {
            form.amountText.append(character)
            form.formatAmountInput()
        }
    }

    /// Fills in the form for every row and tariff of the table and compares the fee
    private func check(_ table: String, type: AttorneyFeeCalculationType,
                       fill: (AttorneyFeeViewModel, String) throws -> Void) throws {
        for row in table.split(separator: "\n").map({ $0.split(separator: " ").map(String.init) }) {
            let input = row[0].contains { $0.isNumber } ? row[0].replacingOccurrences(of: "_", with: "") : row[0]
            let expected = row.dropFirst()
            XCTAssertEqual(expected.count, AttorneyFeeTariffYear.allCases.count)

            for (year, fee) in zip(AttorneyFeeTariffYear.allCases, expected) {
                let form = AttorneyFeeViewModel(selectedYear: year)
                try fill(form, input)
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(year.rawValue) \(type) \(input)"
                let result = try XCTUnwrap(form.calculationResult, place)
                let actual = String(format: "%.2f", result.fee)
                    + (result.breakdown.isMinimumApplied ? "m" : "")
                    + (result.breakdown.isMaximumApplied ? "x" : "")
                XCTAssertEqual(actual, fee, place)
                XCTAssertEqual(result.calculationType, type, place)
                XCTAssertEqual(result.tariffYear, year.rawValue, place)
            }
        }
    }
}
