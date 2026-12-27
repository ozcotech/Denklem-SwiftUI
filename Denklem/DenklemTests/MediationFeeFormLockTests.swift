//
//  MediationFeeFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 25.12.2026.
//

import XCTest
@testable import Denklem

/// Locks what the Mediation Fee screen calculates, from the typed text to the fee.
///
/// The expected values were recorded from the code at 074eab2, before the redesign of the form
/// (2026-12-25). A redesign must never change them: when a test here fails, the screen is wrong,
/// not the table. CalculationLockTests checks the calculators against the official tariff; this
/// file checks the way from the input fields to the calculators.
@available(iOS 26.0, *)
@MainActor
final class MediationFeeFormLockTests: XCTestCase {

    // MARK: - Recorded Values

    /// Agreement amounts at and one lira above every bracket border of both years
    private static let amounts = [
        1, 100_000, 150_000, 300_000, 300_001, 600_000, 600_001, 780_000, 780_001, 1_560_000, 1_560_001,
        3_120_000, 3_120_001, 6_240_000, 6_240_001, 7_800_000, 7_800_001, 14_040_000, 14_040_001, 15_008_500,
        15_600_000, 15_600_001, 26_520_000, 26_520_001, 28_080_000, 28_080_001, 53_040_000, 53_040_001,
        60_000_000, 999_999_999
    ]

    /// Party counts at the borders of the fee steps (2, 3-5, 6-10, 11 and more)
    private static let partyCounts = [2, 3, 5, 6, 10, 11, 1000]

    /// Monetary, agreement: year, dispute type, fee per amount ("m": the minimum fee was applied)
    private static let agreementFees = """
        2025 worker_employer 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 commercial 9000.00m 9000.00m 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 consumer 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 rent 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 neighbor 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 condominium 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 family 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 partnership_dissolution 9000.00m 9000.00m 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 agricultural_production 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2025 other 6000.00m 6000.00 9000.00 18000.00 18000.05 33000.00 33000.05 42000.00 42000.04 73200.00 73200.03 120000.00 120000.02 182400.00 182400.02 213600.00 213600.02 307200.00 307200.01 316885.00 322800.00 322800.01 432000.00 432000.01 439800.00 439800.01 564600.00 564600.01 599400.00 5299400.00
        2026 worker_employer 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 commercial 13000.00m 13000.00m 13000.00m 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 consumer 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 rent 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 neighbor 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 condominium 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 family 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 partnership_dissolution 13000.00m 13000.00m 13000.00m 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 agricultural_production 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        2026 other 9000.00m 9000.00m 9000.00 18000.00 18000.06 36000.00 36000.05 45000.00 45000.05 84000.00 84000.04 146400.00 146400.03 240000.00 240000.02 271200.00 271200.02 396000.00 396000.02 415370.00 427200.00 427200.02 591000.00 591000.02 614400.00 614400.01 864000.00 864000.01 898800.00 5598800.00
        """

    /// No agreement, the same for monetary and non-monetary: year, dispute type, fee per party count
    private static let noAgreementFees = """
        2025 worker_employer 3140.00 3300.00 3300.00 3500.00 3500.00 3700.00 3700.00
        2025 commercial 4600.00 4700.00 4700.00 4900.00 4900.00 5100.00 5100.00
        2025 consumer 3140.00 3300.00 3300.00 3500.00 3500.00 3700.00 3700.00
        2025 rent 3340.00 3500.00 3500.00 3700.00 3700.00 3900.00 3900.00
        2025 neighbor 3340.00 3500.00 3500.00 3700.00 3700.00 3900.00 3900.00
        2025 condominium 3340.00 3500.00 3500.00 3700.00 3700.00 3900.00 3900.00
        2025 family 3140.00 3300.00 3300.00 3500.00 3500.00 3700.00 3700.00
        2025 partnership_dissolution 3600.00 4000.00 4000.00 4200.00 4200.00 4400.00 4400.00
        2025 agricultural_production 3140.00 3300.00 3300.00 3500.00 3500.00 3700.00 3700.00
        2025 other 3140.00 3300.00 3300.00 3500.00 3500.00 3700.00 3700.00
        2026 worker_employer 4520.00 4920.00 4920.00 5120.00 5120.00 5320.00 5320.00
        2026 commercial 6000.00 6400.00 6400.00 6600.00 6600.00 6800.00 6800.00
        2026 consumer 4000.00 4400.00 4400.00 4600.00 4600.00 4800.00 4800.00
        2026 rent 4680.00 5080.00 5080.00 5280.00 5280.00 5480.00 5480.00
        2026 neighbor 4680.00 5080.00 5080.00 5280.00 5280.00 5480.00 5480.00
        2026 condominium 4680.00 5080.00 5080.00 5280.00 5280.00 5480.00 5480.00
        2026 family 4000.00 4400.00 4400.00 4600.00 4600.00 4800.00 4800.00
        2026 partnership_dissolution 4680.00 5080.00 5080.00 5280.00 5280.00 5480.00 5480.00
        2026 agricultural_production 4000.00 4400.00 4400.00 4600.00 4600.00 4800.00 4800.00
        2026 other 4000.00 4400.00 4400.00 4600.00 4600.00 4800.00 4800.00
        """

    /// Non-monetary, agreement: year, dispute type, fee
    private static let nonMonetaryAgreementFees = """
        2025 worker_employer 6000.00m
        2025 commercial 9000.00m
        2025 consumer 6000.00m
        2025 rent 6000.00m
        2025 neighbor 6000.00m
        2025 condominium 6000.00m
        2025 family 6000.00m
        2025 partnership_dissolution 9000.00m
        2025 agricultural_production 6000.00m
        2025 other 6000.00m
        2026 worker_employer 9000.00m
        2026 commercial 13000.00m
        2026 consumer 9000.00m
        2026 rent 9000.00m
        2026 neighbor 9000.00m
        2026 condominium 9000.00m
        2026 family 9000.00m
        2026 partnership_dissolution 13000.00m
        2026 agricultural_production 9000.00m
        2026 other 9000.00m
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

    func testMonetaryAgreement() throws {
        try check(Self.agreementFees, inputs: Self.amounts) { form, amount in
            type(String(amount), into: form)
        }
    }

    func testNoAgreementMonetary() throws {
        try check(Self.noAgreementFees, inputs: Self.partyCounts) { form, count in
            form.selectedAgreement = .notAgreed
            form.partyCountText = String(count)
            form.formatPartyCountInput()
        }
    }

    func testNoAgreementNonMonetary() throws {
        try check(Self.noAgreementFees, inputs: Self.partyCounts, isMonetary: false) { form, count in
            form.selectedAgreement = .notAgreed
            form.partyCountText = String(count)
            form.formatPartyCountInput()
        }
    }

    func testNonMonetaryAgreement() throws {
        try check(Self.nonMonetaryAgreementFees, inputs: [0], isMonetary: false) { _, _ in }
    }

    /// The same amount typed digit by digit in the three number formats
    func testNumberFormats() {
        let cases: [(SupportedLanguage, String, String)] = [
            (.turkish, "15008500,50", "15.008.500,50"),
            (.english, "15008500.50", "15,008,500.50"),
            (.swedish, "15008500,50", "15\u{a0}008\u{a0}500,50")
        ]
        for (language, typed, shown) in cases {
            LocaleManager.shared.setLanguage(language)
            let form = MediationFeeViewModel(selectedYear: .year2026)
            form.selectedDisputeType = .rent
            type(typed, into: form)
            XCTAssertEqual(form.amountText, shown, "\(language)")
            form.calculate()
            XCTAssertEqual(form.calculationResult?.amount ?? 0, 415_370.01, accuracy: 0.001, "\(language)")
        }
    }

    /// Inputs that must never lead to a fee
    func testRejectedInputs() {
        for count in ["", "0", "1", "1001", "99999999999999999999"] {
            let form = MediationFeeViewModel(selectedYear: .year2026)
            form.selectedAgreement = .notAgreed
            form.selectedDisputeType = .rent
            form.partyCountText = count
            form.formatPartyCountInput()
            form.calculate()
            XCTAssertNil(form.calculationResult, "party count '\(count)'")
        }
        for amount in ["", "0", "1000000000", "12345678901234"] {
            let form = MediationFeeViewModel(selectedYear: .year2026)
            form.selectedDisputeType = .rent
            form.amountText = amount
            form.formatAmountInput()
            form.calculate()
            XCTAssertNil(form.calculationResult, "amount '\(amount)'")
        }
    }

    // MARK: - Helpers

    /// Types like a user: one character at a time, formatted after each one as on the screen
    private func type(_ text: String, into form: MediationFeeViewModel) {
        for character in text {
            form.amountText.append(character)
            form.formatAmountInput()
        }
    }

    /// Fills in the form for every row and input of the table and compares the fee
    private func check(_ table: String, inputs: [Int], isMonetary: Bool = true,
                       fill: (MediationFeeViewModel, Int) -> Void) throws {
        let rows = table.split(separator: "\n").map { $0.split(separator: " ").map(String.init) }
        XCTAssertEqual(rows.count, 2 * DisputeType.allCases.count)

        for row in rows {
            let year = try XCTUnwrap(Int(row[0]).flatMap(TariffYear.init(rawValue:)))
            let disputeType = try XCTUnwrap(DisputeType(rawValue: row[1]))
            let expected = Array(row.dropFirst(2))
            XCTAssertEqual(expected.count, inputs.count)

            for (input, fee) in zip(inputs, expected) {
                let form = MediationFeeViewModel(selectedYear: year)
                form.isMonetary = isMonetary
                form.resetFormForModeChange()
                form.selectedDisputeType = disputeType
                fill(form, input)
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(year) \(disputeType.rawValue) \(input)"
                let result = try XCTUnwrap(form.calculationResult, place)
                let actual = String(format: "%.2f", result.amount) + (result.mediationFee.usedMinimumFee ? "m" : "")
                XCTAssertEqual(actual, fee, place)
            }
        }
    }
}
