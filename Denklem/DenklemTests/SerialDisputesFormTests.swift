//
//  SerialDisputesFormTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Behavior of the Serial Disputes form around the calculation: when the Calculate button is ready,
/// what is marked as missing, and that the fee on the screen always belongs to the answers above it.
@available(iOS 26.0, *)
@MainActor
final class SerialDisputesFormTests: XCTestCase {

    private func makeForm(_ files: String = "") -> SerialDisputesViewModel {
        let form = SerialDisputesViewModel(selectedYear: .year2026)
        form.fileCountText = files
        return form
    }

    func testCalculateButton() {
        for (files, isReady) in [("", false), ("0", false), ("1", true), ("12", true), ("1000", true), ("1001", false)] {
            XCTAssertEqual(makeForm(files).isCalculateButtonEnabled, isReady, "'\(files)'")
        }
    }

    /// The orange mark comes with a tap on the gray button and goes with a usable number
    func testMissingFileCountIsMarked() {
        let form = makeForm()
        XCTAssertFalse(form.isFileCountMissing)
        form.markMissingAnswers()
        XCTAssertTrue(form.isFileCountMissing)
        form.selectedDisputeType = .nonCommercial
        XCTAssertTrue(form.isFileCountMissing)
        form.fileCountText = "12"
        XCTAssertFalse(form.isFileCountMissing)
        form.fileCountText = "1001"
        XCTAssertTrue(form.isFileCountMissing)
    }

    /// No 0 at the start: "05" is 5
    func testZeroAtTheStart() {
        for (typed, text) in [("0", ""), ("05", "5"), ("010", "10"), ("100", "100")] {
            let form = makeForm(typed)
            form.formatFileCountInput()
            XCTAssertEqual(form.fileCountText, text, "'\(typed)'")
        }
    }

    /// Once there is a fee, every answer updates it without another tap on Calculate
    func testAnswersUpdateTheFee() throws {
        let form = makeForm("12")
        form.calculate()
        XCTAssertFalse(form.showResult, "the details open with a tap on the fee")
        let steps: [(change: (SerialDisputesViewModel) -> Void, fee: Double)] = [
            ({ _ in }, 90_000),
            ({ $0.fileCountText = "13" }, 97_500),
            ({ $0.selectedDisputeType = .nonCommercial }, 78_000),
            ({ $0.selectedYear = .year2025 }, 52_000),
            ({ $0.fileCountText = "12" }, 48_000),
            ({ $0.selectedDisputeType = .commercial }, 60_000),
            ({ $0.selectedYear = .year2026 }, 90_000)
        ]
        for (index, step) in steps.enumerated() {
            step.change(form)
            XCTAssertEqual(try XCTUnwrap(form.calculationResult, "step \(index)").totalFee, step.fee, "step \(index)")
        }
    }

    /// Without a usable number no old fee stays, and without a first tap on Calculate none appears
    func testNoFeeWithoutAnswerOrButton() {
        let form = makeForm("12")
        form.selectedDisputeType = .nonCommercial
        form.selectedYear = .year2025
        XCTAssertNil(form.calculationResult)
        form.calculate()
        form.showResult = true
        form.fileCountText = "1001"
        XCTAssertNil(form.calculationResult)
        XCTAssertFalse(form.showResult)
        XCTAssertNil(form.errorMessage)
    }
}
