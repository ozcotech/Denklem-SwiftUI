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
