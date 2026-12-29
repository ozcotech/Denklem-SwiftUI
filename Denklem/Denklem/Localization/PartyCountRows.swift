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

    /// From 2027 on the parties who were reached count, and each one beyond two has an amount of its own
    var countsReachedParties: Bool {
        additionalPartyRule != nil
    }

    /// Numbers of parties a form accepts. From 2027 on those who were reached count, and that can be a single one:
    /// the fee is the same as for two.
    var partyCountLimits: ClosedRange<Int> {
        (countsReachedParties ? 1 : ValidationConstants.PartyCount.minimum)...ValidationConstants.PartyCount.maximum
    }

    /// The typed number of parties for this tariff: a single party of another year becomes two
    func adjustedPartyCount(_ text: String) -> String {
        guard let count = Int(text), count < partyCountLimits.lowerBound else { return text }
        return String(ValidationConstants.PartyCount.minimum)
    }

    /// - Parameter key: label of the screen for the tariffs that count all parties; from 2027 on those who were reached count
    func partyCountLabel(_ key: String) -> String {
        countsReachedParties ? LocalizationKeys.Input.partiesReached.localized : key.localized
    }

    /// The number of parties and, when additional parties raise the fee, how it comes about
    func partyCountRows(_ key: String, partyCount: Int) -> [(label: String, value: String)] {
        let count = (label: partyCountLabel(key), value: "\(partyCount)")
        guard let rule = additionalPartyRule, let additional = additionalPartiesRow(partyCount: partyCount) else { return [count] }
        return [
            count,
            (LocalizationKeys.Result.firstTwoHours.localized, LocalizationHelper.formatCurrency(rule.firstTwoHours)),
            additional
        ]
    }

    /// "Ek taraf (3 × ₺300,00)" and the sum, nil without additional parties
    fileprivate func additionalPartiesRow(partyCount: Int) -> (label: String, value: String)? {
        guard let rule = additionalPartyRule, rule.countedParties(partyCount: partyCount) > 0 else { return nil }
        let format = partyCount - 2 > rule.limit
            ? LocalizationKeys.Result.additionalPartiesLimitFormat
            : LocalizationKeys.Result.additionalPartiesFormat
        return (format.localized(rule.countedParties(partyCount: partyCount), LocalizationHelper.formatCurrency(rule.feePerParty)),
                LocalizationHelper.formatCurrency(rule.additionalFee(partyCount: partyCount)))
    }
}

// MARK: - Consumer Disputes
extension ConsumerDisputeResult {
    /// The part of the Ministry is the one for two parties. With more parties the details name the amount of the
    /// tariff that may be added to it, and send the reader to the authority.
    var additionalPartiesNote: String? {
        guard let partyCount, let row = tariffYear.additionalPartiesRow(partyCount: partyCount) else { return nil }
        return LocalizationKeys.ConsumerDispute.additionalPartiesNote.localized(row.label, row.value)
    }
}
