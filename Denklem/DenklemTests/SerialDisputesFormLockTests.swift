//
//  SerialDisputesFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks the results of the Serial Disputes form: what is typed on the screen leads to these values.
/// Tariff Art. 7/4: number of files x fee per file. The fees are written down here from the official tariffs.
@available(iOS 26.0, *)
@MainActor
final class SerialDisputesFormLockTests: XCTestCase {

    private static let feesPerFile: [(year: TariffYear, type: SerialDisputesConstants.DisputeType, fee: Double)] = [
        (.year2025, .commercial, 5_000),
        (.year2025, .nonCommercial, 4_000),
        (.year2026, .commercial, 7_500),
        (.year2026, .nonCommercial, 6_000)
    ]

    /// Types the text digit by digit, like on the keyboard
    private func makeForm(_ typed: String, _ year: TariffYear, _ type: SerialDisputesConstants.DisputeType) -> SerialDisputesViewModel {
        let form = SerialDisputesViewModel(selectedYear: year)
        form.selectedDisputeType = type
        for character in typed {
            form.fileCountText += String(character)
            form.formatFileCountInput()
        }
        return form
    }

    func testFees() throws {
        for (year, type, fee) in Self.feesPerFile {
            for files in [1, 2, 9, 10, 11, 12, 15, 99, 100, 250, 999, 1_000] {
                let form = makeForm(String(files), year, type)
                form.calculate()
                let label = "\(files) \(type) \(year)"
                let result = try XCTUnwrap(form.calculationResult, label)
                XCTAssertEqual(result.totalFee, Double(files) * fee, label)
                XCTAssertEqual(result.feePerFile, fee, label)
                XCTAssertEqual(result.fileCount, files, label)
                XCTAssertEqual(result.disputeType, type, label)
                XCTAssertEqual(result.tariffYear, year.rawValue, label)
                XCTAssertNil(form.errorMessage, label)
            }
        }
    }

    /// Without a number from 1 to 1000 there is no fee
    func testNoFeeOutsideTheLimits() {
        for typed in ["", "0", "1001", "9999", "abc"] {
            let form = makeForm(typed, .year2026, .commercial)
            form.calculate()
            XCTAssertNil(form.calculationResult, "'\(typed)'")
            XCTAssertNotNil(form.errorMessage, "'\(typed)'")
        }
    }

    /// Only digits, four at most
    func testTypedCharacters() {
        for (typed, text) in [("12a", "12"), ("1.000", "1000"), ("1 5", "15"), ("12345", "1234"), ("-7", "7")] {
            XCTAssertEqual(makeForm(typed, .year2026, .commercial).fileCountText, text, "'\(typed)'")
        }
    }
}
