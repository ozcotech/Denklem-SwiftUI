//
//  ReinstatementFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the Reinstatement form around the calculation: when the Calculate button is ready,
/// what is marked as missing, and that no old fee stays on the screen.
@available(iOS 26.0, *)
@MainActor
final class ReinstatementFormTests: XCTestCase {

    private func makeForm(compensation: String = "", idleWage: String = "", otherRights: String = "") -> ReinstatementViewModel {
        let form = ReinstatementViewModel(selectedYear: .year2026)
        form.compensationText = compensation
        form.idleWageText = idleWage
        form.otherRightsText = otherRights
        return form
    }

    func testCalculateButton() {
        XCTAssertEqual(makeForm().selectedAgreementStatus, .agreed)
        XCTAssertFalse(makeForm().isCalculateButtonEnabled)
        XCTAssertFalse(makeForm(compensation: "100.000").isCalculateButtonEnabled)
        XCTAssertFalse(makeForm(compensation: "100.000", otherRights: "5.000").isCalculateButtonEnabled)
        XCTAssertFalse(makeForm(compensation: "100.000", idleWage: "0").isCalculateButtonEnabled)
        XCTAssertTrue(makeForm(compensation: "100.000", idleWage: "50.000").isCalculateButtonEnabled)

        let form = makeForm()
        form.selectedAgreementStatus = .notAgreed
        XCTAssertEqual(form.partyCountText, "2")
        for (count, isReady) in [("2", true), ("1000", true), ("", false), ("1", false), ("1001", false)] {
            form.partyCountText = count
            XCTAssertEqual(form.isCalculateButtonEnabled, isReady, "'\(count)' parties")
        }
    }

    /// The orange marks: with the first amount, or after a tap on the gray button. The other rights
    /// are optional and have no mark.
    func testMissingAnswersAreMarked() {
        func marks(_ form: ReinstatementViewModel) -> [Bool] { [form.isCompensationMissing, form.isIdleWageMissing] }

        XCTAssertEqual(marks(makeForm()), [false, false])
        XCTAssertEqual(marks(makeForm(compensation: "5")), [false, true])
        XCTAssertEqual(marks(makeForm(idleWage: "5")), [true, false])
        XCTAssertEqual(marks(makeForm(otherRights: "5")), [true, true])
        XCTAssertEqual(marks(makeForm(compensation: "5", idleWage: "5")), [false, false])

        let form = makeForm()
        form.markMissingAnswers()
        XCTAssertEqual(marks(form), [true, true])
        form.selectedAgreementStatus = .notAgreed
        XCTAssertEqual(marks(form), [false, false])
        form.selectedAgreementStatus = .agreed
        XCTAssertEqual(marks(form), [false, false], "asked again, no mark yet")
    }

    /// Every change of an answer hides the fee: it would belong to the old answers
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, (ReinstatementViewModel) -> Void)] = [
            ("compensation", { $0.compensationText = "200.000" }),
            ("idle wage", { $0.idleWageText = "200.000" }),
            ("other rights", { $0.otherRightsText = "200.000" }),
            ("agreement", { $0.selectedAgreementStatus = .notAgreed }),
            ("year", { $0.selectedYear = .year2025 })
        ]
        for (name, change) in changes {
            let form = makeForm(compensation: "100.000", idleWage: "50.000")
            form.calculate()
            XCTAssertNotNil(form.calculationResult, name)
            form.showResult = true
            change(form)
            XCTAssertNil(form.calculationResult, name)
            XCTAssertFalse(form.showResult, name)
        }
    }
}
