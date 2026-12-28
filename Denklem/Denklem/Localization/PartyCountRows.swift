//
//  PartyCountRows.swift
//  Denklem
//
//  Created by ozkan on 29.12.2026.
//

import Foundation

// MARK: - Party Count Rows
/// What the forms, the details screens and the shared texts say about the number of parties when there is no agreement
extension TariffYear {

    private var additionalPartyRule: AdditionalPartyRule? {
        getTariffProtocol().additionalPartyRule
    }

    /// - Parameter key: label of the screen for the tariffs that count all parties; from 2027 on those who were reached count
    func partyCountLabel(_ key: String) -> String {
        additionalPartyRule == nil ? key.localized : LocalizationKeys.Input.partiesReached.localized
    }

    /// The number of parties and, when additional parties raise the fee, how it comes about
    func partyCountRows(_ key: String, partyCount: Int) -> [(label: String, value: String)] {
        let count = (label: partyCountLabel(key), value: "\(partyCount)")
        guard let rule = additionalPartyRule, rule.countedParties(partyCount: partyCount) > 0 else { return [count] }

        let counted = rule.countedParties(partyCount: partyCount)
        let format = partyCount - 2 > rule.limit
            ? LocalizationKeys.Result.additionalPartiesLimitFormat
            : LocalizationKeys.Result.additionalPartiesFormat
        return [
            count,
            (LocalizationKeys.Result.firstTwoHours.localized, LocalizationHelper.formatCurrency(rule.firstTwoHours)),
            (format.localized(counted, LocalizationHelper.formatCurrency(rule.feePerParty)),
             LocalizationHelper.formatCurrency(rule.additionalFee(partyCount: partyCount)))
        ]
    }
}
