//
//  TenancyFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the Tenancy form around the calculation: when the Calculate button is ready,
/// what is marked as missing, and that no old fee stays on the screen.
@available(iOS 26.0, *)
@MainActor
final class TenancyFormTests: XCTestCase {

    /// nil: claim not chosen
    private func makeForm(eviction: String? = nil, determination: String? = nil) -> TenancySelectionViewModel {
        let form = TenancySelectionViewModel(selectedYear: .year2026)
        if let eviction {
            form.toggleEviction()
            form.evictionAmountText = eviction
        }
        if let determination {
            form.toggleDetermination()
            form.determinationAmountText = determination
        }
        return form
    }

    func testCalculateButton() {
        XCTAssertEqual(makeForm().selectedFeeMode, .mediationFee)
        XCTAssertFalse(makeForm().isCalculateButtonEnabled)
        XCTAssertFalse(makeForm(eviction: "").isCalculateButtonEnabled)
        XCTAssertFalse(makeForm(eviction: "0").isCalculateButtonEnabled)
        XCTAssertFalse(makeForm(eviction: "100.000", determination: "").isCalculateButtonEnabled)
        XCTAssertTrue(makeForm(eviction: "100.000").isCalculateButtonEnabled)
        XCTAssertTrue(makeForm(determination: "100.000").isCalculateButtonEnabled)
        XCTAssertTrue(makeForm(eviction: "100.000", determination: "100.000").isCalculateButtonEnabled)
    }

    /// The orange marks: at the question while no claim is chosen, in the field of a chosen claim
    /// without amount. They come with the first amount, or after a tap on the gray button.
    func testMissingAnswersAreMarked() {
        func marks(_ form: TenancySelectionViewModel) -> [Bool] {
            [form.isSelectionMissing, form.isEvictionAmountMissing, form.isDeterminationAmountMissing]
        }

        XCTAssertEqual(marks(makeForm()), [false, false, false])
        XCTAssertEqual(marks(makeForm(eviction: "")), [false, false, false])
        XCTAssertEqual(marks(makeForm(eviction: "5", determination: "")), [false, false, true])
        XCTAssertEqual(marks(makeForm(eviction: "", determination: "5")), [false, true, false])
        XCTAssertEqual(marks(makeForm(eviction: "5", determination: "5")), [false, false, false])

        let form = makeForm()
        form.markMissingAnswers()
        XCTAssertEqual(marks(form), [true, false, false])
        form.toggleEviction()
        XCTAssertEqual(marks(form), [false, false, false], "asked just now, no mark yet")
        form.markMissingAnswers()
        XCTAssertEqual(marks(form), [false, true, false])
        form.evictionAmountText = "5"
        XCTAssertEqual(marks(form), [false, false, false])
    }

    /// Every change of an answer hides the fee: it would belong to the old answers
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, (TenancySelectionViewModel) -> Void)] = [
            ("eviction amount", { $0.evictionAmountText = "200.000" }),
            ("determination amount", { $0.determinationAmountText = "200.000" }),
            ("eviction", { $0.toggleEviction() }),
            ("determination", { $0.toggleDetermination() }),
            ("fee", { $0.selectedFeeMode = .attorneyFee }),
            ("year", { $0.selectedYear = .year2025 })
        ]
        for (name, change) in changes {
            let form = makeForm(eviction: "600.000", determination: "300.000")
            form.calculate()
            XCTAssertTrue(form.hasResult, name)
            form.showResult = true
            change(form)
            XCTAssertFalse(form.hasResult, name)
            XCTAssertFalse(form.showResult, name)
        }
    }

    /// One total for the mediation fee, two fees without a total for the attorney fee of both claims
    func testFeesOnTheResultCard() {
        func titles(_ mode: TenancyCalculationConstants.TenancyFeeMode, _ form: TenancySelectionViewModel) -> [String] {
            form.selectedFeeMode = mode
            form.calculate()
            return form.inlineFees.map(\.title)
        }
        let attorney = LocalizationKeys.RentSpecial.attorneyFeeOption.localized
        let both = makeForm(eviction: "600.000", determination: "300.000")
        XCTAssertEqual(titles(.mediationFee, both), [LocalizationKeys.RentSpecial.totalMediationFee.localized])
        XCTAssertEqual(titles(.attorneyFee, both), ["\(LocalizationKeys.RentSpecial.eviction.localized) \(attorney)",
                                                    "\(LocalizationKeys.RentSpecial.determination.localized) \(attorney)"])
        XCTAssertEqual(titles(.mediationFee, makeForm(eviction: "600.000")), [LocalizationKeys.Result.mediationFee.localized])
        XCTAssertEqual(titles(.attorneyFee, makeForm(determination: "600.000")), [attorney])
    }

    /// "One quarter more" is said only when it is true: compared with the Attorney Fee calculation (Art. 16/2-a)
    func testCourtFeeNote() {
        for year in AttorneyFeeTariffYear.allCases {
            for amount in [1_000.0, 50_000, 100_000, 180_000, 200_000, 300_000, 600_000, 5_000_000] {
                let court = TenancyCalculator.calculateAttorneyFee(tariffYear: year, evictionAmount: amount)
                let mediation = AttorneyFeeCalculator.calculate(input: AttorneyFeeInput(
                    isMonetary: true, hasAgreement: true, agreementAmount: amount, courtType: nil, tariffYear: year.rawValue)).fee
                let isOneQuarterMore = abs(court.fee * 1.25 - mediation) < 0.01
                XCTAssertEqual(court.courtFeeNote == LocalizationKeys.RentSpecial.attorneyCourtFeeNote.localized,
                               isOneQuarterMore, "\(year) \(amount)")
                XCTAssertTrue(court.courtFeeNote.contains("16/2-a"), court.courtFeeNote)
            }
        }
    }
}
