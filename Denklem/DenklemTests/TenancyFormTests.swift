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

    // The amounts are typed in the Turkish format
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

    /// Typed amounts and answers that bring other questions hide the fee
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, (TenancySelectionViewModel) -> Void)] = [
            ("eviction amount", { $0.evictionAmountText = "200.000" }),
            ("determination amount", { $0.determinationAmountText = "200.000" }),
            ("eviction", { $0.toggleEviction() }),
            ("determination", { $0.toggleDetermination() })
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

    /// Both claims: two fees without a total for the attorney; for the mediation one fee, or two with a
    /// note when the two views on the calculation lead to different fees
    func testFeesOnTheResultCard() {
        func titles(_ mode: TenancyCalculationConstants.TenancyFeeMode, _ form: TenancySelectionViewModel) -> [String] {
            form.selectedFeeMode = mode
            form.calculate()
            return form.inlineFees.map(\.title)
        }
        let attorney = LocalizationKeys.RentSpecial.attorneyFeeOption.localized
        let both = makeForm(eviction: "600.000", determination: "300.000")
        XCTAssertEqual(titles(.mediationFee, both), [LocalizationKeys.Result.mediationFee.localized])
        XCTAssertNil(both.inlineFeesNote)
        let different = makeForm(eviction: "500.000", determination: "50.000")
        XCTAssertEqual(titles(.mediationFee, different), [LocalizationKeys.RentSpecial.mediationFeeOnTotal.localized,
                                                          LocalizationKeys.RentSpecial.mediationFeeSeparately.localized])
        XCTAssertEqual(different.inlineFees.map(\.amount), [18_000, 24_000])
        XCTAssertEqual(different.inlineFeesNote, LocalizationKeys.RentSpecial.readingsShortNote.localized)
        XCTAssertEqual(titles(.attorneyFee, different).count, 2)
        XCTAssertNil(different.inlineFeesNote, "the note belongs to the mediation fee")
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

    /// The year updates the fee on the screen: always the fees of a new form
    func testYearUpdatesTheFee() {
        func fees(_ form: TenancySelectionViewModel) -> [Double] { form.inlineFees.map(\.amount) }
        func newForm(_ mode: TenancyCalculationConstants.TenancyFeeMode) -> TenancySelectionViewModel {
            let form = makeForm(eviction: "600.000", determination: "300.000")
            form.selectedFeeMode = mode
            return form
        }
        let mediation = newForm(.mediationFee)
        mediation.calculate()
        for year in [TariffYear.year2025, .year2026] {
            mediation.selectedYear = year
            let expected = newForm(.mediationFee)
            expected.selectedYear = year
            XCTAssertFalse(expected.hasResult)
            expected.calculate()
            XCTAssertEqual(fees(mediation), fees(expected), "\(year)")
            XCTAssertEqual(fees(mediation), year == .year2025 ? [33_000, 36_000] : [36_000])
        }
        let attorney = newForm(.attorneyFee)
        attorney.calculate()
        for year in AttorneyFeeTariffYear.allCases {
            attorney.selectedAttorneyYear = year
            let expected = newForm(.attorneyFee)
            expected.selectedAttorneyYear = year
            expected.calculate()
            XCTAssertEqual(fees(attorney), fees(expected), "\(year)")
            XCTAssertEqual(fees(attorney).count, 2)
        }
    }

    /// Mediation and attorney fee need the same answers: the other fee is there at once, never both
    func testKindOfFeeUpdatesTheFee() {
        for (eviction, determination) in [("600.000", nil), (nil, "300.000"), ("600.000", "300.000")] as [(String?, String?)] {
            let form = makeForm(eviction: eviction, determination: determination)
            form.calculate()
            for mode in [TenancyCalculationConstants.TenancyFeeMode.attorneyFee, .mediationFee, .attorneyFee] {
                form.selectedFeeMode = mode
                let expected = makeForm(eviction: eviction, determination: determination)
                expected.selectedFeeMode = mode
                expected.calculate()
                XCTAssertTrue(expected.hasResult)
                XCTAssertEqual(form.inlineFees.map(\.amount), expected.inlineFees.map(\.amount), "\(mode)")
                XCTAssertEqual(form.inlineFees.map(\.title), expected.inlineFees.map(\.title), "\(mode)")
                XCTAssertEqual(form.attorneyCalculationResult != nil, mode == .attorneyFee)
                XCTAssertEqual(form.mediationCalculationResult != nil, mode == .mediationFee)
            }
        }
    }
}
