//
//  LawTextTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// The laws on the Legislation screen are the full official texts, article by article.
/// Compared word by word with mevzuat.gov.tr on 2026-12-26: Law 6325 had summaries before.
final class LawTextTests: XCTestCase {

    /// Articles in order, with the number of their paragraphs
    func testMediationLawIsComplete() throws {
        let law = try XCTUnwrap(LawDocumentContent.content(for: 6325))
        let expected = "1:2 2:1 3:2 4:2 5:5 6:3 7:3 8:1 9:4 10:1 11:1 12:2 13:3 14:1 15:10 16:2 17:4 17/A:3 17/B:6 18:5 "
            + "18/A:20 18/B:5 19:2 20:4 21:3 22:1 23:3 24:1 25:1 26:1 27:1 28:3 29:1 30:1 31:8 32:1 33:2 34:1 35:2 36:1 "
            + "Geçici 1:4 Geçici 2:1 Geçici 3:1 37:1 38:1"
        XCTAssertEqual(law.articles.map { "\($0.number):\($0.paragraphs.count)" }.joined(separator: " "), expected)
    }

    /// Repealed or annulled paragraphs stay in the list: the screen numbers the paragraphs by counting them
    func testRepealedParagraphsKeepTheNumbering() throws {
        let labourCourts = try XCTUnwrap(LawDocumentContent.content(for: 7036)?.articles.first { $0.number == "3" })
        XCTAssertEqual(labourCourts.paragraphs.count, 22)
        XCTAssertTrue(labourCourts.paragraphs[14].hasPrefix("(İptal"))

        let exam = try XCTUnwrap(LawDocumentContent.content(for: 30439)?.articles.first { $0.number == "46" })
        XCTAssertEqual(exam.paragraphs.map { $0.hasPrefix("(Mülga") }, [false, true, true, false, true])
    }
}
