//
//  AgreementStatus+ShortName.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

// MARK: - Short Name
extension AgreementStatus {

    /// Name for the segmented controls of the forms. Display only: the calculation uses the case itself.
    var shortName: String {
        switch self {
        case .agreed:
            return LocalizationKeys.AgreementStatus.Short.agreed.localized
        case .notAgreed:
            return LocalizationKeys.AgreementStatus.Short.notAgreed.localized
        }
    }
}
