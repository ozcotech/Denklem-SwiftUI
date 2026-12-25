//
//  MediationFeeFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 25.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the Mediation Fee form around the calculation: when the Calculate button is ready,
/// what the party count accepts, and that no old fee stays on the screen.
@available(iOS 26.0, *)
@MainActor
final class MediationFeeFormTests: XCTestCase {

    private func makeForm(_ agreement: AgreementSelectionType) -> MediationFeeViewModel {
        let form = MediationFeeViewModel(selectedYear: .year2026)
        form.selectedAgreement = agreement
        form.selectedDisputeType = .rent
        return form
    }

    func testPartyCountStartsAtTheLegalMinimum() {
        let form = MediationFeeViewModel(selectedYear: .year2026)
        XCTAssertEqual(form.partyCountText, "2")
        form.partyCountText = "7"
        form.isMonetary = false
        form.resetFormForModeChange()
        XCTAssertEqual(form.partyCountText, "2")
    }

    func testPartyCountInput() {
        let form = makeForm(.notAgreed)
        for (typed, shown, isReady) in [("0", "", false), ("007", "7", true), ("1", "1", false), ("2", "2", true),
                                        ("12", "12", true), ("1000", "1000", true), ("1001", "1001", false),
                                        ("5a", "5", true), ("", "", false)] {
            form.partyCountText = typed
            form.formatPartyCountInput()
            XCTAssertEqual(form.partyCountText, shown, typed)
            XCTAssertEqual(form.isCalculateButtonEnabled, isReady, typed)
        }
    }

    func testCalculateNeedsEveryAnswer() {
        let form = MediationFeeViewModel(selectedYear: .year2026)
        XCTAssertFalse(form.isCalculateButtonEnabled)
        form.amountText = "100000"
        XCTAssertFalse(form.isCalculateButtonEnabled, "dispute type is missing")
        form.selectedDisputeType = .rent
        XCTAssertTrue(form.isCalculateButtonEnabled)
        form.amountText = ""
        XCTAssertFalse(form.isCalculateButtonEnabled, "amount is missing")
    }

    /// The orange marks: none on an untouched form, then only at questions without an answer
    func testMissingAnswersAreMarked() {
        let form = MediationFeeViewModel(selectedYear: .year2026)
        func check(type: Bool, amount: Bool, _ step: String, line: UInt = #line) {
            XCTAssertEqual(form.isDisputeTypeMissing, type, "type: \(step)", line: line)
            XCTAssertEqual(form.isAmountMissing, amount, "amount: \(step)", line: line)
        }
        check(type: false, amount: false, "untouched")
        form.amountText = "5"
        check(type: true, amount: false, "amount typed, type skipped")
        form.amountText = ""
        check(type: false, amount: false, "amount deleted")
        form.markMissingAnswers()
        check(type: true, amount: true, "gray button tapped")
        form.selectedDisputeType = .rent
        check(type: false, amount: true, "type chosen")
        form.amountText = "5"
        check(type: false, amount: false, "all answered")
        XCTAssertTrue(form.isCalculateButtonEnabled)

        form.isMonetary = false
        form.resetFormForModeChange()
        check(type: false, amount: false, "new form")
        form.markMissingAnswers()
        check(type: true, amount: false, "non-monetary agreement has no amount")

        form.resetFormForModeChange()
        form.selectedAgreement = .notAgreed
        check(type: false, amount: false, "party count untouched")
        form.partyCountText = "3"
        check(type: true, amount: false, "party count changed, type skipped")
        form.selectedDisputeType = .rent
        check(type: false, amount: false, "all answered")
    }

    /// The names in the menu must be there and different from each other in every language
    func testShortNames() {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let names = DisputeType.allCases.map(\.shortName)
            XCTAssertEqual(Set(names).count, DisputeType.allCases.count, "\(language)")
            XCTAssertFalse(names.contains { $0.isEmpty || $0.hasPrefix("dispute_type") }, "\(language): \(names)")
        }
    }

    /// Every change of an answer hides the fee: it would belong to the old answers
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, AgreementSelectionType, (MediationFeeViewModel) -> Void)] = [
            ("amount", .agreed, { $0.amountText = "250.000" }),
            ("party count", .notAgreed, { $0.partyCountText = "3" }),
            ("dispute type", .agreed, { $0.selectedDisputeType = .family }),
            ("agreement", .agreed, { $0.selectedAgreement = .notAgreed }),
            ("year", .agreed, { $0.selectedYear = .year2025 })
        ]
        for (name, agreement, change) in changes {
            let form = makeForm(agreement)
            form.amountText = "200000"
            form.formatAmountInput()
            form.calculate()
            XCTAssertNotNil(form.calculationResult, name)
            form.showResult = true
            change(form)
            XCTAssertNil(form.calculationResult, name)
            XCTAssertFalse(form.showResult, name)
        }
    }
}
