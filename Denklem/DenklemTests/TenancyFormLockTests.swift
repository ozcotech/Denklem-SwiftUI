//
//  TenancyFormLockTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// Locks what the Tenancy screen calculates, from the typed text to the fee.
///
/// The expected values were recorded from the code at 9ef9c60, before the redesign of the form
/// (2026-12-26), and compared with a separate calculation from the two tariffs. A redesign must never
/// change them: when a test here fails, the screen is wrong, not the table.
///
/// One change was decided on 2026-12-27: the mediation fee of both claims together has two results, on the
/// total and for each claim (Documentation/CALCULATION_RULES.md). Those values come from a separate
/// calculation from the text of the tariff.
@available(iOS 26.0, *)
@MainActor
final class TenancyFormLockTests: XCTestCase {

    private typealias FeeMode = TenancyCalculationConstants.TenancyFeeMode

    // MARK: - Recorded Values

    // Eviction, determination ("-": not chosen), then the fees. Mediation: 2025, 2026; with both claims
    // the fee on the total | the sum of a fee for each claim. Attorney: 2025, 2026, 2027; with both claims
    // the two fees the screen shows. "m": marked as minimum fee.
    // The amounts are at, one lira above and around every border of the five tariffs.
    private static let mediationYears: [TariffYear] = [.year2025, .year2026]
    private static let attorneyYears: [AttorneyFeeTariffYear] = [.year2025, .year2026, .year2027]

    private static let fees = """
        - 1 6000.00m 9000.00m 18000.00m 30000.00m 40000.00m
        - 1_000 6000.00m 9000.00m 18000.00m 30000.00m 40000.00m
        - 99_999 6000.00m 9000.00m 18000.00m 30000.00m 40000.00m
        - 100_000 6000.00 9000.00m 18000.00m 30000.00m 40000.00m
        - 112_499 6749.94 9000.00m 18000.00m 30000.00m 40000.00m
        - 112_500 6750.00 9000.00m 18000.00 30000.00m 40000.00m
        - 112_501 6750.06 9000.00m 18000.16 30000.00m 40000.00m
        - 150_001 9000.06 9000.06 24000.16 30000.00m 40000.00m
        - 187_499 11249.94 11249.94 29999.84 30000.00m 40000.00m
        - 187_500 11250.00 11250.00 30000.00 30000.00 40000.00m
        - 187_501 11250.06 11250.06 30000.16 30000.16 40000.00m
        - 249_999 14999.94 14999.94 39999.84 39999.84 40000.00m
        - 250_000 15000.00 15000.00 40000.00 40000.00 40000.00
        - 250_001 15000.06 15000.06 40000.16 40000.16 40000.16
        1 - 6000.00m 9000.00m 18000.00m 30000.00m 40000.00m
        199_999 - 6000.00m 9000.00m 31999.84 31999.84 40000.00m
        200_001 - 6000.03 9000.00m 32000.16 32000.16 40000.00m
        300_002 - 9000.06 9000.06 48000.32 48000.32 48000.32
        250_000 - 7500.00 9000.00m 40000.00 40000.00 40000.00
        - 300_000 18000.00 18000.00 48000.00 48000.00 48000.00
        - 400_001 23000.05 24000.06 64000.15 64000.16 64000.16
        - 600_000 33000.00 36000.00 94000.00 96000.00 96000.00
        - 780_001 42000.04 45000.05 121000.15 123000.15 124800.16
        - 800_000 42800.00 46000.00 124000.00 126000.00 128000.00
        - 1_200_001 58800.04 66000.05 180000.14 186000.14 188000.15
        - 1_560_000 73200.00 84000.00 230400.00 236400.00 242000.00
        - 1_600_001 74400.03 85600.04 236000.11 242000.14 248000.14
        - 2_400_000 98400.00 117600.00 324000.00 354000.00 360000.00
        - 2_800_001 110400.03 133600.04 368000.08 406000.13 416000.14
        - 3_120_000 120000.00 146400.00 393600.00 447600.00 460800.00
        - 3_200_001 121600.02 148800.03 400000.08 458000.13 472000.13
        - 3_600_000 129600.00 160800.00 432000.00 510000.00 524000.00
        - 4_400_001 145600.02 184800.03 496000.05 598000.11 628000.13
        - 4_800_000 153600.00 196800.00 516000.00 642000.00 680000.00
        - 5_400_001 165600.02 214800.03 546000.05 708000.08 746000.11
        - 6_240_000 182400.00 240000.00 588000.00 775200.00 838400.00
        - 6_400_001 185600.02 243200.02 596000.03 788000.08 856000.11
        - 7_200_000 201600.00 259200.00 620000.00 852000.00 944000.00
        - 7_800_001 213600.02 271200.02 638000.03 900000.05 992000.08
        - 8_800_000 228600.00 291200.00 668000.00 950000.00 1072000.00
        - 10_400_001 252600.02 323200.02 700000.02 1030000.05 1200000.05
        - 10_800_000 258600.00 331200.00 708000.00 1050000.00 1220000.00
        - 11_600_001 270600.02 347200.02 724000.01 1074000.03 1260000.05
        - 14_040_000 307200.00 396000.00 748400.00 1147200.00 1382000.00
        - 14_400_001 310800.01 403200.02 752000.01 1158000.02 1400000.03
        - 15_600_000 322800.00 427200.00 764000.00 1182000.00 1436000.00
        - 18_600_001 352800.01 472200.02 794000.01 1242000.01 1526000.03
        - 19_200_000 358800.00 481200.00 800000.00 1248000.00 1544000.00
        - 24_800_001 414800.01 565200.02 856000.01 1304000.01 1656000.01
        - 26_520_000 432000.00 591000.00 873200.00 1321200.00 1673200.00
        - 28_080_001 439800.01 614400.01 888800.01 1336800.01 1688800.01
        - 53_040_000 564600.00 864000.00 1138400.00 1586400.00 1938400.00
        600_000 - 18000.00 18000.00 94000.00 96000.00 96000.00
        1_200_002 - 33000.05 36000.05 180000.28 186000.28 188000.30
        1_560_000 - 42000.00 45000.00 230400.00 236400.00 242000.00
        3_120_002 - 73200.03 84000.04 393600.16 447600.26 460800.28
        6_240_000 - 120000.00 146400.00 588000.00 775200.00 838400.00
        12_480_002 - 182400.02 240000.02 732800.02 1100400.06 1304000.10
        15_600_000 - 213600.00 271200.00 764000.00 1182000.00 1436000.00
        28_080_002 - 307200.01 396000.02 888800.02 1336800.02 1688800.02
        31_200_000 - 322800.00 427200.00 920000.00 1368000.00 1720000.00
        53_040_002 - 432000.01 591000.02 1138400.02 1586400.02 1938400.02
        56_160_000 - 439800.00 614400.00 1169600.00 1617600.00 1969600.00
        106_080_002 - 564600.01 864000.01 1668800.02 2116800.02 2468800.02
        400_001 - 12000.03 12000.03 64000.15 64000.16 64000.16
        800_001 - 23000.03 24000.03 124000.14 126000.15 128000.15
        1_200_000 - 33000.00 36000.00 180000.00 186000.00 188000.00
        1_600_001 - 42800.02 46000.03 236000.11 242000.14 248000.14
        2_400_000 - 58800.00 66000.00 324000.00 354000.00 360000.00
        2_800_001 - 66800.02 76000.02 368000.08 406000.13 416000.14
        3_200_000 - 74400.00 85600.00 400000.00 458000.00 472000.00
        3_600_001 - 80400.01 93600.02 432000.08 510000.11 524000.13
        4_400_000 - 92400.00 109600.00 496000.00 598000.00 628000.00
        4_800_001 - 98400.01 117600.02 516000.05 642000.11 680000.11
        5_400_000 - 107400.00 129600.00 546000.00 708000.00 746000.00
        6_400_001 - 121600.01 148800.02 596000.03 788000.08 856000.11
        7_200_000 - 129600.00 160800.00 620000.00 852000.00 944000.00
        7_800_001 - 135600.01 169800.02 638000.03 900000.05 992000.08
        8_800_000 - 145600.00 184800.00 668000.00 950000.00 1072000.00
        10_400_001 - 161600.01 208800.02 700000.02 1030000.05 1200000.05
        10_800_000 - 165600.00 214800.00 708000.00 1050000.00 1220000.00
        11_600_001 - 173600.01 226800.02 724000.01 1074000.03 1260000.05
        14_400_000 - 201600.00 259200.00 752000.00 1158000.00 1400000.00
        18_600_001 - 236100.01 301200.01 794000.01 1242000.01 1526000.03
        19_200_000 - 240600.00 307200.00 800000.00 1248000.00 1544000.00
        24_800_001 - 282600.01 363200.01 856000.01 1304000.01 1656000.01
        600_000 53_040_000 566100.00|582600.00 865500.00|882000.00 94000.00+1138400.00 96000.00+1586400.00 96000.00+1938400.00
        1_200_002 26_520_001 435000.01|465000.05 600000.03|627000.07 180000.28+873200.01 186000.28+1321200.01 188000.30+1673200.01
        1_600_000 19_200_000 366800.00|401600.00 493200.00|527200.00 236000.00+800000.00 242000.00+1248000.00 248000.00+1544000.00
        3_120_002 15_600_001 338400.02|396000.04 450600.03|511200.05 393600.16+764000.01 447600.26+1182000.02 460800.28+1436000.03
        4_800_000 14_040_000 331200.00|405600.00 439800.00|513600.00 516000.00+748400.00 642000.00+1147200.00 680000.00+1382000.00
        6_240_002 10_800_001 305400.03|378600.04 393600.04|477600.05 588000.10+708000.02 775200.16+1050000.03 838400.22+1220000.05
        7_200_000 8_800_000 282600.00|358200.00 363200.00|452000.00 620000.00+668000.00 852000.00+950000.00 944000.00+1072000.00
        9_600_002 7_200_001 276600.03|355200.04 355200.04|456000.05 684000.04+620000.03 990000.10+852000.08 1136000.16+944000.08
        12_480_000 6_240_000 283800.00|364800.00 364800.00|480000.00 732800.00+588000.00 1100400.00+775200.00 1304000.00+838400.00
        14_400_002 4_800_001 276600.03|355200.04 355200.04|456000.05 752000.02+516000.05 1158000.04+642000.11 1400000.06+680000.11
        17_600_000 3_600_000 282600.00|358200.00 363200.00|452000.00 784000.00+432000.00 1222000.00+510000.00 1496000.00+524000.00
        21_600_002 3_120_001 305400.03|378600.04 393600.04|477600.05 824000.02+393600.08 1272000.02+447600.13 1592000.04+460800.14
        28_080_000 2_400_000 331200.00|405600.00 439800.00|513600.00 888800.00+324000.00 1336800.00+354000.00 1688800.00+360000.00
        31_200_002 1_560_001 338400.02|396000.04 450600.03|511200.05 920000.02+230400.14 1368000.02+236400.14 1720000.02+242000.15
        38_400_000 800_000 366800.00|401600.00 493200.00|527200.00 992000.00+124000.00 1440000.00+126000.00 1792000.00+128000.00
        53_040_002 600_001 435000.01|465000.05 600000.03|627000.07 1138400.02+94000.15 1586400.02+96000.15 1938400.02+96000.16
        106_080_000 300_000 566100.00|582600.00 865500.00|882000.00 1668800.00+48000.00 2116800.00+48000.00 2468800.00+48000.00
        1 1 6000.00m|12000.00 9000.00m|18000.00 18000.00+18000.00m 30000.00+30000.00m 40000.00+40000.00m
        100_000 49_999 6000.00m|12000.00 9000.00m|18000.00 18000.00+18000.00m 30000.00+30000.00m 40000.00+40000.00m
        100_000 100_001 9000.06|12000.06 9000.06|18000.00 18000.00+18000.00m 30000.00+30000.00m 40000.00+40000.00m
        150_000 90_000 9900.00|12000.00 9900.00|18000.00 24000.00+18000.00m 30000.00+30000.00m 40000.00+40000.00m
        250_000 112_500 14250.00|14250.00 14250.00|18000.00 40000.00+18000.00 40000.00+30000.00m 40000.00+40000.00m
        187_500 187_500 16875.00|17250.00 16875.00|20250.00 30000.00+30000.00 30000.00+30000.00 40000.00+40000.00m
        999_999_999 - 2799400.00 3098800.00 10607999.99 11055999.99 11407999.99
        - 999_999_999 5299400.00 5598800.00 10607999.99 11055999.99 11407999.99
        999_999_999 1 2799400.00|2805400.00 3098800.00|3107800.00 10607999.99+18000.00m 11055999.99+30000.00m 11407999.99+40000.00m
        1 999_999_999 5299400.00|5305400.00 5598800.00|5607800.00 18000.00+10607999.99m 30000.00+11055999.99m 40000.00+11407999.99m
        999_999_999 999_999_999 7799399.99|8098799.99 8098799.99|8697599.99 10607999.99+10607999.99 11055999.99+11055999.99 11407999.99+11407999.99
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

    // MARK: - Tests

    func testMediationFees() throws {
        for row in Self.rows {
            for (year, fee) in zip(Self.mediationYears, row.dropFirst(2)) {
                let form = makeForm(.mediationFee, eviction: row[0], determination: row[1])
                form.selectedYear = year
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(year.rawValue) \(row)"
                let result = try XCTUnwrap(form.mediationCalculationResult, place)
                XCTAssertNil(form.attorneyCalculationResult, place)
                let separately = result.separateFees.map { "|" + money($0.total) } ?? ""
                XCTAssertEqual(money(result.totalFee) + (result.isMinimumApplied ? "m" : "") + separately, fee, place)

                // The second fee is on the screen only when it is another one
                let shown = Set(fee.replacingOccurrences(of: "m", with: "").split(separator: "|").map(String.init))
                XCTAssertEqual(form.inlineFees.count, shown.count, place)
                XCTAssertEqual(form.inlineFees.first?.amount, result.totalFee, place)
                XCTAssertEqual(Set(form.inlineFees.map { money($0.amount) }), shown, place)
                XCTAssertEqual(form.inlineFeesNote != nil, shown.count == 2, place)
                XCTAssertEqual(result.tariffYear, year.rawValue, place)

                // The details show what was typed, and half of the rent for an eviction
                XCTAssertEqual(result.evictionOriginalAmount, Double(row[0]), place)
                XCTAssertEqual(result.evictionInputAmount, Double(row[0]).map { $0 / 2 }, place)
                XCTAssertEqual(result.determinationInputAmount, Double(row[1]), place)
            }
        }
    }

    func testAttorneyFees() throws {
        for row in Self.rows {
            for (year, fee) in zip(Self.attorneyYears, row.dropFirst(4)) {
                let form = makeForm(.attorneyFee, eviction: row[0], determination: row[1])
                form.selectedAttorneyYear = year
                XCTAssertTrue(form.isCalculateButtonEnabled)
                form.calculate()

                let place = "\(year.rawValue) \(row)"
                let result = try XCTUnwrap(form.attorneyCalculationResult, place)
                XCTAssertNil(form.mediationCalculationResult, place)
                let shown = form.inlineFees.map(\.amount)
                XCTAssertEqual(shown.map(money).joined(separator: "+") + (result.isMinimumApplied ? "m" : ""), fee, place)
                XCTAssertEqual(shown, [result.evictionFee, result.determinationFee].compactMap { $0 }, place)
                XCTAssertEqual(result.fee, shown.reduce(0, +), place)
                XCTAssertEqual(result.tariffYear, year.rawValue, place)
                XCTAssertEqual(result.evictionAmount, Double(row[0]), place)
                XCTAssertEqual(result.determinationAmount, Double(row[1]), place)
            }
        }
    }

    /// The same form answers both questions, each with its own tariff year, and forgets a claim that
    /// is no longer chosen
    func testSwitchingOnOneForm() {
        let form = makeForm(.mediationFee, eviction: "1000000", determination: "200000")
        form.selectedYear = .year2026
        form.selectedAttorneyYear = .year2025
        func fees() -> [Double] { form.calculate(); return form.inlineFees.map(\.amount) }

        XCTAssertEqual(fees(), [41_000, 42_000])
        form.selectedFeeMode = .attorneyFee
        XCTAssertEqual(fees(), [152_000, 32_000])
        form.selectedAttorneyYear = .year2026
        XCTAssertEqual(fees(), [156_000, 32_000])
        form.toggleEviction()
        XCTAssertEqual(fees(), [32_000])
        form.selectedFeeMode = .mediationFee
        XCTAssertEqual(fees(), [12_000])
        form.selectedYear = .year2025
        XCTAssertEqual(fees(), [12_000])
        form.toggleEviction()
        XCTAssertEqual(form.evictionAmountText, "")
        XCTAssertEqual(fees(), [])
    }

    /// The same amounts typed digit by digit in the three number formats
    func testNumberFormats() {
        let cases: [(SupportedLanguage, String, String)] = [
            (.turkish, "15008500,50", "15.008.500,50"),
            (.english, "15008500.50", "15,008,500.50"),
            (.swedish, "15008500,50", "15\u{a0}008\u{a0}500,50")
        ]
        for (language, typed, shown) in cases {
            LocaleManager.shared.setLanguage(language)
            let form = makeForm(.mediationFee, eviction: typed, determination: typed)
            XCTAssertEqual([form.evictionAmountText, form.determinationAmountText], [shown, shown], "\(language)")
            form.selectedYear = .year2026
            form.calculate()
            XCTAssertEqual(form.inlineFees.map { money($0.amount) }, ["530891.26", "680655.02"], "\(language)")

            form.selectedFeeMode = .attorneyFee
            form.selectedAttorneyYear = .year2026
            form.calculate()
            XCTAssertEqual(form.inlineFees.map { money($0.amount) }, ["1170170.01", "1170170.01"], "\(language)")
        }
    }

    /// Inputs that must never lead to a fee. "-": not chosen
    func testRejectedInputs() {
        for mode in FeeMode.allCases {
            for (eviction, determination) in [("-", "-"), ("", "-"), ("-", ""), ("0", "-"), ("-", "0,00"),
                                              ("100000", ""), ("", "100000"), ("100000", "0"),
                                              ("1000000000", "-"), ("999999999,99", "-"), ("100000", "1000000000")] {
                let form = makeForm(mode, eviction: eviction, determination: determination)
                form.calculate()
                XCTAssertFalse(form.hasResult, "\(mode) '\(eviction)' '\(determination)'")
                XCTAssertEqual(form.inlineFees.count, 0)
                XCTAssertNotNil(form.errorMessage)
            }
        }
    }

    // MARK: - Helpers

    private static let rows: [[String]] = fees.split(separator: "\n").map { row in
        row.split(separator: " ").map { $0.replacingOccurrences(of: "_", with: "") }
    }

    private func money(_ amount: Double) -> String {
        String(format: "%.2f", amount)
    }

    private func makeForm(_ mode: FeeMode, eviction: String, determination: String) -> TenancySelectionViewModel {
        let form = TenancySelectionViewModel(selectedYear: .year2026)
        form.selectedFeeMode = mode
        if eviction != "-" {
            form.toggleEviction()
            type(eviction, into: \.evictionAmountText, of: form)
        }
        if determination != "-" {
            form.toggleDetermination()
            type(determination, into: \.determinationAmountText, of: form)
        }
        return form
    }

    /// Types like a user: one character at a time, formatted after each one as on the screen
    private func type(_ text: String, into field: ReferenceWritableKeyPath<TenancySelectionViewModel, String>,
                      of form: TenancySelectionViewModel) {
        for character in text {
            let previous = form[keyPath: field]
            var value = previous + String(character)
            form.formatAmountInput(&value, previous: previous)
            form[keyPath: field] = value
        }
    }
}
