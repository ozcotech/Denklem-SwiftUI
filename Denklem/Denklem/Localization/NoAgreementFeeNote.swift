//
//  NoAgreementFeeNote.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

// MARK: - No Agreement Fee Note
/// Without an agreement the fee is the one for two hours (tariff, First Part). In mandatory mediation the Ministry
/// of Justice pays it; the time above two hours is paid by the parties (Law 6325 Art. 18/A-13, Law 7036 Art. 3/14).
/// Nil with an agreement. The details cards and the shared texts use it.
extension CalculationResult {
    var noAgreementFeeNote: String? {
        input.agreementStatus == .notAgreed ? input.tariffYear.noAgreementFeeNote : nil
    }
}

extension ReinstatementResult {
    var noAgreementFeeNote: String? {
        agreementStatus == .notAgreed ? tariffYear.noAgreementFeeNote : nil
    }
}

private extension TariffYear {
    /// From 2027 on with the amount: a further hour has one price for all disputes
    var noAgreementFeeNote: String {
        guard let furtherHour = getTariffProtocol().additionalPartyRule?.furtherHour else {
            return LocalizationKeys.Result.noAgreementFeeNote.localized
        }
        return LocalizationKeys.Result.noAgreementFeeNoteFormat.localized(LocalizationHelper.formatCurrency(furtherHour))
    }
}
