//
//  TenancyCalculationResult.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import Foundation

// MARK: - Tenancy Calculation Input
/// Input model for tenancy (eviction/determination) fee calculation
struct TenancyCalculationInput: Equatable {
    /// Calculation mode (attorney fee or mediation fee)
    let feeMode: TenancyCalculationConstants.TenancyFeeMode
    /// Selected tenancy types (eviction, determination, or both)
    let selectedTypes: Set<TenancyCalculationConstants.TenancyType>
    /// 1-year rent amount for eviction (nil if not selected)
    let evictionAmount: Double?
    /// 1-year rent difference for determination (nil if not selected)
    let determinationAmount: Double?
    /// Mediation tariff year (used in mediation fee mode)
    let tariffYear: TariffYear
    /// Attorney fee tariff year (used in attorney fee mode; changes in November, not January)
    var attorneyTariffYear: AttorneyFeeTariffYear = .current

    // MARK: - Validation

    func validate() -> ValidationResult {
        // Validate year
        guard TenancyCalculationConstants.isValidYear(tariffYear.rawValue) else {
            return .failure(
                code: ValidationConstants.Year.invalidYearErrorCode,
                message: LocalizationKeys.Validation.invalidYear.localized
            )
        }

        // At least one type must be selected
        guard !selectedTypes.isEmpty else {
            return .failure(
                code: ValidationConstants.Amount.invalidInputErrorCode,
                message: LocalizationKeys.RentSpecial.selectAtLeastOne.localized
            )
        }

        // Validate eviction amount if selected
        if selectedTypes.contains(.eviction) {
            guard let amount = evictionAmount, amount >= TenancyCalculationConstants.Validation.minimumAmount else {
                return .failure(
                    code: ValidationConstants.Amount.invalidInputErrorCode,
                    message: LocalizationKeys.Validation.invalidAmount.localized
                )
            }
            let amountValidation = TenancyCalculationConstants.validateAmount(amount)
            if case .failure = amountValidation {
                return amountValidation
            }
        }

        // Validate determination amount if selected
        if selectedTypes.contains(.determination) {
            guard let amount = determinationAmount, amount >= TenancyCalculationConstants.Validation.minimumAmount else {
                return .failure(
                    code: ValidationConstants.Amount.invalidInputErrorCode,
                    message: LocalizationKeys.Validation.invalidAmount.localized
                )
            }
            let amountValidation = TenancyCalculationConstants.validateAmount(amount)
            if case .failure = amountValidation {
                return amountValidation
            }
        }

        return .success
    }
}

// MARK: - Tenancy Attorney Fee Result
/// Result model for tenancy attorney fee calculation (Article 9/1)
/// Fee is enforced to be at least Sulh Hukuk Mahkemesi minimum (Art. 9 last sentence)
struct TenancyAttorneyFeeResult: Equatable {
    /// Final attorney fee (after minimum enforcement)
    let fee: Double
    /// Eviction attorney fee (after minimum enforcement, nil if not selected)
    let evictionFee: Double?
    /// Determination attorney fee (after minimum enforcement, nil if not selected)
    let determinationFee: Double?
    /// Original calculated fee before minimum enforcement (nil if no minimum applied)
    let originalCalculatedFee: Double?
    /// Whether court minimum (Sulh Hukuk) was applied
    let isMinimumApplied: Bool
    /// Total input amount used for calculation
    let totalInputAmount: Double
    /// Individual eviction amount (nil if not selected)
    let evictionAmount: Double?
    /// Individual determination amount (nil if not selected)
    let determinationAmount: Double?
    /// Court minimum warnings
    let courtMinimumWarnings: [CourtMinimumWarning]
    /// Tariff year used
    let tariffYear: Int

    /// Formatted fee string
    var formattedFee: String {
        return LocalizationHelper.formatCurrency(fee)
    }

    /// Formatted total input amount
    var formattedTotalInputAmount: String {
        return LocalizationHelper.formatCurrency(totalInputAmount)
    }

    /// Legal reference text
    var legalReference: String {
        return LocalizationKeys.RentSpecial.attorneyFeeLegalReference.localized
    }
}

// MARK: - Court Minimum Warning
struct CourtMinimumWarning: Equatable, Identifiable {
    let courtType: TenancyCalculationConstants.TenancyCourtType
    let minimumFee: Double
    let warningMessage: String

    var id: String { courtType.rawValue }
}

// MARK: - Tenancy Mediation Fee Result
/// Result of the tenancy mediation fee (Art. 7/5, from 2027 on Art. 5/4).
/// There are two views on the fee when eviction and determination of the rent are agreed together
/// (sources: Documentation/CALCULATION_RULES.md):
/// - on the total: the amounts are added, the rates and the minimum fee apply once → `totalFee`
/// - each claim separately: a fee of its own for each claim, each at least the minimum fee → `separateFees`
/// With one claim both are the same, so there is only `totalFee`.
struct TenancyMediationFeeResult: Equatable {
    /// Fee on the total of the amounts (after minimum enforcement)
    let totalFee: Double
    /// Calculated fee before minimum enforcement (nil if no minimum applied)
    let originalCalculatedFee: Double?
    /// Whether the minimum fee was applied to `totalFee`
    let isMinimumApplied: Bool
    /// The other reading, nil with one claim
    let separateFees: SeparateFees?
    /// Eviction input amount used (half of 1 year rent, nil if not selected)
    let evictionInputAmount: Double?
    /// Original eviction amount before halving (nil if not selected)
    let evictionOriginalAmount: Double?
    /// Determination input amount (nil if not selected)
    let determinationInputAmount: Double?
    /// Tariff year used
    let tariffYear: Int

    /// A fee for each claim, each at least the minimum fee
    struct SeparateFees: Equatable {
        let calculatedEviction: Double
        let calculatedDetermination: Double
        let evictionMinimum: MinimumFeeRule
        let determinationMinimum: MinimumFeeRule

        var eviction: Double { max(calculatedEviction, evictionMinimum.fee) }
        var determination: Double { max(calculatedDetermination, determinationMinimum.fee) }
        var total: Double { eviction + determination }
    }

    /// Amount the rates are applied to: half of the yearly rent plus the yearly difference
    var totalInputAmount: Double {
        (evictionInputAmount ?? 0) + (determinationInputAmount ?? 0)
    }

    /// Articles of the tariff of the year
    var articles: TariffArticleNumbers {
        (TariffYear(rawValue: tariffYear) ?? .current).getTariffProtocol().articles
    }

    /// Whether both types were calculated
    var hasBothTypes: Bool {
        separateFees != nil
    }

    /// The fees of the second reading, only when they lead to another fee than the first one
    var differingSeparateFees: SeparateFees? {
        guard let separateFees, (separateFees.total * 100).rounded() != (totalFee * 100).rounded() else { return nil }
        return separateFees
    }

    /// Legal reference text
    var legalReference: String {
        return LocalizationKeys.RentSpecial.mediationFeeLegalReference.localized(articles.tenancyMediation)
    }
}
