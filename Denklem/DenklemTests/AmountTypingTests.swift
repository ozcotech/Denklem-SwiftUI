//
//  AmountTypingTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Typing an amount key by key. A key too many must never change the amount: "1.500,50" and
/// one more "5" became "1.500.505", a thousand times as much. And the decimal key of the keyboard must
/// work in every app language: "1500,50" typed in English became "150,050".
@MainActor
final class AmountTypingTests: XCTestCase {

    private let turkish = Locale(identifier: "tr_TR")
    private let english = Locale(identifier: "en_US")
    private let swedish = Locale(identifier: "sv_SE")

    /// Types key by key, formatted after each one as in the field.
    /// `decimalKey`: the key on the keyboard, when it is not the one of the app language
    private func typed(_ keys: String, after start: String = "", _ locale: Locale, decimalKey: String? = nil) -> String {
        keys.reduce(into: start) { text, key in
            let previous = text
            text.append(key)
            AmountFormatter.format(&text, previous: previous, locale: locale,
                                   decimalKey: decimalKey ?? locale.decimalSeparator)
        }
    }

    func testThirdDecimalDigitIsIgnored() {
        XCTAssertEqual(typed("1500,505", turkish), "1.500,50")
        XCTAssertEqual(typed("1500,50999", turkish), "1.500,50")
        XCTAssertEqual(typed("12,345", turkish), "12,34")
        XCTAssertEqual(typed("0,001", turkish), "0,00")
        XCTAssertEqual(typed("1500.505", english), "1,500.50")
        XCTAssertEqual(typed("1500,505", swedish), "1\u{a0}500,50")
    }

    func testSecondSeparatorIsIgnored() {
        XCTAssertEqual(typed("1500,,50", turkish), "1.500,50")
        XCTAssertEqual(typed("1500,5,0", turkish), "1.500,50")
        XCTAssertEqual(typed("1500,50,", turkish), "1.500,50")
        XCTAssertEqual(typed("1500.5.0", english), "1,500.50")
        XCTAssertEqual(typed("1500,5,0", swedish), "1\u{a0}500,50")
    }

    /// The keyboard follows the region of the iPhone: "," in Türkiye and Sweden, "." in the US
    func testDecimalKeyOfAnotherRegion() {
        XCTAssertEqual(typed("1500,50", english, decimalKey: ","), "1,500.50")
        XCTAssertEqual(typed("1500.50", turkish, decimalKey: "."), "1.500,50")
        XCTAssertEqual(typed("1500.50", swedish, decimalKey: "."), "1\u{a0}500,50")
        XCTAssertEqual(typed("1500,505,7", english, decimalKey: ","), "1,500.50", "surplus keys")
        XCTAssertEqual(typed("1500.505.7", turkish, decimalKey: "."), "1.500,50", "surplus keys")
        XCTAssertEqual(typed(",5", english, decimalKey: ","), "0.5")
        XCTAssertEqual(typed("15008500,5", english, decimalKey: ","), "15,008,500.5")
    }

    /// With a real keyboard the thousand separators can be typed, too
    func testTypedThousandSeparators() {
        XCTAssertEqual(typed("1.500,50", turkish), "1.500,50")
        XCTAssertEqual(typed("1,500.50", english), "1,500.50")
        XCTAssertEqual(typed("15.008.500,50", turkish), "15.008.500,50")
    }

    /// The key can also be typed in the middle, after moving the cursor
    func testKeyInTheMiddle() {
        func insert(_ text: String) -> String {
            var text = text
            AmountFormatter.format(&text, previous: "1.500,50", locale: turkish, decimalKey: ",")
            return text
        }
        XCTAssertEqual(insert("1.500,570"), "1.500,50", "third decimal digit")
        XCTAssertEqual(insert("1,.500,50"), "1.500,50", "second separator")
        XCTAssertEqual(insert("1.5700,50"), "15.700,50", "one more digit in front is fine")
        XCTAssertEqual(insert("1.500,5077"), "1.500,50", "two keys at once")
    }

    /// What worked before still works: normal amounts, deleting, and pasted amounts with
    /// separators of another language
    func testOtherChangesStayTheSame() {
        XCTAssertEqual(typed("15008500,50", turkish), "15.008.500,50")
        XCTAssertEqual(typed("15008500.50", english), "15,008,500.50")
        XCTAssertEqual(typed("1500,5", turkish), "1.500,5")
        XCTAssertEqual(typed("5", after: "1.500,", turkish), "1.500,5")

        let changes = [
            ("1.500,50", "1.500,5", "1.500,5"), ("1.500,5", "1.500,", "1.500,"), ("1.500,", "1.500", "1.500"),
            ("1.500", "1.50", "150"), ("1.500,50", "", ""),
            ("", "1,500,000", "1.500.000"), ("", "1,500", "1.500"), ("", "1.500,50", "1.500,50"),
            ("12,50", "1,500,000", "1.500.000")
        ]
        for (previous, text, expected) in changes {
            var result = text
            AmountFormatter.format(&result, previous: previous, locale: turkish, decimalKey: ",")
            XCTAssertEqual(result, expected, "'\(previous)' -> '\(text)'")

            // Except for the ignored keys, the previous text plays no part
            var without = text
            AmountFormatter.format(&without, locale: turkish)
            XCTAssertEqual(result, without, "'\(previous)' -> '\(text)'")
        }
    }
}
