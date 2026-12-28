//
//  MinimumFeeNote.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

// MARK: - Minimum Fee Note
/// Says that the fee comes from the minimum of the mediation tariff and names the paragraph.
/// The only text and the only condition for this: every details screen and shared text uses them.
/// The attorney fees have a tariff and texts of their own.
enum MinimumFeeNote {

    /// The note, or nil when the calculated fee was high enough by itself, also when it is exactly the minimum
    /// - Parameter agreementAmount: nil for an agreement without an amount (non-monetary dispute)
    static func text(for disputeType: DisputeType, year: TariffYear, agreementAmount: Double?,
                     isApplied: Bool, calculatedFee: Double?) -> String? {
        guard isApplied else { return nil }
        let rule = year.getTariffProtocol().minimumFeeRule(for: disputeType.rawValue, agreementAmount: agreementAmount)
        // Sums of decimals can end a hair below the minimum (8.999,999… for 9.000): equal on screen, so no note
        if let calculatedFee, inKurus(calculatedFee) >= inKurus(rule.fee) { return nil }
        if let undercutFee = rule.undercutFee {
            return LocalizationKeys.Result.smallAgreementFormat.localized(
                LocalizationHelper.formatCurrency(undercutFee), LocalizationHelper.formatCurrency(rule.fee), rule.paragraph)
        }
        return LocalizationKeys.Result.mediationMinimumAppliedFormat.localized(rule.paragraph)
    }

    private static func inKurus(_ amount: Double) -> Double {
        (amount * 100).rounded()
    }
}

// MARK: - Results
extension CalculationResult {
    var minimumFeeNote: String? {
        let breakdown = mediationFee.calculationBreakdown
        return MinimumFeeNote.text(for: input.disputeType, year: input.tariffYear, agreementAmount: input.disputeAmount,
                                   isApplied: breakdown.usedMinimumFee, calculatedFee: breakdown.bracketTotal)
    }
}

extension ConsumerDisputeResult {
    var minimumFeeNote: String? {
        MinimumFeeNote.text(for: .consumer, year: tariffYear, agreementAmount: agreementAmount,
                            isApplied: usedMinimumFee, calculatedFee: bracketTotal)
    }
}

extension ReinstatementResult {
    var minimumFeeNote: String? {
        MinimumFeeNote.text(for: .workerEmployer, year: tariffYear, agreementAmount: breakdown?.totalAmount,
                            isApplied: breakdown?.isMinimumApplied == true, calculatedFee: breakdown?.bracketFee)
    }
}

extension TenancyMediationFeeResult {
    var minimumFeeNote: String? {
        MinimumFeeNote.text(for: .rent, year: TariffYear(rawValue: tariffYear) ?? .current, agreementAmount: totalInputAmount,
                            isApplied: isMinimumApplied, calculatedFee: originalCalculatedFee)
    }
}

extension TenancyMediationFeeResult.SeparateFees {

    /// Says for each claim whose fee is the minimum what was calculated: "3.000 TL" would look like a mistake
    var minimumFeeNotes: [String] {
        [(LocalizationKeys.RentSpecial.eviction, calculatedEviction, evictionMinimum),
         (LocalizationKeys.RentSpecial.determination, calculatedDetermination, determinationMinimum)].compactMap { claim, calculated, minimum in
            // Equal on screen: no note
            guard (calculated * 100).rounded() < (minimum.fee * 100).rounded() else { return nil }
            return LocalizationKeys.RentSpecial.minimumPerClaimFormat.localized(
                claim.localized, LocalizationHelper.formatCurrency(calculated),
                LocalizationHelper.formatCurrency(minimum.fee), minimum.paragraph)
        }
    }
}
