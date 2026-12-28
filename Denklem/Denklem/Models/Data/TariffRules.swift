//
//  TariffRules.swift
//  Denklem
//
//  Created by ozkan on 29.12.2026.
//

import Foundation

// MARK: - Minimum Fee Rule
/// The lowest fee of an agreement and the paragraph of the mediation tariff that sets it
struct MinimumFeeRule: Equatable {
    let fee: Double
    /// "7/7", "6/1", …
    let paragraph: String
    /// The usual minimum fee, when a lower one applies because the agreed amount does not even reach the usual one
    var undercutFee: Double?
}

// MARK: - Additional Party Rule
/// Fee without an agreement in a tariff where the first two hours have one price and each party that was
/// reached beyond the first two adds an amount
struct AdditionalPartyRule: Equatable {
    let firstTwoHours: Double
    /// Each hour after the first two. The app calculates two hours and only names this amount.
    let furtherHour: Double
    let feePerParty: Double
    /// More additional parties than this do not raise the fee
    let limit: Int

    /// Additional parties that raise the fee
    func countedParties(partyCount: Int) -> Int {
        min(max(partyCount - 2, 0), limit)
    }

    func additionalFee(partyCount: Int) -> Double {
        feePerParty * Double(countedParties(partyCount: partyCount))
    }

    func fee(partyCount: Int) -> Double {
        firstTwoHours + additionalFee(partyCount: partyCount)
    }
}

// MARK: - Tariff Article Numbers
/// Articles of the mediation tariff that the app names in its texts; they move from year to year
struct TariffArticleNumbers: Equatable {
    /// Base of the fee for eviction and determination of the rent
    let tenancyMediation: String
    /// A fee of its own for each dispute
    let separateClaims: String
    let serialDisputes: String
}
