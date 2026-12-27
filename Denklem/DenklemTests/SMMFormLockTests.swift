//
//  SMMFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks the results of the SMM form (freelance receipt): what is typed on the screen leads to these values.
/// The expected values come from a separate calculation of the rules, not from the app: VAT 20 % of the gross fee,
/// withholding 20 % of the gross fee and only for a legal person, net = gross - withholding,
/// collected = gross + VAT - withholding.
@available(iOS 26.0, *)
@MainActor
final class SMMFormLockTests: XCTestCase {

    /// Typed amount, calculation type (VAT and withholding included "+" or excluded "-"), then gross fee, withholding,
    /// net fee, VAT and collected amount: first the real person, then the legal person
    private static let table = """
        0.01 vat+wh+ 0.01 0.00 0.01 0.00 0.01 0.01 0.00 0.01 0.00 0.01
        0.01 vat+wh- 0.01 0.00 0.01 0.00 0.01 0.01 0.00 0.01 0.00 0.01
        0.01 vat-wh+ 0.01 0.00 0.01 0.00 0.01 0.01 0.00 0.01 0.00 0.01
        0.01 vat-wh- 0.01 0.00 0.01 0.00 0.01 0.01 0.00 0.01 0.00 0.01
        1 vat+wh+ 0.83 0.00 0.83 0.17 1.00 0.83 0.17 0.67 0.17 0.83
        1 vat+wh- 0.83 0.00 0.83 0.17 1.00 1.00 0.20 0.80 0.20 1.00
        1 vat-wh+ 1.00 0.00 1.00 0.20 1.20 1.00 0.20 0.80 0.20 1.00
        1 vat-wh- 1.00 0.00 1.00 0.20 1.20 1.25 0.25 1.00 0.25 1.25
        99.99 vat+wh+ 83.33 0.00 83.33 16.67 99.99 83.33 16.67 66.66 16.67 83.33
        99.99 vat+wh- 83.33 0.00 83.33 16.67 99.99 99.99 20.00 79.99 20.00 99.99
        99.99 vat-wh+ 99.99 0.00 99.99 20.00 119.99 99.99 20.00 79.99 20.00 99.99
        99.99 vat-wh- 99.99 0.00 99.99 20.00 119.99 124.99 25.00 99.99 25.00 124.99
        785 vat+wh+ 654.17 0.00 654.17 130.83 785.00 654.17 130.83 523.33 130.83 654.17
        785 vat+wh- 654.17 0.00 654.17 130.83 785.00 785.00 157.00 628.00 157.00 785.00
        785 vat-wh+ 785.00 0.00 785.00 157.00 942.00 785.00 157.00 628.00 157.00 785.00
        785 vat-wh- 785.00 0.00 785.00 157.00 942.00 981.25 196.25 785.00 196.25 981.25
        1000 vat+wh+ 833.33 0.00 833.33 166.67 1000.00 833.33 166.67 666.67 166.67 833.33
        1000 vat+wh- 833.33 0.00 833.33 166.67 1000.00 1000.00 200.00 800.00 200.00 1000.00
        1000 vat-wh+ 1000.00 0.00 1000.00 200.00 1200.00 1000.00 200.00 800.00 200.00 1000.00
        1000 vat-wh- 1000.00 0.00 1000.00 200.00 1200.00 1250.00 250.00 1000.00 250.00 1250.00
        2260 vat+wh+ 1883.33 0.00 1883.33 376.67 2260.00 1883.33 376.67 1506.67 376.67 1883.33
        2260 vat+wh- 1883.33 0.00 1883.33 376.67 2260.00 2260.00 452.00 1808.00 452.00 2260.00
        2260 vat-wh+ 2260.00 0.00 2260.00 452.00 2712.00 2260.00 452.00 1808.00 452.00 2260.00
        2260 vat-wh- 2260.00 0.00 2260.00 452.00 2712.00 2825.00 565.00 2260.00 565.00 2825.00
        4520 vat+wh+ 3766.67 0.00 3766.67 753.33 4520.00 3766.67 753.33 3013.33 753.33 3766.67
        4520 vat+wh- 3766.67 0.00 3766.67 753.33 4520.00 4520.00 904.00 3616.00 904.00 4520.00
        4520 vat-wh+ 4520.00 0.00 4520.00 904.00 5424.00 4520.00 904.00 3616.00 904.00 4520.00
        4520 vat-wh- 4520.00 0.00 4520.00 904.00 5424.00 5650.00 1130.00 4520.00 1130.00 5650.00
        4920 vat+wh+ 4100.00 0.00 4100.00 820.00 4920.00 4100.00 820.00 3280.00 820.00 4100.00
        4920 vat+wh- 4100.00 0.00 4100.00 820.00 4920.00 4920.00 984.00 3936.00 984.00 4920.00
        4920 vat-wh+ 4920.00 0.00 4920.00 984.00 5904.00 4920.00 984.00 3936.00 984.00 4920.00
        4920 vat-wh- 4920.00 0.00 4920.00 984.00 5904.00 6150.00 1230.00 4920.00 1230.00 6150.00
        6400 vat+wh+ 5333.33 0.00 5333.33 1066.67 6400.00 5333.33 1066.67 4266.67 1066.67 5333.33
        6400 vat+wh- 5333.33 0.00 5333.33 1066.67 6400.00 6400.00 1280.00 5120.00 1280.00 6400.00
        6400 vat-wh+ 6400.00 0.00 6400.00 1280.00 7680.00 6400.00 1280.00 5120.00 1280.00 6400.00
        6400 vat-wh- 6400.00 0.00 6400.00 1280.00 7680.00 8000.00 1600.00 6400.00 1600.00 8000.00
        9000 vat+wh+ 7500.00 0.00 7500.00 1500.00 9000.00 7500.00 1500.00 6000.00 1500.00 7500.00
        9000 vat+wh- 7500.00 0.00 7500.00 1500.00 9000.00 9000.00 1800.00 7200.00 1800.00 9000.00
        9000 vat-wh+ 9000.00 0.00 9000.00 1800.00 10800.00 9000.00 1800.00 7200.00 1800.00 9000.00
        9000 vat-wh- 9000.00 0.00 9000.00 1800.00 10800.00 11250.00 2250.00 9000.00 2250.00 11250.00
        13000 vat+wh+ 10833.33 0.00 10833.33 2166.67 13000.00 10833.33 2166.67 8666.67 2166.67 10833.33
        13000 vat+wh- 10833.33 0.00 10833.33 2166.67 13000.00 13000.00 2600.00 10400.00 2600.00 13000.00
        13000 vat-wh+ 13000.00 0.00 13000.00 2600.00 15600.00 13000.00 2600.00 10400.00 2600.00 13000.00
        13000 vat-wh- 13000.00 0.00 13000.00 2600.00 15600.00 16250.00 3250.00 13000.00 3250.00 16250.00
        24000 vat+wh+ 20000.00 0.00 20000.00 4000.00 24000.00 20000.00 4000.00 16000.00 4000.00 20000.00
        24000 vat+wh- 20000.00 0.00 20000.00 4000.00 24000.00 24000.00 4800.00 19200.00 4800.00 24000.00
        24000 vat-wh+ 24000.00 0.00 24000.00 4800.00 28800.00 24000.00 4800.00 19200.00 4800.00 24000.00
        24000 vat-wh- 24000.00 0.00 24000.00 4800.00 28800.00 30000.00 6000.00 24000.00 6000.00 30000.00
        33333.33 vat+wh+ 27777.78 0.00 27777.78 5555.56 33333.33 27777.78 5555.56 22222.22 5555.56 27777.78
        33333.33 vat+wh- 27777.78 0.00 27777.78 5555.56 33333.33 33333.33 6666.67 26666.66 6666.67 33333.33
        33333.33 vat-wh+ 33333.33 0.00 33333.33 6666.67 40000.00 33333.33 6666.67 26666.66 6666.67 33333.33
        33333.33 vat-wh- 33333.33 0.00 33333.33 6666.67 40000.00 41666.66 8333.33 33333.33 8333.33 41666.66
        54678.90 vat+wh+ 45565.75 0.00 45565.75 9113.15 54678.90 45565.75 9113.15 36452.60 9113.15 45565.75
        54678.90 vat+wh- 45565.75 0.00 45565.75 9113.15 54678.90 54678.90 10935.78 43743.12 10935.78 54678.90
        54678.90 vat-wh+ 54678.90 0.00 54678.90 10935.78 65614.68 54678.90 10935.78 43743.12 10935.78 54678.90
        54678.90 vat-wh- 54678.90 0.00 54678.90 10935.78 65614.68 68348.63 13669.73 54678.90 13669.73 68348.63
        100000 vat+wh+ 83333.33 0.00 83333.33 16666.67 100000.00 83333.33 16666.67 66666.67 16666.67 83333.33
        100000 vat+wh- 83333.33 0.00 83333.33 16666.67 100000.00 100000.00 20000.00 80000.00 20000.00 100000.00
        100000 vat-wh+ 100000.00 0.00 100000.00 20000.00 120000.00 100000.00 20000.00 80000.00 20000.00 100000.00
        100000 vat-wh- 100000.00 0.00 100000.00 20000.00 120000.00 125000.00 25000.00 100000.00 25000.00 125000.00
        415370.01 vat+wh+ 346141.68 0.00 346141.68 69228.34 415370.01 346141.68 69228.34 276913.34 69228.34 346141.68
        415370.01 vat+wh- 346141.68 0.00 346141.68 69228.34 415370.01 415370.01 83074.00 332296.01 83074.00 415370.01
        415370.01 vat-wh+ 415370.01 0.00 415370.01 83074.00 498444.01 415370.01 83074.00 332296.01 83074.00 415370.01
        415370.01 vat-wh- 415370.01 0.00 415370.01 83074.00 498444.01 519212.51 103842.50 415370.01 103842.50 519212.51
        1234567.89 vat+wh+ 1028806.58 0.00 1028806.58 205761.32 1234567.89 1028806.58 205761.32 823045.26 205761.32 1028806.58
        1234567.89 vat+wh- 1028806.58 0.00 1028806.58 205761.32 1234567.89 1234567.89 246913.58 987654.31 246913.58 1234567.89
        1234567.89 vat-wh+ 1234567.89 0.00 1234567.89 246913.58 1481481.47 1234567.89 246913.58 987654.31 246913.58 1234567.89
        1234567.89 vat-wh- 1234567.89 0.00 1234567.89 246913.58 1481481.47 1543209.86 308641.97 1234567.89 308641.97 1543209.86
        7200000 vat+wh+ 6000000.00 0.00 6000000.00 1200000.00 7200000.00 6000000.00 1200000.00 4800000.00 1200000.00 6000000.00
        7200000 vat+wh- 6000000.00 0.00 6000000.00 1200000.00 7200000.00 7200000.00 1440000.00 5760000.00 1440000.00 7200000.00
        7200000 vat-wh+ 7200000.00 0.00 7200000.00 1440000.00 8640000.00 7200000.00 1440000.00 5760000.00 1440000.00 7200000.00
        7200000 vat-wh- 7200000.00 0.00 7200000.00 1440000.00 8640000.00 9000000.00 1800000.00 7200000.00 1800000.00 9000000.00
        99999999.99 vat+wh+ 83333333.33 0.00 83333333.33 16666666.67 99999999.99 83333333.33 16666666.67 66666666.66 16666666.67 83333333.33
        99999999.99 vat+wh- 83333333.33 0.00 83333333.33 16666666.67 99999999.99 99999999.99 20000000.00 79999999.99 20000000.00 99999999.99
        99999999.99 vat-wh+ 99999999.99 0.00 99999999.99 20000000.00 119999999.99 99999999.99 20000000.00 79999999.99 20000000.00 99999999.99
        99999999.99 vat-wh- 99999999.99 0.00 99999999.99 20000000.00 119999999.99 124999999.99 25000000.00 99999999.99 25000000.00 124999999.99
        999999999 vat+wh+ 833333332.50 0.00 833333332.50 166666666.50 999999999.00 833333332.50 166666666.50 666666666.00 166666666.50 833333332.50
        999999999 vat+wh- 833333332.50 0.00 833333332.50 166666666.50 999999999.00 999999999.00 199999999.80 799999999.20 199999999.80 999999999.00
        999999999 vat-wh+ 999999999.00 0.00 999999999.00 199999999.80 1199999998.80 999999999.00 199999999.80 799999999.20 199999999.80 999999999.00
        999999999 vat-wh- 999999999.00 0.00 999999999.00 199999999.80 1199999998.80 1249999998.75 249999999.75 999999999.00 249999999.75 1249999998.75
        """

    private static let types: [String: SMMCalculationType] = [
        "vat+wh+": .vatIncludedWithholdingIncluded, "vat+wh-": .vatIncludedWithholdingExcluded,
        "vat-wh+": .vatExcludedWithholdingIncluded, "vat-wh-": .vatExcludedWithholdingExcluded
    ]

    private var languageBefore: SupportedLanguage!

    override func setUp() async throws {
        languageBefore = LocaleManager.shared.currentLanguage
        LocaleManager.shared.setLanguage(.turkish)
    }

    override func tearDown() async throws {
        LocaleManager.shared.setLanguage(languageBefore)
    }

    func testBothPersonsForEveryType() throws {
        let rows = Self.table.split(separator: "\n").map { $0.split(separator: " ").map(String.init) }
        XCTAssertEqual(rows.count, 80)
        for row in rows {
            let type = try XCTUnwrap(Self.types[row[1]])
            let form = makeForm(row[0].replacingOccurrences(of: ".", with: ","), type)
            form.calculate()
            let result = try XCTUnwrap(form.calculationResult, "\(row)")
            XCTAssertEqual(result.input.calculationType, type)
            let values = amounts(result.realPersonResult) + amounts(result.legalPersonResult)
            for (value, text) in zip(values, row.dropFirst(2)) {
                XCTAssertEqual(value, try XCTUnwrap(Double(text)), accuracy: 0.0051, "\(row)")
            }
            XCTAssertEqual(values.count, row.count - 2)
        }
    }

    /// One form answers again and again: the last answers count, nothing stays from the ones before
    func testSwitchingOnOneForm() throws {
        let form = makeForm("4520", .vatIncludedWithholdingIncluded)
        func collected() throws -> [Double] {
            form.calculate()
            let result = try XCTUnwrap(form.calculationResult)
            return [result.realPersonResult, result.legalPersonResult].map { ($0.tahsilEdilecekTutar * 100).rounded() / 100 }
        }
        XCTAssertEqual(try collected(), [4_520, 3_766.67])
        form.selectedCalculationType = .vatExcludedWithholdingExcluded
        XCTAssertEqual(try collected(), [5_424, 5_650])
        form.selectedCalculationType = .vatExcludedWithholdingIncluded
        XCTAssertEqual(try collected(), [5_424, 4_520])
        form.amountText = ""
        type("12000", into: form)
        form.selectedCalculationType = .vatIncludedWithholdingExcluded
        XCTAssertEqual(try collected(), [12_000, 12_000])
    }

    /// The same amount typed digit by digit in the three number formats
    func testNumberFormats() throws {
        let cases: [(SupportedLanguage, String, String)] = [
            (.turkish, "54678,90", "54.678,90"),
            (.english, "54678.90", "54,678.90"),
            (.swedish, "54678,90", "54\u{a0}678,90")
        ]
        for (language, typed, shown) in cases {
            LocaleManager.shared.setLanguage(language)
            let form = makeForm(typed, .vatIncludedWithholdingIncluded)
            XCTAssertEqual(form.amountText, shown, "\(language)")
            form.calculate()
            let result = try XCTUnwrap(form.calculationResult, "\(language)")
            XCTAssertEqual(result.legalPersonResult.tahsilEdilecekTutar, 45_565.75, accuracy: 0.001, "\(language)")
        }
    }

    func testNoAmountNoResult() {
        let form = makeForm("", .vatIncludedWithholdingIncluded)
        XCTAssertFalse(form.isCalculateButtonEnabled)
        form.calculate()
        XCTAssertNil(form.calculationResult)
        XCTAssertNotNil(form.errorMessage)
    }

    // MARK: - Helpers

    private func amounts(_ person: SMMPersonResult) -> [Double] {
        [person.brutFee, person.stopaj, person.netFee, person.kdv, person.tahsilEdilecekTutar]
    }

    private func makeForm(_ amount: String, _ calculationType: SMMCalculationType) -> SMMCalculationViewModel {
        let form = SMMCalculationViewModel()
        form.selectedCalculationType = calculationType
        type(amount, into: form)
        return form
    }

    /// Types like a user: one character at a time, formatted after each one as on the screen
    private func type(_ text: String, into form: SMMCalculationViewModel) {
        for character in text {
            let before = form.amountText
            form.amountText = before + String(character)
            form.formatAmountInput(previous: before)
        }
    }
}
