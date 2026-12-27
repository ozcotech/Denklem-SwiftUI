//
//  DisputeType+ShortName.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import Foundation

// MARK: - Short Name
extension DisputeType {

    /// Name without "dispute", for places where the label "Dispute Type" stands beside it.
    /// Display only: the calculation uses `rawValue`. `displayName` stays the full name, because it
    /// is also the title of the Tenancy and Consumer screens and used in the time calculation list.
    var shortName: String {
        switch self {
        case .workerEmployer:
            return LocalizationKeys.DisputeType.Short.workerEmployer.localized
        case .commercial:
            return LocalizationKeys.DisputeType.Short.commercial.localized
        case .consumer:
            return LocalizationKeys.DisputeType.Short.consumer.localized
        case .rent:
            return LocalizationKeys.DisputeType.Short.rent.localized
        case .neighbor:
            return LocalizationKeys.DisputeType.Short.neighbor.localized
        case .condominium:
            return LocalizationKeys.DisputeType.Short.condominium.localized
        case .family:
            return LocalizationKeys.DisputeType.Short.family.localized
        case .partnershipDissolution:
            return LocalizationKeys.DisputeType.Short.partnershipDissolution.localized
        case .agriculturalProduction:
            return LocalizationKeys.DisputeType.Short.agriculturalProduction.localized
        case .other:
            return LocalizationKeys.DisputeType.Short.other.localized
        }
    }
}
