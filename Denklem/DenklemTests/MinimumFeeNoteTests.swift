//
//  MinimumFeeNoteTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// The note "Arabuluculuk Asgari Ücret Tarifesi madde 7/6 (7/7) uygulandı." on the details screens:
/// it names the right paragraph and appears only when the fee really comes from the minimum.
@MainActor
final class MinimumFeeNoteTests: XCTestCase {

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

    private func note(_ paragraph: String) -> String {
        "Arabuluculuk Asgari Ücret Tarifesi madde \(paragraph) uygulandı."
    }

    private func mediation(_ type: DisputeType, _ year: TariffYear, amount: Double) -> CalculationResult {
        TariffCalculator.calculateFee(input: CalculationInput(
            disputeType: type, calculationType: .monetary, agreementStatus: .agreed,
            partyCount: 2, tariffYear: year, disputeAmount: amount))
    }

    /// The paragraph follows the amount the calculation uses, and the official text in the app:
    /// Art. 7/6 names the higher minimum, Art. 7/7 the general one. 2027: Tariff2027LockTests.
    func testParagraphMatchesTheTariff() throws {
        for year in [TariffYear.year2025, .year2026] {
            let tariff = year.getTariffProtocol()
            let document = try XCTUnwrap(TariffDocumentContent.content(for: year.rawValue))
            let paragraphs = try XCTUnwrap(document.articles.first { $0.number == 7 }).paragraphs
            for type in DisputeType.allCases {
                let minimum = tariff.getMinimumFee(for: type.rawValue)
                let paragraph = tariff.minimumFeeRule(for: type.rawValue, agreementAmount: 1).paragraph
                XCTAssertEqual(paragraph,
                               minimum == tariff.minimumFees["commercial"] ? "7/6" : "7/7", "\(year) \(type)")

                let number = try XCTUnwrap(Int(paragraph.dropFirst(2)))
                let printed = LocalizationHelper.formatCurrency(minimum).filter { $0.isNumber || $0 == "." || $0 == "," }
                XCTAssertTrue(paragraphs[number - 1].contains("\(printed) TL'den az olamaz"),
                              "\(year) \(type): \(paragraphs[number - 1])")
            }
        }
    }

    func testMediationFee() {
        // 6 % of 150.000 is exactly 9.000, 6 % of 216.700 is 13.002
        XCTAssertEqual(mediation(.rent, .year2026, amount: 149_000).minimumFeeNote, note("7/7"))
        XCTAssertNil(mediation(.rent, .year2026, amount: 150_000).minimumFeeNote)
        XCTAssertNil(mediation(.rent, .year2026, amount: 151_000).minimumFeeNote)
        XCTAssertEqual(mediation(.commercial, .year2026, amount: 216_000).minimumFeeNote, note("7/6"))
        XCTAssertNil(mediation(.commercial, .year2026, amount: 216_700).minimumFeeNote)
        XCTAssertEqual(mediation(.partnershipDissolution, .year2025, amount: 149_000).minimumFeeNote, note("7/6"))
        XCTAssertNil(mediation(.partnershipDissolution, .year2025, amount: 150_000).minimumFeeNote)
        XCTAssertEqual(mediation(.commercial, .year2026, amount: 216_000).amount, 13_000)
        XCTAssertEqual(mediation(.rent, .year2026, amount: 150_000).amount, 9_000)
    }

    func testReinstatement() {
        func result(_ compensation: Double, _ wage: Double, agreed: Bool = true) -> ReinstatementResult {
            ReinstatementCalculator.calculate(input: ReinstatementInput(
                agreementStatus: agreed ? .agreed : .notAgreed, tariffYear: .year2026, partyCount: 2,
                nonReinstatementCompensation: compensation, idlePeriodWage: wage, otherRights: nil))
        }
        XCTAssertEqual(result(100_000, 40_000).minimumFeeNote, note("7/7"))
        XCTAssertTrue(result(100_000, 40_000).shareText.contains(note("7/7")))
        XCTAssertNil(result(100_000, 50_000).minimumFeeNote)
        XCTAssertFalse(result(100_000, 50_000).shareText.contains(note("7/7")))
        XCTAssertNil(result(0, 0, agreed: false).minimumFeeNote)
    }

    /// Eviction and determination that give exactly the minimum together are not called a minimum fee
    func testTenancy_exactlyTheMinimum() {
        for (year, base, minimum) in [(TariffYear.year2025, 100_000.0, 6_000.0), (.year2026, 150_000, 9_000)] {
            for determination in stride(from: 0.5, to: base, by: 24.5) {
                let result = TenancyCalculator.calculateMediationFee(
                    tariffYear: year, evictionAmount: (base - determination) * 2, determinationAmount: determination)
                XCTAssertEqual(result.totalFee, minimum, accuracy: 0.001)
                XCTAssertNil(result.minimumFeeNote, "\(year) \(determination)")
            }

            let lower = TenancyCalculator.calculateMediationFee(
                tariffYear: year, evictionAmount: base, determinationAmount: base / 2 - 1)
            XCTAssertEqual(lower.minimumFeeNote, note("7/7"), "\(year)")
        }
    }

    /// Each claim separately: the note names the claim, what was calculated and the minimum
    func testTenancy_eachClaim() {
        func notes(_ eviction: Double, _ determination: Double) -> [String]? {
            TenancyCalculator.calculateMediationFee(
                tariffYear: .year2026, evictionAmount: eviction, determinationAmount: determination).separateFees?.minimumFeeNotes
        }
        func text(_ claim: String, _ calculated: Double) -> String {
            "\(claim): Hesaplanan ücret \(LocalizationHelper.formatCurrency(calculated)), asgari ücret "
                + "\(LocalizationHelper.formatCurrency(9_000)) uygulandı (madde 7/7)."
        }
        XCTAssertEqual(notes(500_000, 50_000), [text("Kira Tespiti", 3_000)])
        XCTAssertEqual(notes(100_000, 200_000), [text("Tahliye", 3_000)])
        XCTAssertEqual(notes(100_000, 100_000), [text("Tahliye", 3_000), text("Kira Tespiti", 6_000)])
        XCTAssertEqual(notes(300_000, 150_000), [], "both exactly the minimum")
        XCTAssertEqual(notes(500_000, 200_000), [])
    }

    func testConsumer() {
        guard #available(iOS 26.0, *) else { return }
        for (amount, expected) in [("149.000", note("7/7")), ("150.000", nil), ("151.000", nil)] {
            let form = ConsumerDisputeViewModel(selectedYear: .year2026)
            form.amountText = amount
            form.calculate()
            XCTAssertNotNil(form.calculationResult, amount)
            XCTAssertEqual(form.calculationResult?.minimumFeeNote, expected, amount)
        }
    }

    func testEveryLanguageNamesTheParagraph() {
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            let text = mediation(.commercial, .year2026, amount: 1_000).minimumFeeNote ?? ""
            XCTAssertTrue(text.contains("7/6"), "\(language): \(text)")
            XCTAssertFalse(text.contains("%"), "\(language): \(text)")
        }
    }
}
