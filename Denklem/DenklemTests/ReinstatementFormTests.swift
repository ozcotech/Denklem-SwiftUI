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

    /// Typed amounts and answers that bring other questions hide the fee
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, (ReinstatementViewModel) -> Void)] = [
            ("compensation", { $0.compensationText = "200.000" }),
            ("idle wage", { $0.idleWageText = "200.000" }),
            ("other rights", { $0.otherRightsText = "200.000" })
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

    /// Party count and year update the fee on the screen: always the fee of a new form
    func testPartyCountAndYearUpdateTheFee() throws {
        func newForm(_ count: Int, _ year: TariffYear) -> ReinstatementViewModel {
            let form = ReinstatementViewModel(selectedYear: year)
            form.selectedAgreementStatus = .notAgreed
            form.partyCountText = String(count)
            form.calculate()
            return form
        }
        let form = newForm(2, .year2026)
        for count in [3, 4, 5, 6, 10, 11, 10, 5, 2, 1000] {
            form.partyCountText = String(count)
            for year in [TariffYear.year2025, .year2026] {
                form.selectedYear = year
                let fee = try XCTUnwrap(form.calculationResult, "\(count) \(year)").totalFee
                XCTAssertEqual(fee, try XCTUnwrap(newForm(count, year).calculationResult).totalFee, "\(count) \(year)")
            }
        }
        // A count outside the limits shows no fee, and later answers do not bring one back
        form.partyCountText = "1"
        XCTAssertNil(form.calculationResult)
        form.partyCountText = "2"
        form.selectedYear = .year2025
        XCTAssertNil(form.calculationResult)
        XCTAssertNil(form.errorMessage)
    }

    func testYearUpdatesTheAgreementFee() throws {
        let form = makeForm(compensation: "100.000", idleWage: "50.000")
        form.calculate()
        form.selectedYear = .year2025
        let newForm = makeForm(compensation: "100.000", idleWage: "50.000")
        newForm.selectedYear = .year2025
        XCTAssertNil(newForm.calculationResult)
        newForm.calculate()
        XCTAssertEqual(try XCTUnwrap(form.calculationResult).totalFee, try XCTUnwrap(newForm.calculationResult).totalFee)
    }

    /// Agreement and no agreement: the fee follows when the answers of the other case are there
    func testAgreementUpdatesTheFee() throws {
        func fee(_ form: ReinstatementViewModel) throws -> Double { try XCTUnwrap(form.calculationResult).totalFee }
        let agreed = makeForm(compensation: "100.000", idleWage: "50.000")
        agreed.calculate()
        let agreedFee = try fee(agreed)
        let notAgreed = makeForm()
        notAgreed.selectedAgreementStatus = .notAgreed
        notAgreed.calculate()
        let notAgreedFee = try fee(notAgreed)

        agreed.selectedAgreementStatus = .notAgreed
        XCTAssertEqual(try fee(agreed), notAgreedFee)
        agreed.selectedAgreementStatus = .agreed
        XCTAssertEqual(try fee(agreed), agreedFee)

        // The amounts are missing: no fee, no error, no marks
        notAgreed.selectedAgreementStatus = .agreed
        XCTAssertNil(notAgreed.calculationResult)
        XCTAssertNil(notAgreed.errorMessage)
        XCTAssertFalse(notAgreed.isCompensationMissing || notAgreed.isIdleWageMissing)
    }
}
