//
//  SMMPersonResult+ReceiptNetFee.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

extension SMMPersonResult {

    /// Net fee as written on a receipt: the gross fee minus the withholding, both as shown in whole kurus.
    ///
    /// The calculation keeps all decimals, so its net fee can differ by 1 kurus from the two amounts above it
    /// (3,766.67 - 753.33 = 3,013.34, but 3,013.3333 is shown as 3,013.33). Only for texts on the screen:
    /// the calculation is not changed.
    var receiptNetFee: String {
        guard let gross = Self.shownAmount(brutFee), let withholding = Self.shownAmount(stopaj) else {
            return formattedNetFee
        }
        return LocalizationHelper.formatCurrencyForDisplay(NSDecimalNumber(decimal: gross - withholding).doubleValue)
    }

    /// The amount with two decimals, rounded in the same way as the amounts on the screen
    private static func shownAmount(_ amount: Double) -> Decimal? {
        Decimal(string: LocalizationHelper.formatCurrencyForExport(amount).replacingOccurrences(of: ",", with: ""),
                locale: Locale(identifier: "en_US_POSIX"))
    }
}
