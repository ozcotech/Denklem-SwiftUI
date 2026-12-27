//
//  MinimumFeeNote.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

// MARK: - Minimum Fee Note
/// Says that the fee comes from the minimum of the mediation tariff (Art. 7/6 or 7/7).
/// The only text and the only condition for this: every details screen and shared text uses them.
/// The attorney fees have a tariff and texts of their own.
enum MinimumFeeNote {

    /// The note, or nil when the calculated fee was high enough by itself, also when it is exactly the minimum
    static func text(for disputeType: DisputeType, isApplied: Bool, calculatedFee: Double?, minimumFee: Double?) -> String? {
        guard isApplied else { return nil }
        // Sums of decimals can end a hair below the minimum (8.999,999… for 9.000): equal on screen, so no note
        if let calculatedFee, let minimumFee, inKurus(calculatedFee) >= inKurus(minimumFee) { return nil }
        return String(format: LocalizationKeys.Result.mediationMinimumAppliedFormat.localized, disputeType.minimumFeeParagraph)
    }

    private static func inKurus(_ amount: Double) -> Double {
        (amount * 100).rounded()
    }
}

// MARK: - Tariff Paragraph
extension DisputeType {

    /// Paragraph of the mediation tariff that sets the minimum fee of an agreement:
    /// Art. 7/6 for commercial disputes and partnership dissolution, Art. 7/7 for all others
    var minimumFeeParagraph: String {
        switch self {
        case .commercial, .partnershipDissolution:
            return "7/6"
        case .workerEmployer, .consumer, .rent, .neighbor, .condominium, .family, .agriculturalProduction, .other:
            return "7/7"
        }
    }
}

// MARK: - Results
extension CalculationResult {
    var minimumFeeNote: String? {
        let breakdown = mediationFee.calculationBreakdown
        return MinimumFeeNote.text(for: input.disputeType, isApplied: breakdown.usedMinimumFee,
                                   calculatedFee: breakdown.bracketTotal, minimumFee: breakdown.minimumFeeThreshold)
    }
}

extension ConsumerDisputeResult {
    var minimumFeeNote: String? {
        MinimumFeeNote.text(for: .consumer, isApplied: usedMinimumFee, calculatedFee: bracketTotal, minimumFee: minimumFee)
    }
}

extension ReinstatementResult {
    var minimumFeeNote: String? {
        MinimumFeeNote.text(for: .workerEmployer, isApplied: breakdown?.isMinimumApplied == true,
                            calculatedFee: breakdown?.bracketFee, minimumFee: totalFee)
    }
}

extension TenancyMediationFeeResult {
    var minimumFeeNote: String? {
        MinimumFeeNote.text(for: .rent, isApplied: isMinimumApplied, calculatedFee: originalCalculatedFee, minimumFee: totalFee)
    }
}

extension TenancyMediationFeeResult.SeparateFees {

    /// Says for each claim whose fee is the minimum what was calculated: "3.000 TL" would look like a mistake
    var minimumFeeNotes: [String] {
        [(LocalizationKeys.RentSpecial.eviction, calculatedEviction),
         (LocalizationKeys.RentSpecial.determination, calculatedDetermination)].compactMap { claim, calculated in
            // Equal on screen: no note
            guard (calculated * 100).rounded() < (minimumFee * 100).rounded() else { return nil }
            return String(format: LocalizationKeys.RentSpecial.minimumPerClaimFormat.localized, claim.localized,
                          LocalizationHelper.formatCurrency(calculated), LocalizationHelper.formatCurrency(minimumFee))
        }
    }
}
