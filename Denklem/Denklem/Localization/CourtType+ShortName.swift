//
//  CourtType+ShortName.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

// MARK: - Short Name
extension AttorneyFeeConstants.CourtType {

    /// Name without "court", for the row where the label "Court" stands beside it: the full names do
    /// not fit there. Display only: the calculation uses the case itself. The open menu, the details
    /// and the shared text show the full `displayName`.
    var shortName: String {
        switch self {
        case .civilPeace:
            return LocalizationKeys.CourtType.Short.civilPeace.localized
        case .firstInstance:
            return LocalizationKeys.CourtType.Short.firstInstance.localized
        case .consumer:
            return LocalizationKeys.CourtType.Short.consumer.localized
        case .intellectualProperty:
            return LocalizationKeys.CourtType.Short.intellectualProperty.localized
        }
    }
}
