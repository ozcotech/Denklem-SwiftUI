//
//  DisputeCategoryViewModel.swift
//  Denklem
//
//  Created by ozkan on 01.01.2026.
//

import SwiftUI
import Combine

// MARK: - Dispute Category Enum
/// Main dispute categories for calculation routing
enum DisputeCategoryType: String, CaseIterable, Identifiable {
    case monetary          // The subject is monetary (legacy, used in result sheets)
    case nonMonetary       // The subject is non-monetary (legacy, used in result sheets)
    case mediationFee      // Unified mediation fee button
    case smmCalculation    // SMM calculation
    case attorneyFee       // Attorney fee calculation (special)
    case rentSpecial       // Tenancy (eviction/determination)
    case reinstatement     // Reinstate Employee (İşe İade)
    case serialDisputes    // Serial disputes (Seri Uyuşmazlıklar)
    case consumerDispute   // Consumer dispute mediation fee (6502/73A-3)

    var id: String { rawValue }

    /// Localized display name
    var displayName: String {
        switch self {
        case .monetary:
            return LocalizationKeys.DisputeCategory.monetary.localized
        case .nonMonetary:
            return LocalizationKeys.DisputeCategory.nonMonetary.localized
        case .mediationFee:
            return LocalizationKeys.DisputeCategory.mediationFee.localized
        case .smmCalculation:
            return LocalizationKeys.DisputeCategory.smmCalculation.localized
        case .attorneyFee:
            return LocalizationKeys.DisputeCategory.attorneyFee.localized
        case .rentSpecial:
            return LocalizationKeys.DisputeCategory.rentSpecial.localized
        case .reinstatement:
            return LocalizationKeys.DisputeCategory.reinstatement.localized
        case .serialDisputes:
            return LocalizationKeys.DisputeCategory.serialDisputes.localized
        case .consumerDispute:
            return LocalizationKeys.DisputeCategory.consumerDispute.localized
        }
    }

    /// Small second line on the Calculations screen button (nil = none)
    var subtitle: String? {
        switch self {
        case .rentSpecial:
            return LocalizationKeys.DisputeCategory.rentSpecialSubtitle.localized
        default:
            return nil
        }
    }

    /// Localized description
    var description: String {
        switch self {
        case .monetary:
            return LocalizationKeys.DisputeCategory.monetaryDescription.localized
        case .nonMonetary:
            return LocalizationKeys.DisputeCategory.nonMonetaryDescription.localized
        case .mediationFee:
            return LocalizationKeys.DisputeCategory.mediationFeeDescription.localized
        case .smmCalculation:
            return LocalizationKeys.DisputeCategory.smmCalculationDescription.localized
        case .attorneyFee:
            return LocalizationKeys.DisputeCategory.attorneyFeeDescription.localized
        case .rentSpecial:
            return LocalizationKeys.DisputeCategory.rentSpecialDescription.localized
        case .reinstatement:
            return LocalizationKeys.DisputeCategory.reinstatementDescription.localized
        case .serialDisputes:
            return LocalizationKeys.DisputeCategory.serialDisputesDescription.localized
        case .consumerDispute:
            return LocalizationKeys.DisputeCategory.consumerDisputeDescription.localized
        }
    }

    /// Clay icon of the home screen button (DenklemCardIcons.xcassets), drawn by CardIcon.
    /// nil: the category has no button there.
    var cardImageName: String? {
        switch self {
        case .monetary, .nonMonetary:
            return nil
        case .mediationFee:
            return "card-mediation-fee"
        case .smmCalculation:
            return "card-receipt"
        case .attorneyFee:
            return "card-attorney-fee"
        case .rentSpecial:
            return "card-tenancy"
        case .reinstatement:
            return "card-reinstatement"
        case .serialDisputes:
            return "card-serial"
        case .consumerDispute:
            return "card-consumer"
        }
    }

    /// Icon color (used by MediationFeeView segmented picker text color;
    /// DisputeCategoryView buttons all use theme.primary instead)
    var iconColor: Color {
        switch self {
        case .monetary:
            return .green
        case .nonMonetary:
            return .blue
        case .mediationFee:
            return .blue
        case .smmCalculation:
            return .purple
        case .attorneyFee:
            return .indigo
        case .rentSpecial:
            return .teal
        case .reinstatement:
            return .yellow
        case .serialDisputes:
            return .pink
        case .consumerDispute:
            return .mint
        }
    }
}

// MARK: - Dispute Category ViewModel
/// ViewModel for DisputeCategoryView - manages category selection and navigation
@available(iOS 26.0, *)
@MainActor
final class DisputeCategoryViewModel: ObservableObject {

        // MARK: - Special Calculations Section
        @Published var navigateToAttorneyFee: Bool = false
        @Published var navigateToTenancySpecial: Bool = false
        @Published var navigateToConsumerDispute: Bool = false
        @Published var navigateToSerialDisputes: Bool = false
        @Published var navigateToReinstatement: Bool = false

        /// Small buttons above the Mediation Fee button: 2 columns, 3 rows, row by row. First the four
        /// dispute types, then the two other calculations (user's order). Also drawn by the onboarding.
        static let calculationCategories: [DisputeCategoryType] = [
            .rentSpecial, .consumerDispute,
            .reinstatement, .serialDisputes,
            .smmCalculation, .attorneyFee
        ]

        var calculationCategories: [DisputeCategoryType] { Self.calculationCategories }
    
    // MARK: - Published Properties
    
    /// Tariff year the opened screens start with: always the active one. A year saved by an old version
    /// (key "lastUsedTariffYear", app ≤ 2.6.1) would stay stuck after a new tariff year starts.
    @Published var selectedYear: TariffYear
    
    /// Navigation flags
    @Published var navigateToDisputeType: Bool = false
    @Published var navigateToSMMCalculation: Bool = false
    
    /// Selected category for navigation
    @Published var selectedCategory: DisputeCategoryType?
    
    /// Is monetary dispute (determines if agreement selector shows in DisputeType)
    @Published var isMonetary: Bool = false
    
    // MARK: - Computed Properties
    
    /// Screen title
    var screenTitle: String {
        LocalizationKeys.DisputeCategory.title.localized
    }

    
    // MARK: - Initialization
    
    init(selectedYear: TariffYear = .current) {
        self.selectedYear = selectedYear
    }
    
    // MARK: - Public Methods
    
    /// Selects a dispute category and triggers navigation
    /// - Parameter category: The selected dispute category
    func selectCategory(_ category: DisputeCategoryType) {
        selectedCategory = category

        switch category {
        case .mediationFee:
            // Unified mediation fee - defaults to monetary, user picks via segmented picker
            navigateToDisputeType = true

        case .monetary:
            // Legacy - kept for compatibility
            isMonetary = true
            navigateToDisputeType = true

        case .nonMonetary:
            // Legacy - kept for compatibility
            isMonetary = false
            navigateToDisputeType = true

        case .smmCalculation:
            navigateToSMMCalculation = true
        case .attorneyFee:
            navigateToAttorneyFee = true
        case .serialDisputes:
            navigateToSerialDisputes = true
        case .reinstatement:
            navigateToReinstatement = true
        case .rentSpecial:
            navigateToTenancySpecial = true
        case .consumerDispute:
            navigateToConsumerDispute = true
        }
    }
    
    /// Returns category for index (for UI grid layout)
    /// - Parameter index: Index in the grid
    /// - Returns: Category at index or nil
    func category(at index: Int, in section: [DisputeCategoryType]) -> DisputeCategoryType? {
        guard index < section.count else { return nil }
        return section[index]
    }
}

// MARK: - Preview Support

#if DEBUG
@available(iOS 26.0, *)
extension DisputeCategoryViewModel {
    /// Creates a preview instance
    static var preview: DisputeCategoryViewModel {
        return DisputeCategoryViewModel(selectedYear: .year2025)
    }
}
#endif
