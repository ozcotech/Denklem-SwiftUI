//
//  PartyCountTests.swift
//  DenklemTests
//
//  Created by ozkan on 29.12.2026.
//

import XCTest
@testable import Denklem

/// The number of parties on the Consumer form, which changes no amount and only adds a note, and a single
/// reached party from 2027 on.
@available(iOS 26.0, *)
@MainActor
final class PartyCountTests: XCTestCase {

    // MARK: - Set Up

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

    private func consumer(_ year: TariffYear, _ amount: String, _ payer: PaymentResponsibility, parties: Int) throws -> ConsumerDisputeResult {
        let form = ConsumerDisputeViewModel(selectedYear: year)
        form.paymentResponsibility = payer
        form.amountText = amount
        form.partyCountText = String(parties)
        form.calculate()
        return try XCTUnwrap(form.calculationResult, "\(year) \(amount) \(payer) \(parties)")
    }

    private func amounts(_ outcome: InterpretationResult) -> [Double] {
        [outcome.consumerPays, outcome.sellerPays, outcome.governmentPays, outcome.mediatorReceives]
    }

    // MARK: - Consumer Form

    /// The Ministry pays the same for every number of parties, and so does everybody else
    func testPartyCountChangesNoAmount() throws {
        for (year, ministry) in [(TariffYear.year2025, 1_570.0), (.year2026, 2_000), (.year2027, 3_000)] {
            for payer in PaymentResponsibility.allCases {
                for amount in ["5000", "500000"] {
                    let two = try consumer(year, amount, payer, parties: 2)
                    XCTAssertEqual(two.governmentPayment, ministry)
                    for parties in [1, 3, 7, 12, 1_000] where year == .year2027 || parties > 1 {
                        let result = try consumer(year, amount, payer, parties: parties)
                        XCTAssertEqual(result.totalFee, two.totalFee)
                        XCTAssertEqual(result.governmentPayment, ministry)
                        XCTAssertEqual(amounts(result.interpretationA), amounts(two.interpretationA))
                        XCTAssertEqual(amounts(result.interpretationB), amounts(two.interpretationB))
                    }
                }
            }
        }
    }

    /// Only asked where the answer adds something: from 2027 on, and when the Ministry pays a part
    func testWhenThePartyCountIsAsked() throws {
        for year in TariffYear.allCases {
            for payer in PaymentResponsibility.allCases {
                let isAsked = year == .year2027 && payer != .seller
                let form = ConsumerDisputeViewModel(selectedYear: year)
                form.paymentResponsibility = payer
                form.amountText = "500000"
                XCTAssertEqual(form.partyCountText, "2")
                XCTAssertEqual(form.asksPartyCount, isAsked)

                // A missing number only matters when it is asked
                form.partyCountText = ""
                XCTAssertEqual(form.canCalculate, !isAsked)
                form.calculate()
                XCTAssertEqual(form.calculationResult == nil, isAsked)
                form.partyCountText = "5"
                form.calculate()
                let result = try XCTUnwrap(form.calculationResult)
                XCTAssertEqual(result.partyCount, isAsked ? 5 : nil)
                XCTAssertEqual(result.additionalPartiesNote != nil, isAsked)
                let text = ConsumerDisputeResultSheet(result: result).shareText
                XCTAssertEqual(text.contains("\(LocalizationKeys.Input.partiesReached.localized): 5\n"), isAsked, text)
            }
        }
    }

    /// The amount of the tariff for additional parties, at most ten: named, not calculated
    func testAdditionalPartiesNote() throws {
        func money(_ amount: Double) -> String { LocalizationHelper.formatCurrency(amount) }
        let notes: [(Int, String?)] = [
            (1, nil), (2, nil),
            (3, "Ek taraf (1 × \(money(300))): Bu tutara \(money(300)) eklenebilir. Bu ek için ilgili kuruma sorunuz."),
            (5, "Ek taraf (3 × \(money(300))): Bu tutara \(money(900)) eklenebilir. Bu ek için ilgili kuruma sorunuz."),
            (12, "Ek taraf (10 × \(money(300))): Bu tutara \(money(3_000)) eklenebilir. Bu ek için ilgili kuruma sorunuz."),
            (40, "Ek taraf (en çok 10 × \(money(300))): Bu tutara \(money(3_000)) eklenebilir. Bu ek için ilgili kuruma sorunuz.")
        ]
        for (parties, note) in notes {
            let result = try consumer(.year2027, "500000", .equal, parties: parties)
            XCTAssertEqual(result.additionalPartiesNote, note)
            let text = ConsumerDisputeResultSheet(result: result).shareText
            XCTAssertTrue(text.contains(LocalizationKeys.ConsumerDispute.ministryMethodNote.localized), text)
            if let note { XCTAssertTrue(text.contains(note), text) }
        }
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let note = try XCTUnwrap(try consumer(.year2027, "500000", .consumer, parties: 5).additionalPartiesNote)
            XCTAssertTrue(note.contains(money(900)) && !note.contains("%") && !note.contains("consumer_dispute"), note)
        }
    }

    /// Another number keeps a fee on the screen, a wrong one hides it
    func testTypedPartyCount() throws {
        let form = ConsumerDisputeViewModel(selectedYear: .year2027)
        form.amountText = "500000"
        form.partyCountText = "3"
        XCTAssertNil(form.calculationResult, "the first fee comes from the button")
        form.calculate()
        form.partyCountText = "5"
        XCTAssertEqual(form.calculationResult?.partyCount, 5)
        form.partyCountText = "1001"
        XCTAssertNil(form.calculationResult)
        XCTAssertFalse(form.canCalculate)
        for (typed, shown) in [("0", ""), ("05", "5"), ("3a", "3"), ("12345", "1234")] {
            form.partyCountText = typed
            form.formatPartyCountInput()
            XCTAssertEqual(form.partyCountText, shown)
        }
    }

    // MARK: - One Party

    /// From 2027 on the reached parties count. One costs as much as two; until 2026 a mediation has at least two parties.
    func testSingleReachedParty() throws {
        for year in TariffYear.allCases {
            let isAllowed = year == .year2027
            XCTAssertEqual(year.partyCountLimits, (isAllowed ? 1 : 2)...1_000)

            for isMonetary in [true, false] {
                let mediation = MediationFeeViewModel(selectedYear: year, isMonetary: isMonetary)
                mediation.selectedDisputeType = .workerEmployer
                mediation.selectedAgreement = .notAgreed
                mediation.partyCountText = "1"
                XCTAssertEqual(mediation.isCalculateButtonEnabled, isAllowed)
                mediation.calculate()
                XCTAssertEqual(mediation.calculationResult?.amount, isAllowed ? 6_000 : nil)
            }

            let reinstatement = ReinstatementViewModel(selectedYear: year)
            reinstatement.selectedAgreementStatus = .notAgreed
            reinstatement.partyCountText = "1"
            XCTAssertEqual(reinstatement.isCalculateButtonEnabled, isAllowed)
            reinstatement.calculate()
            XCTAssertEqual(reinstatement.calculationResult?.totalFee, isAllowed ? 6_000 : nil)
        }
    }

    /// A single party of 2027 becomes two in the other years, every other number stays
    func testOtherYear_withASingleParty() {
        for (count, after) in [("1", "2"), ("2", "2"), ("7", "7"), ("", "")] {
            let mediation = MediationFeeViewModel(selectedYear: .year2027)
            let reinstatement = ReinstatementViewModel(selectedYear: .year2027)
            let consumer = ConsumerDisputeViewModel(selectedYear: .year2027)
            mediation.partyCountText = count
            reinstatement.partyCountText = count
            consumer.partyCountText = count
            mediation.selectedYear = .year2026
            reinstatement.selectedYear = .year2026
            consumer.selectedYear = .year2026
            XCTAssertEqual([mediation.partyCountText, reinstatement.partyCountText, consumer.partyCountText], [after, after, after])
        }
    }

    // MARK: - Legislation

    /// Newest year first, the mediation tariff before the attorney tariff, then the laws
    func testLegislationOrder() {
        let documents = LegislationViewModel().documents
        XCTAssertEqual(documents.prefix(6).map(\.type), [.tariff, .attorneyTariff, .tariff, .attorneyTariff, .tariff, .attorneyTariff])
        XCTAssertEqual(documents.prefix(6).map(\.year), [2027, 2027, 2026, 2026, 2025, 2025])
        XCTAssertEqual(documents.dropFirst(6).map(\.contentId), [6325, 30439, 7036])
    }
}
