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

    /// Asked in every year, but only when the Ministry pays a part
    func testWhenThePartyCountIsAsked() throws {
        for year in TariffYear.allCases {
            for payer in PaymentResponsibility.allCases {
                let isAsked = payer != .seller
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
                let label = year == .year2027 ? "Ulaşılan Taraf Sayısı" : "Taraf Sayısı"
                XCTAssertEqual(form.partyCountLabel, label)
                XCTAssertEqual(text.contains("\n\(label): 5\n"), isAsked, text)
            }
        }
    }

    /// The amount of the tariff for additional parties, at most ten: named, not calculated
    func testAdditionalPartiesNote() throws {
        func money(_ amount: Double) -> String { LocalizationHelper.formatCurrency(amount) }
        let notes: [(Int, String?)] = [
            (1, nil), (2, nil),
            (3, "3 taraf için bu tutara \(money(300)) eklenebilir (1 ek taraf × \(money(300))). Bu ek ücret için ilgili kuruma sorunuz."),
            (4, "4 taraf için bu tutara \(money(600)) eklenebilir (2 ek taraf × \(money(300))). Bu ek ücret için ilgili kuruma sorunuz."),
            (12, "12 taraf için bu tutara \(money(3_000)) eklenebilir (10 ek taraf × \(money(300))). Bu ek ücret için ilgili kuruma sorunuz."),
            (40, "40 taraf için bu tutara \(money(3_000)) eklenebilir (en çok 10 ek taraf × \(money(300))). Bu ek ücret için ilgili kuruma sorunuz.")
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
            for parties in [5, 40] {
                let note = try XCTUnwrap(try consumer(.year2027, "500000", .consumer, parties: parties).additionalPartiesNote)
                XCTAssertTrue(note.contains(money(parties == 5 ? 900 : 3_000)) && note.contains("\(parties) "), note)
                XCTAssertTrue(!note.contains("%") && !note.contains("consumer_dispute"), note)
            }
        }
    }

    /// Until 2026 the tariffs have one fee for 3-5, for 6-10 and for 11 or more parties. Half of the two hours by hand
    /// from the official texts: 2025 1.650, 1.750, 1.850 against 1.570; 2026 2.200, 2.300, 2.400 against 2.000.
    func testPartyRangeNote() throws {
        func money(_ amount: Double) -> String { LocalizationHelper.formatCurrency(amount) }
        let ranges: [(ClosedRange<Int>, String)] = [(3...5, "3-5 taraf"), (6...10, "6-10 taraf"), (11...14, "11 ve daha fazla taraf"),
                                                    (999...1_000, "11 ve daha fazla taraf")]
        let halves: [(TariffYear, ministry: Double, [Double])] = [(.year2025, 1_570, [1_650, 1_750, 1_850, 1_850]),
                                                                  (.year2026, 2_000, [2_200, 2_300, 2_400, 2_400])]
        for (year, ministry, amounts) in halves {
            XCTAssertNil(try consumer(year, "500000", .equal, parties: 2).additionalPartiesNote)
            XCTAssertNil(try consumer(year, "500000", .seller, parties: 5).additionalPartiesNote)
            for ((range, label), half) in zip(ranges, amounts) {
                for parties in range {
                    let result = try consumer(year, "500000", .equal, parties: parties)
                    XCTAssertEqual(result.governmentPayment, ministry)
                    XCTAssertEqual(result.additionalPartiesNote, "\(label) için bu tutara \(money(half - ministry)) eklenebilir "
                        + "(iki saatlik ücretin yarısı \(money(half))). Bu ek ücret için ilgili kuruma sorunuz.")

                    // The Mediation Fee screen shows the whole fee of the two hours for the same parties
                    let mediation = MediationFeeViewModel(selectedYear: year, isMonetary: true)
                    mediation.selectedDisputeType = .consumer
                    mediation.selectedAgreement = .notAgreed
                    mediation.partyCountText = String(parties)
                    mediation.calculate()
                    XCTAssertEqual(mediation.calculationResult?.amount, half * 2)
                }
            }
        }
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            for parties in [5, 11] {
                let note = try XCTUnwrap(try consumer(.year2026, "500000", .consumer, parties: parties).additionalPartiesNote)
                XCTAssertTrue(note.contains(money(parties == 5 ? 200 : 400)) && !note.contains("%") && !note.contains("consumer_dispute"), note)
            }
        }
    }

    /// Below "Ayrıntılar" on the form: with more than two parties a line names the part of the Ministry, in every year
    func testNoteUnderTheFee() throws {
        let views = "Bu hesaplamada iki farklı görüş var."
        let ministry = "Bakanlık katkısı hakkında bilgi"
        for year in TariffYear.allCases {
            let expected: [(PaymentResponsibility, Int, String?)] = [
                (.equal, 2, nil), (.equal, 3, ministry), (.equal, 12, ministry),
                (.consumer, 2, views), (.consumer, 3, "\(views)\n\(ministry)"),
                (.seller, 2, nil), (.seller, 5, nil)
            ]
            for (payer, parties, note) in expected {
                XCTAssertEqual(try consumer(year, "500000", payer, parties: parties).formNote, note, "\(year) \(payer) \(parties)")
            }
        }
        XCTAssertNil(try consumer(.year2027, "500000", .equal, parties: 1).formNote)
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let note = try XCTUnwrap(try consumer(.year2027, "500000", .equal, parties: 5).formNote)
            XCTAssertFalse(note.contains("consumer_dispute"), note)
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
