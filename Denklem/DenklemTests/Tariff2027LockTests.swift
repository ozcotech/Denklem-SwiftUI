//
//  Tariff2027LockTests.swift
//  DenklemTests
//
//  Created by ozkan on 29.12.2026.
//

import XCTest
@testable import Denklem

/// Locks what every screen calculates with the mediation tariff of 2027, from the typed text to the fee.
///
/// The expected values come from a separate calculation from the text in the Official Gazette of 29 December 2026
/// (Documentation/2027_ARABULUCULUK_UCRET_TARIFESI.md), never from the app. The tables of 2025 and 2026 are in the
/// *FormLockTests files. When a test here fails, the app is wrong, not the table.
@available(iOS 26.0, *)
@MainActor
final class Tariff2027LockTests: XCTestCase {

    // MARK: - Expected Values

    /// Agreed amount, fee, and the paragraph whose minimum was applied ("-": the rates decide).
    /// The amounts are around every border of the tariff.
    private static let agreementFees = """
        1 9000.00 6/3
        5_000 9000.00 6/3
        11_999 9000.00 6/3
        12_000 12000.00 6/1
        12_100 12000.00 6/1
        100_000 12000.00 6/1
        171_400 12000.00 6/1
        171_500 12005.00 -
        200_000 14000.00 -
        300_000 21000.00 -
        500_000 35000.00 -
        799_900 55993.00 -
        800_000 56000.00 -
        800_100 56006.50 -
        1_000_000 69000.00 -
        1_200_000 82000.00 -
        1_599_900 107993.50 -
        1_600_000 108000.00 -
        1_600_100 108005.50 -
        2_500_000 157500.00 -
        3_199_900 195994.50 -
        3_200_000 196000.00 -
        3_200_100 196004.50 -
        4_799_900 267995.50 -
        4_800_000 268000.00 -
        4_800_100 268003.50 -
        5_000_000 275000.00 -
        7_199_900 351996.50 -
        7_200_000 352000.00 -
        7_200_100 352003.00 -
        10_000_000 436000.00 -
        10_399_900 447997.00 -
        10_400_000 448000.00 -
        10_400_100 448002.75 -
        14_399_900 557997.25 -
        14_400_000 558000.00 -
        14_400_100 558002.50 -
        19_199_900 677997.50 -
        19_200_000 678000.00 -
        19_200_100 678001.75 -
        24_799_900 775998.25 -
        24_800_000 776000.00 -
        24_800_100 776001.00 -
        50_000_000 1028000.00 -
        100_000_000 1528000.00 -
        999_999_900 10527999.00 -
        """

    /// Number of parties without an agreement, fee: 6.000 for two parties, 300 for each further one, at most ten
    private static let noAgreementFees: [(parties: Int, fee: Double)] = [
        (2, 6_000), (3, 6_300), (4, 6_600), (5, 6_900), (6, 7_200), (7, 7_500),
        (10, 8_400), (11, 8_700), (12, 9_000), (13, 9_000), (20, 9_000), (1000, 9_000)
    ]

    /// Eviction, determination ("-": not chosen), fee on the total, paragraph of the minimum, sum of a fee for each claim
    private static let tenancyFees = """
        1_000 - 9000.00 6/3 -
        23_000 - 9000.00 6/3 -
        24_000 - 12000.00 6/1 -
        24_200 - 12000.00 6/1 -
        - 11_999 9000.00 6/3 -
        - 12_000 12000.00 6/1 -
        342_800 - 12000.00 6/1 -
        343_000 - 12005.00 - -
        600_000 - 21000.00 - -
        - 600_000 42000.00 - -
        3_200_000 - 108000.00 - -
        - 24_800_100 776001.00 - -
        12_000 6_000 12000.00 6/1 18000.00
        12_000 5_000 9000.00 6/3 18000.00
        20_000 2_000 12000.00 6/1 18000.00
        100_000 100_000 12000.00 6/1 24000.00
        500_000 50_000 21000.00 - 29500.00
        600_000 600_000 62500.00 - 63000.00
        600_000 200_000 35000.00 - 35000.00
        1_600_000 800_000 108000.00 - 112000.00
        9_600_000 2_400_000 352000.00 - 420000.00
        49_600_000 24_800_000 1024000.00 - 1552000.00
        200_000_000 1_000 1528010.00 - 1537000.00
        """

    /// Agreed amount, who pays, then for a Ministry limit of 3.000 and of 6.000: full fee and partial fee, each with
    /// consumer, seller, Ministry, mediator receives
    private static let consumerShares = """
        5_000 consumer 6000 0 3000 9000 4500 0 3000 7500
        5_000 equal 1500 4500 3000 9000 0 4500 3000 7500
        5_000 seller 0 9000 0 9000 0 9000 0 9000
        12_000 consumer 9000 0 3000 12000 6000 0 3000 9000
        12_000 equal 3000 6000 3000 12000 0 6000 3000 9000
        12_000 seller 0 12000 0 12000 0 12000 0 12000
        100_000 consumer 9000 0 3000 12000 6000 0 3000 9000
        100_000 equal 3000 6000 3000 12000 0 6000 3000 9000
        100_000 seller 0 12000 0 12000 0 12000 0 12000
        200_000 consumer 11000 0 3000 14000 7000 0 3000 10000
        200_000 equal 4000 7000 3000 14000 0 7000 3000 10000
        200_000 seller 0 14000 0 14000 0 14000 0 14000
        500_000 consumer 32000 0 3000 35000 17500 0 3000 20500
        500_000 equal 14500 17500 3000 35000 0 17500 3000 20500
        500_000 seller 0 35000 0 35000 0 35000 0 35000
        2_500_000 consumer 154500 0 3000 157500 78750 0 3000 81750
        2_500_000 equal 75750 78750 3000 157500 0 78750 3000 81750
        2_500_000 seller 0 157500 0 157500 0 157500 0 157500
        100_000_000 consumer 1525000 0 3000 1528000 764000 0 3000 767000
        100_000_000 equal 761000 764000 3000 1528000 0 764000 3000 767000
        100_000_000 seller 0 1528000 0 1528000 0 1528000 0 1528000
        """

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

    // MARK: - Mediation Fee

    /// The dispute type is not asked, and an answer that is still selected from another tariff changes nothing
    func testMediationFee_agreement() throws {
        for row in Self.rows(Self.agreementFees) {
            for type in [nil] + DisputeType.allCases {
                let form = MediationFeeViewModel(selectedYear: .year2027)
                form.selectedDisputeType = type
                form.amountText = typed(row[0])
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(row) \(String(describing: type))"
                let result = try XCTUnwrap(form.calculationResult, place)
                XCTAssertEqual(result.amount, try XCTUnwrap(Double(row[1])), accuracy: 0.001, place)
                XCTAssertEqual(result.mediationFee.usedMinimumFee, row[2] != "-", place)
                XCTAssertEqual(result.minimumFeeNote, note(row[2]), place)
            }
        }
    }

    func testMediationFee_noAgreement() throws {
        for isMonetary in [true, false] {
            for (parties, fee) in Self.noAgreementFees {
                let form = MediationFeeViewModel(selectedYear: .year2027)
                form.isMonetary = isMonetary
                form.selectedAgreement = .notAgreed
                form.partyCountText = String(parties)
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()
                XCTAssertEqual(try XCTUnwrap(form.calculationResult).amount, fee, "\(parties)")
            }
        }
    }

    /// 2027 names the fee of a further hour, the other tariffs do not; the fee itself is always the one of two hours
    func testNoAgreementNote_namesTheFurtherHour() throws {
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let amount = LocalizationHelper.formatCurrency(2_000)
            for year in TariffYear.allCases {
                let mediation = MediationFeeViewModel(selectedYear: year)
                mediation.selectedDisputeType = .workerEmployer
                mediation.selectedAgreement = .notAgreed
                mediation.partyCountText = "2"
                mediation.calculate()
                let reinstatement = ReinstatementCalculator.calculateNotAgreed(tariffYear: year, partyCount: 2)
                for note in [try XCTUnwrap(mediation.calculationResult).noAgreementFeeNote, reinstatement.noAgreementFeeNote] {
                    let note = try XCTUnwrap(note)
                    XCTAssertEqual(note.contains(amount), year == .year2027, note)
                    XCTAssertEqual(note == LocalizationKeys.Result.noAgreementFeeNote.localized, year != .year2027, note)
                    XCTAssertFalse(note.contains("%") || note.contains("result."), note)
                }
            }
        }
    }

    /// Without an amount Art. 6/3 has nothing to compare: always the minimum of Art. 6/1
    func testMediationFee_nonMonetaryAgreement() throws {
        let form = MediationFeeViewModel(selectedYear: .year2027, isMonetary: false)
        XCTAssertTrue(form.isCalculateButtonEnabled, "nothing left to ask")
        form.calculate()
        let result = try XCTUnwrap(form.calculationResult)
        XCTAssertEqual(result.amount, 12_000)
        XCTAssertEqual(result.minimumFeeNote, note("6/1"))
    }

    /// Another tariff brings the question back, with the answer from before; the fee follows each change
    func testSwitchingTheYear() {
        let form = MediationFeeViewModel(selectedYear: .year2026)
        form.selectedDisputeType = .commercial
        form.amountText = typed("150000")
        form.calculate()
        XCTAssertEqual(form.calculationResult?.amount, 13_000)
        for (year, asks, fee) in [(TariffYear.year2027, false, 12_000.0), (.year2026, true, 13_000), (.year2025, true, 9_000),
                                  (.year2027, false, 12_000)] {
            form.selectedYear = year
            XCTAssertEqual(form.asksDisputeType, asks)
            XCTAssertEqual(form.calculationResult?.amount, fee, "\(year)")
        }

        // Never answered: the fee of 2027 goes, and the question of 2026 is marked
        let empty = MediationFeeViewModel(selectedYear: .year2027)
        empty.amountText = typed("150000")
        XCTAssertFalse(empty.isDisputeTypeMissing)
        empty.calculate()
        XCTAssertEqual(empty.calculationResult?.amount, 12_000)
        empty.selectedYear = .year2026
        XCTAssertNil(empty.calculationResult)
        XCTAssertFalse(empty.isCalculateButtonEnabled)
        XCTAssertTrue(empty.isDisputeTypeMissing)
    }

    // MARK: - Reinstatement

    func testReinstatement() throws {
        for row in Self.rows(Self.agreementFees) {
            let total = try XCTUnwrap(Double(row[0]))
            guard total >= 3 else { continue }
            // Split into three amounts
            let parts = [total - 2, 1, 1].map { typed(String(format: "%.0f", $0)) }
            let form = ReinstatementViewModel(selectedYear: .year2027)
            form.selectedAgreementStatus = .agreed
            (form.compensationText, form.idleWageText, form.otherRightsText) = (parts[0], parts[1], parts[2])
            form.calculate()
            let result = try XCTUnwrap(form.calculationResult, "\(row)")
            XCTAssertEqual(result.breakdown?.totalAmount, total, "\(row)")
            XCTAssertEqual(result.totalFee, try XCTUnwrap(Double(row[1])), accuracy: 0.001, "\(row)")
            XCTAssertEqual(result.minimumFeeNote, note(row[2]), "\(row)")
        }
        for (parties, fee) in Self.noAgreementFees {
            let form = ReinstatementViewModel(selectedYear: .year2027)
            form.selectedAgreementStatus = .notAgreed
            form.partyCountText = String(parties)
            form.calculate()
            let result = try XCTUnwrap(form.calculationResult, "\(parties)")
            XCTAssertEqual(result.totalFee, fee, "\(parties)")
            XCTAssertNil(result.fixedFeeUsed, "the two hours have one price")
        }
    }

    // MARK: - Tenancy

    func testTenancy() throws {
        for row in Self.rows(Self.tenancyFees) {
            let result = TenancyCalculator.calculateMediationFee(
                tariffYear: .year2027, evictionAmount: Double(row[0]), determinationAmount: Double(row[1]))
            XCTAssertEqual(result.totalFee, try XCTUnwrap(Double(row[2])), accuracy: 0.001, "\(row)")
            XCTAssertEqual(result.minimumFeeNote, note(row[3]), "\(row)")
            XCTAssertEqual((result.separateFees?.total).map(kurus), Double(row[4]), "\(row)")
            XCTAssertTrue(result.legalReference.hasSuffix("m.5/4"), result.legalReference)
        }
    }

    /// Each claim names its own minimum: 5.000 TL is below 12.000 TL (Art. 6/3), 6.000 TL of 100.000 TL are not (Art. 6/1)
    func testTenancy_notesOfEachClaim() throws {
        let result = TenancyCalculator.calculateMediationFee(
            tariffYear: .year2027, evictionAmount: 200_000, determinationAmount: 5_000)
        let fees = try XCTUnwrap(result.differingSeparateFees)
        XCTAssertEqual([fees.eviction, fees.determination], [12_000, 9_000])
        func text(_ claim: String, _ calculated: Double, _ minimum: Double, _ paragraph: String) -> String {
            "\(claim): Hesaplanan ücret \(LocalizationHelper.formatCurrency(calculated)), asgari ücret "
                + "\(LocalizationHelper.formatCurrency(minimum)) uygulandı (madde \(paragraph))."
        }
        XCTAssertEqual(fees.minimumFeeNotes, [text("Tahliye", 7_000, 12_000, "6/1"), text("Kira Tespiti", 350, 9_000, "6/3")])
        XCTAssertTrue(result.shareText.contains("m.4/4"), result.shareText)
        XCTAssertFalse(result.shareText.contains("6/1\n"), result.shareText)
    }

    // MARK: - Serial Disputes

    func testSerialDisputes() throws {
        for type in SerialDisputesConstants.DisputeType.allCases {
            for files in [1, 10, 25, 1_000] {
                let form = SerialDisputesViewModel(selectedYear: .year2027)
                XCTAssertFalse(form.asksDisputeType)
                form.selectedDisputeType = type
                form.fileCountText = String(files)
                form.calculate()
                let result = try XCTUnwrap(form.calculationResult)
                XCTAssertEqual(result.feePerFile, 9_000)
                XCTAssertEqual(result.totalFee, Double(files) * 9_000)
                XCTAssertTrue(result.legalReference.hasSuffix("6/2"), result.legalReference)
                XCTAssertFalse(result.shareText.contains(type.displayName), result.shareText)
            }
        }
        let form = SerialDisputesViewModel(selectedYear: .year2027)
        form.selectedYear = .year2026
        XCTAssertTrue(form.asksDisputeType)
    }

    // MARK: - Consumer Disputes

    /// The Ministry pays 3.000 for the share of the consumer, and nothing when the seller pays everything
    func testConsumer() throws {
        func amounts(_ outcome: InterpretationResult) -> [Double] {
            [outcome.consumerPays, outcome.sellerPays, outcome.governmentPays, outcome.mediatorReceives].map(kurus)
        }
        for row in Self.rows(Self.consumerShares) {
            let result = try consumer(row[0], try XCTUnwrap(PaymentResponsibility(rawValue: row[1])))
            let expected = row.dropFirst(2).compactMap(Double.init)
            XCTAssertEqual(expected.count, 8)
            XCTAssertEqual(result.governmentPayment, 3_000)
            XCTAssertLessThan(result.governmentPayment, result.consumerShareNormal)
            XCTAssertEqual(amounts(result.interpretationB) + amounts(result.interpretationA), expected, "\(row)")
        }
    }

    /// 2027 says that the Ministry pays half of the two hours and that this will be updated; the other years do not
    func testConsumer_sharedText() throws {
        typealias Keys = LocalizationKeys.ConsumerDispute
        let half = [Keys.fullTextHalf, Keys.partialTextHalf, Keys.equalTextHalf, Keys.ministryMethodNote]
        let whole = [Keys.fullText, Keys.partialText, Keys.equalText]
        let expected: [PaymentResponsibility: [[String]]] = [
            .consumer: [[Keys.fullTextHalf, Keys.partialTextHalf, Keys.ministryMethodNote], [Keys.fullText, Keys.partialText]],
            .equal: [[Keys.equalTextHalf, Keys.ministryMethodNote], [Keys.equalText]],
            .seller: [[], []]
        ]
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            for (payer, texts) in expected {
                for (year, keys) in [(TariffYear.year2027, texts[0]), (.year2026, texts[1]), (.year2025, texts[1])] {
                    let text = ConsumerDisputeResultSheet(result: try consumer("500000", payer, year)).shareText
                    for key in half + whole {
                        XCTAssertEqual(text.contains(key.localized), keys.contains(key), "\(language) \(payer) \(year) \(key): \(text)")
                    }
                    XCTAssertFalse(text.contains("consumer_dispute"), text)
                }
            }
        }
    }

    // MARK: - Texts

    /// How the fee without an agreement comes about, only when there are additional parties
    func testPartyCountRows() {
        func rows(_ year: TariffYear, _ parties: Int) -> [String] {
            year.partyCountRows(LocalizationKeys.Result.partyCount, partyCount: parties).map { "\($0.label)|\($0.value)" }
        }
        func money(_ amount: Double) -> String { LocalizationHelper.formatCurrency(amount) }
        XCTAssertEqual(rows(.year2026, 5), ["Taraf Sayısı|5"])
        XCTAssertEqual(rows(.year2027, 2), ["Ulaşılan Taraf Sayısı|2"])
        XCTAssertEqual(rows(.year2027, 5), ["Ulaşılan Taraf Sayısı|5", "İlk iki saat|\(money(6_000))",
                                            "Ek taraf (3 × \(money(300)))|\(money(900))"])
        XCTAssertEqual(rows(.year2027, 12).last, "Ek taraf (10 × \(money(300)))|\(money(3_000))")
        XCTAssertEqual(rows(.year2027, 20).last, "Ek taraf (en çok 10 × \(money(300)))|\(money(3_000))")
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            XCTAssertFalse(rows(.year2027, 20).joined().contains("%"), "\(language)")
            XCTAssertFalse(rows(.year2027, 20).joined().contains("result."), "\(language)")
        }
    }

    /// 2,75 % must not look like 2,8 %
    func testRatesKeepTwoDecimals() {
        let shown = Tariff2027().brackets.map { LocalizationHelper.formatRate($0.rate) }
        XCTAssertEqual(shown, ["7", "6,5", "5,5", "4,5", "3,5", "3", "2,75", "2,5", "1,75", "1"])
        XCTAssertEqual(Tariff2026().brackets.map { LocalizationHelper.formatRate($0.rate) }, ["6", "5", "4", "3", "2", "1,5", "1", "0,5"])
    }

    // MARK: - Helpers

    private static func rows(_ table: String) -> [[String]] {
        table.split(separator: "\n").map { row in
            row.split(separator: " ").map { $0.replacingOccurrences(of: "_", with: "") }
        }
    }

    /// Without the noise of the floating point numbers (14.000,000000000002): what the screen shows
    private func kurus(_ amount: Double) -> Double {
        (amount * 100).rounded() / 100
    }

    /// The amount as the field shows it
    private func typed(_ digits: String) -> String {
        var text = digits
        AmountFormatter.format(&text, previous: "")
        return text
    }

    private func note(_ paragraph: String) -> String? {
        switch paragraph {
        case "6/1":
            return "Arabuluculuk Asgari Ücret Tarifesi madde 6/1 uygulandı."
        case "6/3":
            return "Anlaşılan tutar, asgari ücret olan \(LocalizationHelper.formatCurrency(12_000)) tutarından az olduğu için "
                + "ücret \(LocalizationHelper.formatCurrency(9_000)) (madde 6/3)."
        default:
            return nil
        }
    }

    private func consumer(_ amount: String, _ payer: PaymentResponsibility, _ year: TariffYear = .year2027) throws -> ConsumerDisputeResult {
        let form = ConsumerDisputeViewModel(selectedYear: year)
        form.paymentResponsibility = payer
        form.amountText = typed(amount)
        form.calculate()
        return try XCTUnwrap(form.calculationResult, "\(amount) \(payer)")
    }
}
