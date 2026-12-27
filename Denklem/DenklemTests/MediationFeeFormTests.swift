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

    /// Typed amounts and answers that bring other questions hide the fee
    func testChangedAnswerHidesTheFee() {
        let changes: [(String, AgreementSelectionType, (MediationFeeViewModel) -> Void)] = [
            ("amount", .agreed, { $0.amountText = "250.000" }),
            ("subject", .agreed, { $0.isMonetary = false; $0.resetFormForModeChange() })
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

    /// Minus and plus update the fee on the screen: always the fee a new form shows for that count
    func testPartyCountUpdatesTheFee() throws {
        for isMonetary in [true, false] {
            for type in DisputeType.allCases {
                func newForm(_ count: Int) -> MediationFeeViewModel {
                    let form = MediationFeeViewModel(selectedYear: .year2026, isMonetary: isMonetary)
                    form.selectedAgreement = .notAgreed
                    form.selectedDisputeType = type
                    form.partyCountText = String(count)
                    form.calculate()
                    return form
                }
                let form = newForm(2)
                for count in [3, 4, 5, 6, 7, 10, 11, 12, 11, 10, 6, 5, 3, 2, 999, 1000] {
                    form.partyCountText = String(count)
                    let result = try XCTUnwrap(form.calculationResult, "\(type) \(count)")
                    let expected = try XCTUnwrap(newForm(count).calculationResult)
                    XCTAssertEqual(result.amount, expected.amount, "\(type) \(count)")
                    XCTAssertEqual(result.input.partyCount, count, "\(type)")
                    XCTAssertNil(form.errorMessage)
                }
            }
        }
    }

    /// The first fee comes from the Calculate button, and a count outside the limits shows none
    func testPartyCountAloneShowsNoFee() {
        let form = makeForm(.notAgreed)
        form.partyCountText = "3"
        XCTAssertNil(form.calculationResult)
        for count in ["", "1", "1001"] {
            form.partyCountText = "2"
            form.calculate()
            XCTAssertNotNil(form.calculationResult)
            form.partyCountText = count
            XCTAssertNil(form.calculationResult, count)
            XCTAssertNil(form.errorMessage, count)
        }
    }

    /// Dispute type and year update the fee on the screen, also when the minimum fee applies
    func testDisputeTypeAndYearUpdateTheFee() throws {
        for isMonetary in [true, false] {
            for agreement in AgreementSelectionType.allCases {
                func newForm(_ type: DisputeType, _ year: TariffYear) -> MediationFeeViewModel {
                    let form = MediationFeeViewModel(selectedYear: year, isMonetary: isMonetary)
                    form.selectedAgreement = agreement
                    form.selectedDisputeType = type
                    form.amountText = "100000"
                    form.formatAmountInput()
                    form.calculate()
                    return form
                }
                let form = newForm(.rent, .year2026)
                for type in DisputeType.allCases + DisputeType.allCases.reversed() {
                    form.selectedDisputeType = type
                    for year in [TariffYear.year2025, .year2026] {
                        form.selectedYear = year
                        let place = "\(isMonetary) \(agreement) \(type) \(year)"
                        let result = try XCTUnwrap(form.calculationResult, place)
                        XCTAssertEqual(result.amount, try XCTUnwrap(newForm(type, year).calculationResult).amount, place)
                        XCTAssertEqual(result.input.disputeType, type, place)
                        XCTAssertEqual(result.input.tariffYear, year, place)
                    }
                }
            }
        }
    }

    /// Agreement and no agreement: the fee follows when the answers of the other case are there
    func testAgreementUpdatesTheFee() throws {
        func newForm(_ agreement: AgreementSelectionType, monetary: Bool, count: String) -> MediationFeeViewModel {
            let form = MediationFeeViewModel(selectedYear: .year2026, isMonetary: monetary)
            form.selectedDisputeType = .commercial
            form.selectedAgreement = agreement
            form.amountText = "400000"
            form.formatAmountInput()
            form.partyCountText = count
            form.calculate()
            return form
        }
        for isMonetary in [true, false] {
            for count in ["2", "7"] {
                let form = newForm(.agreed, monetary: isMonetary, count: count)
                for agreement in [AgreementSelectionType.notAgreed, .agreed, .notAgreed] {
                    form.selectedAgreement = agreement
                    let fee = try XCTUnwrap(form.calculationResult, "\(isMonetary) \(agreement)").amount
                    let expected = try XCTUnwrap(newForm(agreement, monetary: isMonetary, count: count).calculationResult).amount
                    XCTAssertEqual(fee, expected, "\(isMonetary) \(agreement) \(count)")
                }
            }
        }
    }

    /// Without a usable amount the agreement shows no fee, no error and no mark
    func testAgreementWithoutAmountHidesTheFee() {
        for amount in ["", "0"] {
            let form = makeForm(.notAgreed)
            form.amountText = amount
            form.calculate()
            XCTAssertNotNil(form.calculationResult)
            form.selectedAgreement = .agreed
            XCTAssertNil(form.calculationResult, amount)
            XCTAssertNil(form.errorMessage, amount)
            XCTAssertFalse(form.isAmountMissing, amount)
        }
    }
}
