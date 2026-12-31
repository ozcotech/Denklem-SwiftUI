//
//  PartyCountRows.swift
//  Denklem
//
//  Created by ozkan on 29.12.2026.
//

import Foundation

// MARK: - Party Count Rows
/// What the forms, the details screens and the shared texts say about the number of parties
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
    private func additionalPartiesRow(partyCount: Int) -> (label: String, value: String)? {
        guard let rule = additionalPartyRule, rule.countedParties(partyCount: partyCount) > 0 else { return nil }
        let format = partyCount - 2 > rule.limit
            ? LocalizationKeys.Result.additionalPartiesLimitFormat
            : LocalizationKeys.Result.additionalPartiesFormat
        return (format.localized(rule.countedParties(partyCount: partyCount), LocalizationHelper.formatCurrency(rule.feePerParty)),
                LocalizationHelper.formatCurrency(rule.additionalFee(partyCount: partyCount)))
    }

    /// The same for the note in consumer disputes: "4 taraf", the sum and "2 ek taraf × ₺300,00"
    fileprivate func additionalPartiesText(partyCount: Int) -> (parties: String, amount: String, detail: String)? {
        guard let rule = additionalPartyRule, rule.countedParties(partyCount: partyCount) > 0 else { return nil }
        let format = partyCount - 2 > rule.limit
            ? LocalizationKeys.ConsumerDispute.additionalPartiesLimitDetailFormat
            : LocalizationKeys.ConsumerDispute.additionalPartiesDetailFormat
        return (LocalizationKeys.ConsumerDispute.partiesFormat.localized(partyCount),
                LocalizationHelper.formatCurrency(rule.additionalFee(partyCount: partyCount)),
                format.localized(rule.countedParties(partyCount: partyCount), LocalizationHelper.formatCurrency(rule.feePerParty)))
    }
}

// MARK: - Consumer Disputes
extension ConsumerDisputeResult {
    /// The part of the Ministry is the one for two parties. With more parties the details name what may be added
    /// to it according to the tariff, and send the reader to the authority. No amount changes.
    var additionalPartiesNote: String? {
        guard let partyCount,
              let addition = tariffYear.additionalPartiesText(partyCount: partyCount) ?? partyRangeText(partyCount: partyCount)
        else { return nil }
        return LocalizationKeys.ConsumerDispute.additionalPartiesNote.localized(addition.parties, addition.amount, addition.detail)
    }

    /// What the details explain, below "Ayrıntılar" on the form: two views on the calculation, and with more than two
    /// parties the part of the Ministry. Each on its own line.
    var formNote: String? {
        let notes = [
            hasTwoViews ? LocalizationKeys.Result.twoViewsShortNote.localized : nil,
            additionalPartiesNote != nil ? LocalizationKeys.ConsumerDispute.ministryShortNote.localized : nil
        ].compactMap { $0 }
        return notes.isEmpty ? nil : notes.joined(separator: "\n")
    }

    /// Until 2026 the First Part has one fee for each range of party counts: "3-5 taraf", how much half of the fee of
    /// two hours is above the part of the Ministry, and this half. Nil for two parties.
    private func partyRangeText(partyCount: Int) -> (parties: String, amount: String, detail: String)? {
        let tariff = tariffYear.getTariffProtocol()
        let half = tariff.calculateNonAgreementFee(disputeType: DisputeConstants.DisputeTypeKeys.consumer, partyCount: partyCount) / 2
        guard tariff.additionalPartyRule == nil, half > governmentPayment,
              let range = tariff.partyCountThresholds.firstIndex(where: { partyCount <= $0 }), range > 0 else { return nil }

        let first = tariff.partyCountThresholds[range - 1] + 1
        let last = tariff.partyCountThresholds[range]
        let parties = last == .max
            ? LocalizationKeys.ConsumerDispute.lastPartyRangeFormat.localized(first)
            : LocalizationKeys.ConsumerDispute.partyRangeFormat.localized(first, last)
        return (parties, LocalizationHelper.formatCurrency(half - governmentPayment),
                LocalizationKeys.ConsumerDispute.halfFeeFormat.localized(LocalizationHelper.formatCurrency(half)))
    }
}
