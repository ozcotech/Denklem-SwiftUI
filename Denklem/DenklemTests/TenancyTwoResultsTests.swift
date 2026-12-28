//
//  TenancyTwoResultsTests.swift
//  DenklemTests
//
//  Created by ozkan on 27.12.2026.
//

import PDFKit
import XCTest
@testable import Denklem

/// Eviction and determination of the rent agreed together: both results are explained, in every
/// language, and the article opens at the passage about this question.
@available(iOS 26.0, *)
@MainActor
final class TenancyTwoResultsTests: XCTestCase {

    private var languageBefore: SupportedLanguage?

    override func setUp() async throws {
        languageBefore = LocaleManager.shared.currentLanguage
    }

    override func tearDown() async throws {
        if let languageBefore {
            LocaleManager.shared.setLanguage(languageBefore)
        }
    }

    private func result(_ eviction: Double?, _ determination: Double?) -> TenancyMediationFeeResult {
        TenancyCalculator.calculateMediationFee(
            tariffYear: .year2026, evictionAmount: eviction, determinationAmount: determination)
    }

    func testSharedText() {
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)

            let two = result(500_000, 50_000).shareText
            for amount in [18_000.0, 24_000, 15_000, 9_000, 3_000, 250_000, 50_000, 300_000, 500_000] {
                XCTAssertTrue(two.contains(LocalizationHelper.formatCurrency(amount)), "\(language) \(amount): \(two)")
            }
            for text in [LocalizationKeys.RentSpecial.readingsNote.localized, LocalizationKeys.RentSpecial.readingTotalSource.localized,
                         LocalizationKeys.RentSpecial.readingSeparateSource.localized("6/1")] {
                XCTAssertTrue(two.contains(text), "\(language) \(text)")
            }

            // One claim, or both readings with the same fee: nothing about two results
            for one in [result(500_000, nil), result(nil, 50_000), result(600_000, 200_000)] {
                XCTAssertNil(one.differingSeparateFees)
                XCTAssertFalse(one.shareText.contains(LocalizationKeys.Result.twoViewsTitle.localized), one.shareText)
            }
            XCTAssertFalse(two.contains("rent_special"), two)
            XCTAssertFalse(two.contains("%"), two)
        }
    }

    func testArticleOpensAtThePassage() throws {
        let pdf = LegalPDF.tenancyFeeArticle
        let document = try XCTUnwrap(PDFDocument(url: try XCTUnwrap(pdf.url)))
        XCTAssertEqual(document.pageCount, 15)
        let passage = try XCTUnwrap(pdf.selection(in: document))
        XCTAssertEqual(passage.pages.map { document.index(for: $0) + 1 }, [12])
        let text = try XCTUnwrap(passage.string)
        XCTAssertTrue(text.contains("tahliye talebi"), text)
        XCTAssertTrue((100...1_500).contains(text.count), "\(text.count): \(text)")
    }

    func testConsumerOpinionIsInTheApp() throws {
        let document = PDFDocument(url: try XCTUnwrap(LegalPDF.consumerDisputeOpinion.url))
        XCTAssertGreaterThan(try XCTUnwrap(document).pageCount, 0)
    }
}
