//
//  ConsumerDisputeFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks what the Consumer screen calculates, from the typed text to the fee and to who pays it.
///
/// The expected values come from a separate calculation from the two official tariffs and were
/// confirmed with the code at 9f4e079, before the redesign of the form (2026-12-26). A redesign must
/// never change them: when a test here fails, the screen is wrong, not the table.
@available(iOS 26.0, *)
@MainActor
final class ConsumerDisputeFormLockTests: XCTestCase {

    // MARK: - Expected Values

    // Settlement amount, then the fee in 2025 and 2026. "m": the minimum fee was applied.
    // The amounts are at and just above every border of the two tariffs.
    private static let years: [TariffYear] = [.year2025, .year2026]

    private static let fees = """
        1 6000.00m 9000.00m
        1_000 6000.00m 9000.00m
        50_000 6000.00m 9000.00m
        99_999 6000.00m 9000.00m
        100_000 6000.00 9000.00m
        100_001 6000.06 9000.00m
        149_999 8999.94 9000.00m
        150_000 9000.00 9000.00
        150_001 9000.06 9000.06
        250_000 15000.00 15000.00
        300_000 18000.00 18000.00
        300_001 18000.05 18000.06
        400_000 23000.00 24000.00
        600_000 33000.00 36000.00
        600_001 33000.05 36000.05
        780_000 42000.00 45000.00
        780_001 42000.04 45000.05
        1_000_000 50800.00 56000.00
        1_560_000 73200.00 84000.00
        1_560_001 73200.03 84000.04
        3_120_000 120000.00 146400.00
        3_120_001 120000.02 146400.03
        5_000_000 157600.00 202800.00
        6_240_000 182400.00 240000.00
        6_240_001 182400.02 240000.02
        7_800_000 213600.00 271200.00
        7_800_002 213600.03 271200.04
        10_000_000 246600.00 315200.00
        14_040_000 307200.00 396000.00
        14_040_001 307200.01 396000.02
        15_600_000 322800.00 427200.00
        15_600_002 322800.02 427200.03
        26_520_000 432000.00 591000.00
        26_520_002 432000.01 591000.03
        28_080_000 439800.00 614400.00
        28_080_002 439800.01 614400.02
        40_000_000 499400.00 733600.00
        53_040_000 564600.00 864000.00
        53_040_002 564600.01 864000.01
        999_999_998 5299399.99 5598799.99
        """

    // Settlement amount, year, who pays the fee, then two outcomes with four amounts each:
    // consumer, seller, Ministry, mediator receives. First the full fee, then the partial fee.
    private static let shares = """
        1 2025 consumer 4430.00 0.00 1570.00 6000.00 3000.00 0.00 1570.00 4570.00
        1 2025 equal 1430.00 3000.00 1570.00 6000.00 0.00 3000.00 1570.00 4570.00
        1 2025 seller 0.00 6000.00 0.00 6000.00 0.00 6000.00 0.00 6000.00
        1 2026 consumer 7000.00 0.00 2000.00 9000.00 4500.00 0.00 2000.00 6500.00
        1 2026 equal 2500.00 4500.00 2000.00 9000.00 0.00 4500.00 2000.00 6500.00
        1 2026 seller 0.00 9000.00 0.00 9000.00 0.00 9000.00 0.00 9000.00
        150_000 2025 consumer 7430.00 0.00 1570.00 9000.00 4500.00 0.00 1570.00 6070.00
        150_000 2025 equal 2930.00 4500.00 1570.00 9000.00 0.00 4500.00 1570.00 6070.00
        150_000 2025 seller 0.00 9000.00 0.00 9000.00 0.00 9000.00 0.00 9000.00
        150_000 2026 consumer 7000.00 0.00 2000.00 9000.00 4500.00 0.00 2000.00 6500.00
        150_000 2026 equal 2500.00 4500.00 2000.00 9000.00 0.00 4500.00 2000.00 6500.00
        150_000 2026 seller 0.00 9000.00 0.00 9000.00 0.00 9000.00 0.00 9000.00
        400_000 2025 consumer 21430.00 0.00 1570.00 23000.00 11500.00 0.00 1570.00 13070.00
        400_000 2025 equal 9930.00 11500.00 1570.00 23000.00 0.00 11500.00 1570.00 13070.00
        400_000 2025 seller 0.00 23000.00 0.00 23000.00 0.00 23000.00 0.00 23000.00
        400_000 2026 consumer 22000.00 0.00 2000.00 24000.00 12000.00 0.00 2000.00 14000.00
        400_000 2026 equal 10000.00 12000.00 2000.00 24000.00 0.00 12000.00 2000.00 14000.00
        400_000 2026 seller 0.00 24000.00 0.00 24000.00 0.00 24000.00 0.00 24000.00
        1_000_000 2025 consumer 49230.00 0.00 1570.00 50800.00 25400.00 0.00 1570.00 26970.00
        1_000_000 2025 equal 23830.00 25400.00 1570.00 50800.00 0.00 25400.00 1570.00 26970.00
        1_000_000 2025 seller 0.00 50800.00 0.00 50800.00 0.00 50800.00 0.00 50800.00
        1_000_000 2026 consumer 54000.00 0.00 2000.00 56000.00 28000.00 0.00 2000.00 30000.00
        1_000_000 2026 equal 26000.00 28000.00 2000.00 56000.00 0.00 28000.00 2000.00 30000.00
        1_000_000 2026 seller 0.00 56000.00 0.00 56000.00 0.00 56000.00 0.00 56000.00
        15_600_000 2025 consumer 321230.00 0.00 1570.00 322800.00 161400.00 0.00 1570.00 162970.00
        15_600_000 2025 equal 159830.00 161400.00 1570.00 322800.00 0.00 161400.00 1570.00 162970.00
        15_600_000 2025 seller 0.00 322800.00 0.00 322800.00 0.00 322800.00 0.00 322800.00
        15_600_000 2026 consumer 425200.00 0.00 2000.00 427200.00 213600.00 0.00 2000.00 215600.00
        15_600_000 2026 equal 211600.00 213600.00 2000.00 427200.00 0.00 213600.00 2000.00 215600.00
        15_600_000 2026 seller 0.00 427200.00 0.00 427200.00 0.00 427200.00 0.00 427200.00
        100_000_000 2025 consumer 797830.00 0.00 1570.00 799400.00 399700.00 0.00 1570.00 401270.00
        100_000_000 2025 equal 398130.00 399700.00 1570.00 799400.00 0.00 399700.00 1570.00 401270.00
        100_000_000 2025 seller 0.00 799400.00 0.00 799400.00 0.00 799400.00 0.00 799400.00
        100_000_000 2026 consumer 1096800.00 0.00 2000.00 1098800.00 549400.00 0.00 2000.00 551400.00
        100_000_000 2026 equal 547400.00 549400.00 2000.00 1098800.00 0.00 549400.00 2000.00 551400.00
        100_000_000 2026 seller 0.00 1098800.00 0.00 1098800.00 0.00 1098800.00 0.00 1098800.00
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

    func testFees() throws {
        for row in Self.rows(Self.fees) {
            for (year, fee) in zip(Self.years, row.dropFirst()) {
                for payer in PaymentResponsibility.allCases {
                    let place = "\(year.rawValue) \(payer) \(row)"
                    let form = makeForm(row[0], year, payer)
                    XCTAssertTrue(form.canCalculate, place)
                    form.calculate()

                    let result = try XCTUnwrap(form.calculationResult, place)
                    XCTAssertNil(form.errorMessage, place)
                    XCTAssertEqual(money(result.totalFee) + (result.usedMinimumFee ? "m" : ""), fee, place)
                    XCTAssertEqual(result.agreementAmount, Double(row[0]), place)
                    XCTAssertEqual(result.tariffYear, year, place)
                    XCTAssertEqual(result.paymentResponsibility, payer, place)

                    // The steps of the details card add up to the fee
                    XCTAssertEqual(result.bracketSteps.reduce(0) { $0 + $1.calculatedFee }, result.bracketTotal, accuracy: 0.001, place)
                    XCTAssertEqual(max(result.bracketTotal, result.minimumFee), result.totalFee, accuracy: 0.001, place)
                }
            }
        }
    }

    func testWhoPaysWhat() throws {
        for row in Self.rows(Self.shares) {
            let year = try XCTUnwrap(Self.years.first { "\($0.rawValue)" == row[1] })
            let payer = try XCTUnwrap(PaymentResponsibility(rawValue: row[2]))
            let form = makeForm(row[0], year, payer)
            form.calculate()

            let result = try XCTUnwrap(form.calculationResult, "\(row)")
            func amounts(_ outcome: InterpretationResult) -> [String] {
                [outcome.consumerPays, outcome.sellerPays, outcome.governmentPays, outcome.mediatorReceives].map(money)
            }
            // Interpretation B is shown as the full fee, interpretation A as the partial one
            XCTAssertEqual(amounts(result.interpretationB) + amounts(result.interpretationA), Array(row.dropFirst(3)), "\(row)")
            XCTAssertEqual(money(result.governmentPayment), year == .year2025 ? "1570.00" : "2000.00")
        }
    }

    /// One form answers again and again: the last answers count, nothing stays from the ones before
    func testSwitchingOnOneForm() {
        let form = makeForm("400000", .year2026, .consumer)
        func outcome() -> [Double] {
            form.calculate()
            guard let result = form.calculationResult else { return [] }
            return [result.totalFee, result.interpretationB.consumerPays, result.interpretationA.mediatorReceives]
        }
        XCTAssertEqual(outcome(), [24_000, 22_000, 14_000])
        form.paymentResponsibility = .equal
        XCTAssertEqual(outcome(), [24_000, 10_000, 14_000])
        form.selectedYear = .year2025
        XCTAssertEqual(outcome(), [23_000, 9_930, 13_070])
        form.paymentResponsibility = .seller
        XCTAssertEqual(outcome(), [23_000, 0, 23_000])
        form.amountText = ""
        type("1000000", into: form)
        XCTAssertEqual(outcome(), [50_800, 0, 50_800])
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
            let form = makeForm(typed, .year2026, .equal)
            XCTAssertEqual(form.amountText, shown, "\(language)")
            form.calculate()
            XCTAssertEqual(form.calculationResult.map { money($0.totalFee) }, "415370.01", "\(language)")
        }
    }

    /// Inputs that must never lead to a fee
    func testRejectedInputs() {
        for text in ["", "0", "0,00"] {
            let form = makeForm(text, .year2026, .consumer)
            XCTAssertFalse(form.canCalculate, "'\(text)'")
            form.calculate()
            XCTAssertNil(form.calculationResult, "'\(text)'")
            XCTAssertNotNil(form.errorMessage, "'\(text)'")
        }
    }

    // MARK: - Helpers

    private static func rows(_ table: String) -> [[String]] {
        table.split(separator: "\n").map { row in
            row.split(separator: " ").map { $0.replacingOccurrences(of: "_", with: "") }
        }
    }

    private func money(_ amount: Double) -> String {
        String(format: "%.2f", amount)
    }

    private func makeForm(_ amount: String, _ year: TariffYear, _ payer: PaymentResponsibility) -> ConsumerDisputeViewModel {
        let form = ConsumerDisputeViewModel(selectedYear: year)
        form.paymentResponsibility = payer
        type(amount, into: form)
        return form
    }

    /// Types like a user: one character at a time, formatted after each one as on the screen
    private func type(_ text: String, into form: ConsumerDisputeViewModel) {
        for character in text {
            let previous = form.amountText
            form.amountText = previous + String(character)
            form.formatAmountInput(previous: previous)
        }
    }
}
