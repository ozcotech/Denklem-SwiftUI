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
        input.agreementStatus == .notAgreed ? LocalizationKeys.Result.noAgreementFeeNote.localized : nil
    }
}

extension ReinstatementResult {
    var noAgreementFeeNote: String? {
        agreementStatus == .notAgreed ? LocalizationKeys.Result.noAgreementFeeNote.localized : nil
    }
}
