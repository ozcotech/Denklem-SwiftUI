//
//  MinistryPayment.swift
//  Denklem
//
//  Created by ozkan on 29.12.2026.
//

import Foundation

// MARK: - Ministry Payment
/// What reaches the account of the mediator when the Ministry of Justice pays a fee without an agreement:
/// it withholds the stamp duty (Stamp Duty Law No. 488, table (1), IV/1-a). It is not part of the receipt.
/// Each amount is rounded to kurus, as it is paid, so the three rows add up.
struct MinistryPayment {

    /// The amount to be collected of the receipt: net fee and VAT
    let paid: Double

    var stampDuty: Double {
        Self.roundedToKurus(paid * TariffConstants.stampDutyRate)
    }

    var transferred: Double {
        Self.roundedToKurus(paid - stampDuty)
    }

    init(receipt: SMMPersonResult) {
        paid = Self.roundedToKurus(receipt.tahsilEdilecekTutar)
    }

    private static func roundedToKurus(_ amount: Double) -> Double {
        (amount * 100).rounded() / 100
    }

    /// Rows of the details card and the shared text; the last one is the result
    var rows: [(label: String, value: String)] {
        [
            (LocalizationKeys.SMMResult.totalCollected.localized, LocalizationHelper.formatCurrency(paid)),
            (LocalizationKeys.MinistryPayment.stampDutyFormat.localized(
                LocalizationHelper.formatRate(TariffConstants.stampDutyRate * 10)), LocalizationHelper.formatCurrency(stampDuty)),
            (LocalizationKeys.MinistryPayment.transferred.localized, LocalizationHelper.formatCurrency(transferred))
        ]
    }
}
