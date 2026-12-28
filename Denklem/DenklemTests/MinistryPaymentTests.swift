//
//  MinistryPaymentTests.swift
//  DenklemTests
//
//  Created by ozkan on 29.12.2026.
//

import XCTest
@testable import Denklem

/// What reaches the account when the Ministry pays a fee without an agreement. The expected amounts come from
/// tables that mediators use, not from the app.
@MainActor
final class MinistryPaymentTests: XCTestCase {

    /// Year, dispute type, parties: paid, stamp duty, paid into the account.
    /// 2026, 11 parties, rent and partition: the table has 4.523,37, but its own amounts give 4.523,38.
    private static let payments = """
        2025 workerEmployer 2 2616.67 24.81 2591.86
        2025 workerEmployer 3 2750 26.07 2723.93
        2025 workerEmployer 6 2916.67 27.65 2889.02
        2025 workerEmployer 11 3083.33 29.23 3054.1
        2025 commercial 2 3833.33 36.34 3796.99
        2025 commercial 3 3916.67 37.13 3879.54
        2025 commercial 6 4083.33 38.71 4044.62
        2025 commercial 11 4250 40.29 4209.71
        2025 rent 2 2783.33 26.39 2756.94
        2025 rent 3 2916.67 27.65 2889.02
        2025 rent 6 3083.33 29.23 3054.1
        2025 rent 11 3250 30.81 3219.19
        2025 partnershipDissolution 2 3000 28.44 2971.56
        2025 partnershipDissolution 3 3333.33 31.6 3301.73
        2025 partnershipDissolution 6 3500 33.18 3466.82
        2025 partnershipDissolution 11 3666.67 34.76 3631.91
        2025 consumer 2 2616.67 24.81 2591.86
        2025 consumer 3 2750 26.07 2723.93
        2025 consumer 6 2916.67 27.65 2889.02
        2025 consumer 11 3083.33 29.23 3054.1
        2025 other 2 2616.67 24.81 2591.86
        2025 other 3 2750 26.07 2723.93
        2025 other 6 2916.67 27.65 2889.02
        2025 other 11 3083.33 29.23 3054.1
        2026 workerEmployer 2 3766.67 35.71 3730.96
        2026 workerEmployer 3 4100 38.87 4061.13
        2026 workerEmployer 6 4266.67 40.45 4226.22
        2026 workerEmployer 11 4433.33 42.03 4391.3
        2026 commercial 2 5000 47.4 4952.6
        2026 commercial 3 5333.33 50.56 5282.77
        2026 commercial 6 5500 52.14 5447.86
        2026 commercial 11 5666.67 53.72 5612.95
        2026 consumer 2 3333.33 31.6 3301.73
        2026 consumer 3 3666.67 34.76 3631.91
        2026 consumer 6 3833.33 36.34 3796.99
        2026 consumer 11 4000 37.92 3962.08
        2026 rent 2 3900 36.97 3863.03
        2026 rent 3 4233.33 40.13 4193.2
        2026 rent 6 4400 41.71 4358.29
        2026 rent 11 4566.67 43.29 4523.38
        2026 other 2 3333.33 31.6 3301.73
        2026 other 3 3666.67 34.76 3631.91
        2026 other 6 3833.33 36.34 3796.99
        2026 other 11 4000 37.92 3962.08
        2026 partnershipDissolution 2 3900 36.97 3863.03
        2026 partnershipDissolution 3 4233.33 40.13 4193.2
        2026 partnershipDissolution 6 4400 41.71 4358.29
        2026 partnershipDissolution 11 4566.67 43.29 4523.38
        2027 any 2 5000 47.4 4952.6
        2027 any 3 5250 49.77 5200.23
        2027 any 4 5500 52.14 5447.86
        2027 any 5 5750 54.51 5695.49
        2027 any 6 6000 56.88 5943.12
        2027 any 7 6250 59.25 6190.75
        2027 any 8 6500 61.62 6438.38
        2027 any 9 6750 63.99 6686.01
        2027 any 10 7000 66.36 6933.64
        2027 any 11 7250 68.73 7181.27
        2027 any 12 7500 71.1 7428.9
        """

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

    private func result(_ year: TariffYear, _ type: DisputeType, _ parties: Int) throws -> CalculationResult {
        let form = MediationFeeViewModel(selectedYear: year)
        form.selectedDisputeType = type
        form.selectedAgreement = .notAgreed
        form.partyCountText = String(parties)
        form.calculate()
        return try XCTUnwrap(form.calculationResult)
    }

    private func payment(for fee: Double) -> MinistryPayment {
        MinistryPayment(receipt: SMMCalculator.calculateSMM(
            input: SMMCalculationInput(amount: fee, calculationType: .vatIncludedWithholdingIncluded)).legalPersonResult)
    }

    func testAmounts_matchTheTables() throws {
        let rows = Self.payments.split(separator: "\n").map { $0.split(separator: " ").map(String.init) }
        XCTAssertEqual(rows.count, 59)
        for row in rows {
            let year = try XCTUnwrap(Int(row[0]).flatMap(TariffYear.init(rawValue:)))
            let types = row[1] == "any" ? DisputeType.allCases : [try XCTUnwrap(type(named: row[1]))]
            for type in types {
                let payment = payment(for: try result(year, type, try XCTUnwrap(Int(row[2]))).amount)
                let expected = try row.dropFirst(3).map { try XCTUnwrap(Double($0)) }
                XCTAssertEqual(payment.paid - payment.stampDuty, payment.transferred, accuracy: 0.001, "\(row)")
                for (amount, expected) in zip([payment.paid, payment.stampDuty, payment.transferred], expected) {
                    XCTAssertEqual(LocalizationHelper.formatCurrency(amount), LocalizationHelper.formatCurrency(expected), "\(row) \(type)")
                }
            }
        }
    }

    private func type(named name: String) -> DisputeType? {
        switch name {
        case "workerEmployer": .workerEmployer
        case "commercial": .commercial
        case "consumer": .consumer
        case "rent": .rent
        case "partnershipDissolution": .partnershipDissolution
        case "other": .other
        default: nil
        }
    }

    /// Only without an agreement; the receipt above it stays as it was
    func testSharedText() throws {
        typealias Keys = LocalizationKeys.MinistryPayment
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            for year in TariffYear.allCases {
                let notAgreed = MediationFeeResultSheet(result: try result(year, .workerEmployer, 2), theme: LightTheme(), isMonetary: true).shareText
                XCTAssertTrue(notAgreed.contains(Keys.title.localized), notAgreed)
                XCTAssertTrue(notAgreed.contains(Keys.transferred.localized), notAgreed)
                XCTAssertFalse(notAgreed.contains("ministry_payment") || notAgreed.contains("%@"), notAgreed)

                let form = MediationFeeViewModel(selectedYear: year)
                form.selectedDisputeType = .workerEmployer
                var amount = "300000"
                AmountFormatter.format(&amount, previous: "")
                form.amountText = amount
                form.calculate()
                let agreed = MediationFeeResultSheet(result: try XCTUnwrap(form.calculationResult), theme: LightTheme(), isMonetary: true).shareText
                XCTAssertFalse(agreed.contains(Keys.transferred.localized), agreed)
            }
        }

        LocaleManager.shared.setLanguage(.turkish)
        let text = MediationFeeResultSheet(result: try result(.year2026, .workerEmployer, 2), theme: LightTheme(), isMonetary: true).shareText
        XCTAssertTrue(text.hasSuffix("""
            Bakanlık Ödediğinde:
            Damga Vergisi (binde 9,48): ₺35,71
            Hesaba Yatan: ₺3.730,96

            \(LocalizationKeys.General.calculatedWithDenklem.localized)
            """), text)
    }
}
