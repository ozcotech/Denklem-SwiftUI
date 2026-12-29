//
//  Tariff2027.swift
//  Denklem
//
//  Created by ozkan on 29.12.2026.
//

import Foundation

// MARK: - Tariff 2027 Implementation
/// Official mediation tariff of 2027 (Official Gazette of 29 December 2026, No. 33475).
/// From this year on all dispute types cost the same: the first two hours have one price, each party
/// reached beyond the first two adds an amount, and the minimum fees follow from the price of the two hours.
struct Tariff2027: TariffProtocol {

    // MARK: - Basic Properties

    let year: Int = 2027

    let isFinalized: Bool = true

    let distinguishesDisputeTypes: Bool = false

    // MARK: - First Part

    let minimumHoursMultiplier: Int = 2

    /// First two hours 6.000 TL in total, 300 TL for each additional party that was reached, at most ten (Art. 5/5).
    /// 2.000 TL for each further hour are not part of any calculation, a note names them (NoAgreementFeeNote).
    let additionalPartyRule: AdditionalPartyRule? = Self.partyRule

    private static let partyRule = AdditionalPartyRule(firstTwoHours: 6_000.0, furtherHour: 2_000.0, feePerParty: 300.0, limit: 10)

    /// One hour of the first two, for one of two parties. Only the consumer calculation uses it.
    let hourlyRates: [String: Double] = Self.sameForAllTypes(Self.partyRule.firstTwoHours / 2 / 2)

    /// One hour of the first two, for two parties; more parties: `getFixedFee(for:partyCount:)`
    let fixedFees: [String: [Double]] = Self.sameForAllTypes([Self.partyRule.firstTwoHours / 2])

    let partyCountThresholds: [Int] = [Int.max]

    /// The amount for the additional parties belongs to the two hours as a whole, so half of it goes to each hour
    func getFixedFee(for disputeType: String, partyCount: Int) -> Double {
        Self.partyRule.fee(partyCount: partyCount) / Double(minimumHoursMultiplier)
    }

    // MARK: - Minimum Fees (Art. 6)

    /// Art. 6/1: an agreement costs at least twice the fee of the first two hours
    private static let minimumFee = partyRule.firstTwoHours * 2

    /// Art. 6/2: the fee of the first two hours plus fifty percent
    private static let increasedTwoHours = partyRule.firstTwoHours * 1.5

    let minimumFees: [String: Double] = [
        "general": Self.minimumFee,
        "commercial": Self.minimumFee
    ]

    /// Art. 6/3: when the agreed amount itself is lower than the minimum fee of Art. 6/1, the fee is the one of Art. 6/2
    func minimumFeeRule(for disputeType: String, agreementAmount: Double?) -> MinimumFeeRule {
        if let agreementAmount, agreementAmount < Self.minimumFee {
            return MinimumFeeRule(fee: Self.increasedTwoHours, paragraph: "6/3", undercutFee: Self.minimumFee)
        }
        return MinimumFeeRule(fee: Self.minimumFee, paragraph: "6/1")
    }

    // MARK: - Serial Disputes (Art. 6/2)

    let serialCommercialFeePerFile: Double = Self.increasedTwoHours
    let serialNonCommercialFeePerFile: Double = Self.increasedTwoHours

    // MARK: - Consumer Disputes

    /// The Ministry pays 3.000 TL for the share of the consumer: half of the first two hours, the method of 2026.
    /// The amount comes from `hourlyRates`; when the practice of 2027 is known, it may change.
    let consumerMinistryPartMayChange: Bool = true

    // MARK: - Articles

    let articles = TariffArticleNumbers(tenancyMediation: "5/4", separateClaims: "4/4", serialDisputes: "6/2")

    // MARK: - Second Part

    /// Format: (cumulative upper limit, percentage rate)
    ///
    /// | Official (Tier Amount) | Cumulative Limit |
    /// |------------------------|------------------|
    /// | First 800,000          | 800,000          |
    /// | Next 800,000           | 1,600,000        |
    /// | Next 1,600,000         | 3,200,000        |
    /// | Next 1,600,000         | 4,800,000        |
    /// | Next 2,400,000         | 7,200,000        |
    /// | Next 3,200,000         | 10,400,000       |
    /// | Next 4,000,000         | 14,400,000       |
    /// | Next 4,800,000         | 19,200,000       |
    /// | Next 5,600,000         | 24,800,000       |
    /// | Above                  | ∞                |
    let brackets: [(limit: Double, rate: Double)] = [
        (800_000.0, 0.07),
        (1_600_000.0, 0.065),
        (3_200_000.0, 0.055),
        (4_800_000.0, 0.045),
        (7_200_000.0, 0.035),
        (10_400_000.0, 0.03),
        (14_400_000.0, 0.0275),
        (19_200_000.0, 0.025),
        (24_800_000.0, 0.0175),
        (Double.infinity, 0.01)
    ]

    // MARK: - Helpers

    private static func sameForAllTypes<Value>(_ value: Value) -> [String: Value] {
        Dictionary(uniqueKeysWithValues: DisputeType.allCases.map { ($0.rawValue, value) })
    }
}

// MARK: - Tariff 2027 Factory
extension Tariff2027 {

    /// Creates a new Tariff2027 instance
    static func create() -> Tariff2027 {
        return Tariff2027()
    }
}

// MARK: - Tariff 2027 Validation Protocol Conformance
extension Tariff2027: TariffValidationProtocol {}
