//
//  AttorneyFeeFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the Attorney Fee form around the calculation: which question is asked, when the
/// Calculate button is ready, what is marked as missing, and that no old fee stays on the screen.
@available(iOS 26.0, *)
@MainActor
final class AttorneyFeeFormTests: XCTestCase {

    private func makeForm(_ type: AttorneyFeeDisputeType, _ status: AttorneyFeeAgreementStatus) -> AttorneyFeeViewModel {
        let form = AttorneyFeeViewModel(selectedYear: .year2026)
        form.selectedDisputeType = type
        form.selectedAgreementStatus = status
        return form
    }

    func testLastQuestion() {
        let cases: [(AttorneyFeeDisputeType, AttorneyFeeAgreementStatus, amount: Bool, court: Bool, isReady: Bool)] = [
            (.monetary, .agreed, true, false, false),
            (.monetary, .notAgreed, true, false, false),
            (.nonMonetary, .agreed, false, true, false),
            (.nonMonetary, .notAgreed, false, false, true)
        ]
        for (type, status, amount, court, isReady) in cases {
            let form = makeForm(type, status)
            XCTAssertEqual(form.showAmountInput, amount, "\(type) \(status)")
            XCTAssertEqual(form.showCourtTypePicker, court, "\(type) \(status)")
            XCTAssertEqual(form.isCalculateButtonEnabled, isReady, "\(type) \(status)")
            form.amountText = "100000"
            form.selectCourtType(.consumer)
            XCTAssertTrue(form.isCalculateButtonEnabled, "\(type) \(status)")
        }
        XCTAssertNotEqual(makeForm(.monetary, .agreed).amountLabel, makeForm(.monetary, .notAgreed).amountLabel,
                          "agreement amount or claim amount")
    }

    /// The orange marks: only after a tap on the gray button, and not on the next question
    func testMissingAnswersAreMarked() {
        let form = makeForm(.monetary, .agreed)
        XCTAssertFalse(form.isAmountMissing)
        form.markMissingAnswers()
        XCTAssertTrue(form.isAmountMissing)
        XCTAssertFalse(form.isCourtTypeMissing)
        form.amountText = "5"
        XCTAssertFalse(form.isAmountMissing)

        form.selectedDisputeType = .nonMonetary
        XCTAssertFalse(form.isCourtTypeMissing, "new question, no mark yet")
        form.markMissingAnswers()
        XCTAssertTrue(form.isCourtTypeMissing)
        XCTAssertFalse(form.isAmountMissing)
        form.selectCourtType(.civilPeace)
        XCTAssertFalse(form.isCourtTypeMissing)
    }

    /// Every change of an answer hides the fee: it would belong to the old answers
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, AttorneyFeeDisputeType, (AttorneyFeeViewModel) -> Void)] = [
            ("amount", .monetary, { $0.amountText = "250.000" }),
            ("court", .nonMonetary, { $0.selectCourtType(.consumer) }),
            ("subject", .monetary, { $0.selectedDisputeType = .nonMonetary }),
            ("agreement", .monetary, { $0.selectedAgreementStatus = .notAgreed }),
            ("year", .monetary, { $0.selectedYear = .year2025 })
        ]
        for (name, type, change) in changes {
            let form = makeForm(type, .agreed)
            form.amountText = "200000"
            form.formatAmountInput()
            form.selectCourtType(.civilPeace)
            form.calculate()
            XCTAssertNotNil(form.calculationResult, name)
            form.showResult = true
            change(form)
            XCTAssertNil(form.calculationResult, name)
            XCTAssertFalse(form.showResult, name)
        }
    }

    /// The names in the row must be there and different from each other in every language
    func testCourtShortNames() {
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let names = AttorneyFeeConstants.CourtType.allCases.map(\.shortName)
            XCTAssertEqual(Set(names).count, names.count, "\(language)")
            XCTAssertFalse(names.contains { $0.isEmpty || $0.hasPrefix("court_type") }, "\(language): \(names)")
        }
    }
}
