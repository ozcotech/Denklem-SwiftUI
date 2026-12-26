//
//  SMMFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the SMM form around the calculation: the two choices, the missing mark, and that the
/// result on the screen always belongs to the answers above it.
@available(iOS 26.0, *)
@MainActor
final class SMMFormTests: XCTestCase {

    private func makeForm(_ amount: String = "", _ type: SMMCalculationType = .vatIncludedWithholdingIncluded) -> SMMCalculationViewModel {
        let form = SMMCalculationViewModel()
        form.selectedCalculationType = type
        form.amountText = amount
        return form
    }

    /// VAT and withholding are chosen one by one and give one of the four calculation types
    func testTwoChoicesGiveTheCalculationType() {
        let form = makeForm()
        XCTAssertTrue(form.isVATIncluded && form.isWithholdingIncluded)
        form.isWithholdingIncluded = false
        XCTAssertEqual(form.selectedCalculationType, .vatIncludedWithholdingExcluded)
        form.isVATIncluded = false
        XCTAssertEqual(form.selectedCalculationType, .vatExcludedWithholdingExcluded)
        form.isWithholdingIncluded = true
        XCTAssertEqual(form.selectedCalculationType, .vatExcludedWithholdingIncluded)
        form.isVATIncluded = true
        XCTAssertEqual(form.selectedCalculationType, .vatIncludedWithholdingIncluded)
        for type in SMMCalculationType.allCases {
            form.selectedCalculationType = type
            XCTAssertEqual(form.isVATIncluded, type.rawValue.contains("vat_included"), type.rawValue)
            XCTAssertEqual(form.isWithholdingIncluded, type.rawValue.contains("withholding_included"), type.rawValue)
        }
    }

    func testMissingAmountIsMarked() {
        let form = makeForm()
        XCTAssertFalse(form.isCalculateButtonEnabled || form.isAmountMissing)
        form.markMissingAnswers()
        XCTAssertTrue(form.isAmountMissing)
        form.amountText = "5"
        XCTAssertTrue(form.isCalculateButtonEnabled)
        XCTAssertFalse(form.isAmountMissing)
    }

    /// The choices update the result on the screen: always the amounts of a new form
    func testChoicesUpdateTheResult() throws {
        let form = makeForm("4520")
        form.calculate()
        XCTAssertFalse(form.showResult, "the details open with a tap on the result")
        for type in SMMCalculationType.allCases + SMMCalculationType.allCases.reversed() {
            form.selectedCalculationType = type
            let newForm = makeForm("4520", type)
            XCTAssertNil(newForm.calculationResult)
            newForm.calculate()
            XCTAssertEqual(form.inlineFees.map(\.amount), newForm.inlineFees.map(\.amount), type.rawValue)
            XCTAssertEqual(try XCTUnwrap(form.calculationResult).input.calculationType, type)
        }
    }

    func testAnotherAmountHidesTheResult() {
        let form = makeForm("4520")
        form.calculate()
        form.showResult = true
        form.amountText = "452"
        XCTAssertNil(form.calculationResult)
        XCTAssertFalse(form.showResult)
        XCTAssertTrue(form.inlineFees.isEmpty)
        // Without a result on the screen a choice shows none
        form.isVATIncluded = false
        XCTAssertNil(form.calculationResult)
    }

    /// Two amounts to collect with different titles, in every language
    func testResultCardNamesBothPersons() {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let form = makeForm("4520")
            form.calculate()
            XCTAssertEqual(form.inlineFees.map { ($0.amount * 100).rounded() / 100 }, [4_520, 3_766.67], "\(language)")
            XCTAssertEqual(Set(form.inlineFees.map(\.title)).count, 2, "\(language)")
            XCTAssertFalse(form.inlineFees.contains { $0.title.contains("smm_") }, "\(language)")
        }
    }

    // MARK: - Net Fee as Written

    /// The rows of the receipt add up as written: gross - withholding = net, never more than 1 kurus from the calculation
    func testWrittenNetFeeFitsTheRowsAboveIt() throws {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        LocaleManager.shared.setLanguage(.turkish)

        /// "₺3.013,34" -> 301334
        func kurus(_ text: String) throws -> Int { try XCTUnwrap(Int(text.filter(\.isNumber)), text) }

        let amounts: [Double] = (1...600).map(Double.init) + [4_520, 9_000, 13_000, 99.99, 123_456.78, 7_777_777.77, 999_999_999]
        for type in SMMCalculationType.allCases {
            for amount in amounts {
                let result = SMMCalculator.calculateSMM(input: SMMCalculationInput(amount: amount, calculationType: type))
                for person in [result.realPersonResult, result.legalPersonResult] {
                    let label = "\(amount) \(type.rawValue) \(person.personType.rawValue)"
                    let net = try kurus(person.receiptNetFee)
                    XCTAssertEqual(net, try kurus(person.formattedBrutFee) - kurus(person.formattedStopaj), label)
                    XCTAssertLessThanOrEqual(abs(net - (try kurus(person.formattedNetFee))), 1, label)
                }
            }
        }
    }

    /// Amounts of a real printed receipt: 4,520 with VAT and withholding included, legal person
    func testAmountsOfARealReceipt() {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        LocaleManager.shared.setLanguage(.turkish)

        let person = SMMCalculator.calculateSMM(
            input: SMMCalculationInput(amount: 4_520, calculationType: .vatIncludedWithholdingIncluded)
        ).legalPersonResult
        XCTAssertEqual(
            [person.formattedBrutFee, person.formattedKdv, person.formattedStopaj, person.receiptNetFee, person.formattedTahsilEdilecekTutar],
            ["₺3.766,67", "₺753,33", "₺753,33", "₺3.013,34", "₺3.766,67"]
        )
    }
}
