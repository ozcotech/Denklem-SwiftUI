//
//  ConsumerDisputeFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the Consumer form around the calculation: when the Calculate button is ready,
/// what is marked as missing, and that no old fee stays on the screen.
@available(iOS 26.0, *)
@MainActor
final class ConsumerDisputeFormTests: XCTestCase {

    private func makeForm(_ amount: String = "") -> ConsumerDisputeViewModel {
        let form = ConsumerDisputeViewModel(selectedYear: .year2026)
        form.amountText = amount
        return form
    }

    /// Unless agreed otherwise the parties share the fee equally, so the form starts with that answer
    func testStartsWithEqualShares() {
        XCTAssertEqual(makeForm().paymentResponsibility, .equal)
    }

    func testCalculateButton() {
        for (amount, isReady) in [("", false), ("0", false), ("0,00", false), ("0,01", true), ("1", true), ("100.000", true)] {
            XCTAssertEqual(makeForm(amount.localizedForTheApp).canCalculate, isReady, "'\(amount)'")
        }
    }

    /// The orange mark comes with a tap on the gray button and goes with a usable amount
    func testMissingAmountIsMarked() {
        let form = makeForm()
        XCTAssertFalse(form.isAmountMissing)
        form.markMissingAnswers()
        XCTAssertTrue(form.isAmountMissing)
        form.paymentResponsibility = .seller
        XCTAssertTrue(form.isAmountMissing)
        form.amountText = "5"
        XCTAssertFalse(form.isAmountMissing)
        form.amountText = ""
        XCTAssertTrue(form.isAmountMissing)
        form.amountText = "0"
        XCTAssertTrue(form.isAmountMissing)
    }

    /// Another amount hides the fee: it would belong to the old one
    func testChangedAmountHidesTheFee() {
        let form = makeForm("400")
        form.calculate()
        XCTAssertNotNil(form.calculationResult)
        form.showResults = true
        form.amountText = "5"
        XCTAssertNil(form.calculationResult)
        XCTAssertFalse(form.showResults)
    }

    func testYearUpdatesTheFee() throws {
        let form = makeForm("400000")
        form.calculate()
        for (year, fee, ministry) in [(TariffYear.year2025, 23_000.0, 1_570.0), (.year2026, 24_000, 2_000)] {
            form.selectedYear = year
            let result = try XCTUnwrap(form.calculationResult)
            XCTAssertEqual(result.tariffYear, year)
            XCTAssertEqual(result.totalFee, fee)
            XCTAssertEqual(result.governmentPayment, ministry)
        }
    }

    /// The fee does not depend on who pays: it stays on the screen and the details follow the new answer
    func testOtherPayerKeepsTheFee() throws {
        func amounts(_ result: ConsumerDisputeResult) -> [Double] {
            [result.totalFee] + [result.interpretationA, result.interpretationB].flatMap {
                [$0.consumerPays, $0.sellerPays, $0.governmentPays, $0.mediatorReceives]
            }
        }
        for amount in ["400", "400000", "5000000"] {
            let form = makeForm(amount)
            form.calculate()
            let fee = try XCTUnwrap(form.calculationResult).totalFee
            for payer in [PaymentResponsibility.consumer, .seller, .equal, .seller, .consumer, .equal] {
                form.paymentResponsibility = payer
                let result = try XCTUnwrap(form.calculationResult, "\(amount) \(payer)")
                XCTAssertEqual(result.paymentResponsibility, payer)
                XCTAssertEqual(result.totalFee, fee)

                let freshForm = makeForm(amount)
                freshForm.paymentResponsibility = payer
                freshForm.calculate()
                XCTAssertEqual(amounts(result), amounts(try XCTUnwrap(freshForm.calculationResult)), "\(amount) \(payer)")
            }
        }
    }

    /// Without a fee on the screen the answer alone shows none, also not after another amount
    func testOtherPayerAloneShowsNoFee() {
        let form = makeForm("400")
        form.paymentResponsibility = .seller
        XCTAssertNil(form.calculationResult)
        form.calculate()
        form.amountText = "500"
        form.paymentResponsibility = .consumer
        XCTAssertNil(form.calculationResult)
        XCTAssertNil(form.errorMessage)
    }

    /// The seller pays the whole fee: no share of the Ministry in the shared text
    func testSharedTextNamesTheMinistryOnlyWhenItPays() throws {
        let line = "\(LocalizationKeys.ConsumerDispute.rowGovernmentPayment.localized):"
        for (payer, isNamed) in [(PaymentResponsibility.consumer, true), (.equal, true), (.seller, false)] {
            let form = makeForm("400000")
            form.paymentResponsibility = payer
            form.calculate()
            let text = ConsumerDisputeResultSheet(result: try XCTUnwrap(form.calculationResult)).shareText
            XCTAssertEqual(text.contains(line), isNamed, "\(payer): \(text)")
        }
    }

    /// The shared text explains each result with its amounts and its source; two results and the reason
    /// for them only when the consumer pays. Amounts by hand: fee 9.000 (minimum), Ministry 2.000, half 4.500.
    func testSharedTextExplainsTheResults() throws {
        typealias Keys = LocalizationKeys.ConsumerDispute
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }

        let all = [LocalizationKeys.Result.twoViewsTitle, Keys.viewsNote, Keys.fullText, Keys.fullSource,
                   Keys.partialText, Keys.partialSource, Keys.equalText, Keys.sellerText]
        let cases: [(PaymentResponsibility, keys: [String], amounts: [Double])] = [
            (.consumer, [LocalizationKeys.Result.twoViewsTitle, Keys.viewsNote, Keys.fullText, Keys.fullSource,
                         Keys.partialText, Keys.partialSource], [2_000, 7_000, 9_000, 2_000, 4_500, 6_500]),
            (.equal, [Keys.equalText, Keys.partialSource], [2_000, 0, 4_500, 6_500]),
            (.seller, [Keys.sellerText], [0, 0, 9_000, 9_000])
        ]
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            for (payer, keys, amounts) in cases {
                let form = makeForm("14000")
                form.paymentResponsibility = payer
                form.calculate()
                let result = try XCTUnwrap(form.calculationResult)
                XCTAssertEqual(result.hasTwoViews, payer == .consumer)
                let text = ConsumerDisputeResultSheet(result: result).shareText
                XCTAssertEqual(all.filter { text.contains($0.localized) }, all.filter(keys.contains), "\(language) \(payer): \(text)")
                XCTAssertFalse(text.contains("consumer_dispute"), text)

                // The amounts stand in this order between the fee and the calculation information
                let results = try XCTUnwrap(text.components(separatedBy: "\(LocalizationKeys.Result.calculationInfo.localized):").first)
                let shown = results.split(separator: "\n").dropFirst(2).filter { $0.contains("₺") }
                XCTAssertEqual(shown.count, amounts.count, results)
                for (line, amount) in zip(shown, amounts) {
                    XCTAssertTrue(line.hasSuffix(": " + LocalizationHelper.formatCurrency(amount)), "\(line), not \(amount)")
                }
            }
        }
    }

    /// The same answer chosen again is no change
    func testSameAnswerKeepsTheFee() {
        let form = makeForm("400")
        form.calculate()
        form.paymentResponsibility = .equal
        form.selectedYear = .year2026
        XCTAssertNotNil(form.calculationResult)
    }
}

private extension String {
    /// "100.000" and "0,01" in the number format of the current app language
    @MainActor var localizedForTheApp: String {
        AmountFormatter.convert(self, from: Locale(identifier: "tr_TR"), to: LocaleManager.shared.currentLocale)
    }
}
