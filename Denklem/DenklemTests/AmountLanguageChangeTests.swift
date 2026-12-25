//
//  AmountLanguageChangeTests.swift
//  DenklemTests
//
//  Created by ozkan on 25.12.2026.
//

import XCTest
@testable import Denklem

/// An amount that is already typed must keep its value when the app language changes.
/// Before the fix "600.000" typed in Turkish was read as 600 after switching to English:
/// a fee of 9.000 instead of 36.000.
@available(iOS 26.0, *)
@MainActor
final class AmountLanguageChangeTests: XCTestCase {

    private var languageBefore: SupportedLanguage?

    override func setUp() async throws {
        languageBefore = LocaleManager.shared.currentLanguage
    }

    override func tearDown() async throws {
        if let languageBefore {
            LocaleManager.shared.setLanguage(languageBefore)
        }
    }

    // MARK: - Screens

    func testMediationFee() {
        check { amount in
            let form = MediationFeeViewModel(selectedYear: .year2026)
            form.selectedDisputeType = .rent
            form.amountText = amount
            return (text: { form.amountText }, fee: { form.calculate(); return form.calculationResult?.amount })
        }
    }

    func testAttorneyFee() {
        check { amount in
            let form = AttorneyFeeViewModel(selectedYear: .year2026)
            form.amountText = amount
            return (text: { form.amountText }, fee: { form.calculate(); return form.calculationResult?.fee })
        }
    }

    func testConsumerDispute() {
        check { amount in
            let form = ConsumerDisputeViewModel(selectedYear: .year2026)
            form.amountText = amount
            return (text: { form.amountText }, fee: { form.calculate(); return form.calculationResult?.totalFee })
        }
    }

    func testSMM() {
        check { amount in
            let form = SMMCalculationViewModel()
            form.amountText = amount
            return (text: { form.amountText },
                    fee: { form.calculate(); return form.calculationResult?.realPersonResult.netFee })
        }
    }

    func testTenancy() {
        for isFirstField in [true, false] {
            check { amount in
                let form = TenancySelectionViewModel(selectedYear: .year2026)
                form.isEvictionSelected = isFirstField
                form.isDeterminationSelected = !isFirstField
                if isFirstField { form.evictionAmountText = amount } else { form.determinationAmountText = amount }
                return (text: { isFirstField ? form.evictionAmountText : form.determinationAmountText },
                        fee: { form.calculate(); return form.mediationCalculationResult?.totalFee })
            }
        }
    }

    func testReinstatement() {
        check { amount in
            let form = ReinstatementViewModel(selectedYear: .year2026)
            form.selectedAgreementStatus = .agreed
            form.compensationText = amount
            form.idleWageText = amount
            form.otherRightsText = amount
            return (text: {
                        XCTAssertEqual(form.compensationText, form.idleWageText)
                        XCTAssertEqual(form.compensationText, form.otherRightsText)
                        return form.compensationText
                    },
                    fee: { form.calculate(); return form.calculationResult?.totalFee })
        }
    }

    /// Several changes one after the other, an empty field and a half typed amount
    func testConversion() {
        LocaleManager.shared.setLanguage(.turkish)
        let form = MediationFeeViewModel(selectedYear: .year2026)
        form.amountText = "15.008.500,5"
        for (language, text) in [(SupportedLanguage.english, "15,008,500.5"), (.swedish, "15\u{a0}008\u{a0}500,5"),
                                 (.turkish, "15.008.500,5")] {
            LocaleManager.shared.setLanguage(language)
            XCTAssertEqual(form.amountText, text, "\(language)")
        }
        form.amountText = "600.000,"
        LocaleManager.shared.setLanguage(.english)
        XCTAssertEqual(form.amountText, "600,000.")
        form.amountText = ""
        LocaleManager.shared.setLanguage(.turkish)
        XCTAssertEqual(form.amountText, "")
    }

    // MARK: - Helper

    private typealias Form = (text: () -> String, fee: () -> Double?)

    /// Types two amounts in every language, switches to every other one and compares text and fee
    private func check(_ makeForm: (String) -> Form, file: StaticString = #filePath, line: UInt = #line) {
        let formats: [(SupportedLanguage, [String])] = [
            (.turkish, ["600.000", "1.560.000,75"]),
            (.english, ["600,000", "1,560,000.75"]),
            (.swedish, ["600\u{a0}000", "1\u{a0}560\u{a0}000,75"])
        ]
        for (from, typed) in formats {
            for (to, expected) in formats where to != from {
                for (amount, shown) in zip(typed, expected) {
                    LocaleManager.shared.setLanguage(from)
                    let form = makeForm(amount)
                    let fee = form.fee()
                    XCTAssertNotNil(fee, "\(from) \(amount)", file: file, line: line)

                    LocaleManager.shared.setLanguage(to)
                    XCTAssertEqual(form.text(), shown, "\(from) → \(to)", file: file, line: line)
                    XCTAssertEqual(form.fee(), fee, "\(from) → \(to), \(amount)", file: file, line: line)
                }
            }
        }
    }
}
