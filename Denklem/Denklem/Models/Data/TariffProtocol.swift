//
//  TariffProtocol.swift
//  Denklem
//
//  Created by ozkan on 20.07.2025.
//

import Foundation

// MARK: - Tariff Protocol
/// Protocol defining the interface for tariff data structures
/// This protocol ensures consistent data access across different tariff years
protocol TariffProtocol {
    
    // MARK: - Basic Properties
    
    /// The year this tariff applies to
    var year: Int { get }
    
    /// Display name for this tariff year
    var displayName: String { get }
    
    /// Whether this tariff is currently active
    var isActive: Bool { get }
    
    /// Whether this tariff data is finalized (not placeholder)
    var isFinalized: Bool { get }
    
    // MARK: - Minimum Hours Multiplier
    
    /// Minimum hours multiplier for non-agreement cases (year-specific)
    var minimumHoursMultiplier: Int { get }
    
    // MARK: - Hourly Rates
    
    /// Hourly rates for different dispute types
    /// Key: DisputeTypeKeys (e.g., "worker_employer", "commercial")
    /// Value: Hourly rate in Turkish Lira
    var hourlyRates: [String: Double] { get }
    
    /// Returns hourly rate for specific dispute type
    /// - Parameter disputeType: Dispute type key from DisputeConstants.DisputeTypeKeys
    /// - Returns: Hourly rate in TL, or default rate if not found
    func getHourlyRate(for disputeType: String) -> Double
    
    // MARK: - Fixed Fees
    
    /// Fixed fees by party count thresholds for different dispute types
    /// Key: DisputeTypeKeys (e.g., "worker_employer", "commercial")
    /// Value: Array of fees for [2, 3-5, 6-10, 11+] parties
    var fixedFees: [String: [Double]] { get }
    
    /// Party count thresholds for fixed fee calculation
    /// Default: [2, 5, 10, Int.max] representing ranges [2], [3-5], [6-10], [11+]
    var partyCountThresholds: [Int] { get }
    
    /// Returns fixed fee for specific dispute type and party count
    /// - Parameters:
    ///   - disputeType: Dispute type key from DisputeConstants.DisputeTypeKeys
    ///   - partyCount: Number of parties in the dispute
    /// - Returns: Fixed fee in TL for the party count range
    func getFixedFee(for disputeType: String, partyCount: Int) -> Double
    
    // MARK: - Minimum Fees
    
    /// Minimum fees for different categories
    /// Key: Category ("general", "commercial")
    /// Value: Minimum fee in Turkish Lira
    var minimumFees: [String: Double] { get }
    
    /// Returns minimum fee for specific dispute type
    /// - Parameter disputeType: Dispute type key
    /// - Returns: Minimum fee in TL (general or commercial)
    func getMinimumFee(for disputeType: String) -> Double

    /// Minimum fee of an agreement on this amount, with the paragraph that sets it
    /// - Parameter agreementAmount: nil for an agreement without an amount (non-monetary dispute)
    func minimumFeeRule(for disputeType: String, agreementAmount: Double?) -> MinimumFeeRule

    // MARK: - Rules That Differ Between the Years

    /// Whether a fee depends on the type of the dispute. False: the app does not ask for it.
    var distinguishesDisputeTypes: Bool { get }

    /// Set when each party that was reached beyond the first two adds an amount to the two hours,
    /// nil when the First Part has one amount for each range of party counts
    var additionalPartyRule: AdditionalPartyRule? { get }

    /// The Ministry of Justice pays the consumer's part of the fee of two hours, the hourly fee per party × 2
    /// (Law 6502 Art. 73/A-3). True while the practice of this tariff is not known yet: a note says how the
    /// amount was calculated and that it will be updated.
    var consumerMinistryPartMayChange: Bool { get }

    /// Articles named in the texts of the app
    var articles: TariffArticleNumbers { get }

    // MARK: - Serial Disputes (Art. 7/4, from 2027 on Art. 6/2)

    /// Fee per file for serial disputes settled with an agreement — commercial disputes (Art. 7/4)
    var serialCommercialFeePerFile: Double { get }

    /// Fee per file for serial disputes settled with an agreement — all other disputes (Art. 7/4)
    var serialNonCommercialFeePerFile: Double { get }

    // MARK: - Bracket Calculation (Agreement Cases)
    
    /// Calculation brackets for monetary disputes with agreement
    /// Each bracket contains: (upper limit in TL, percentage rate)
    /// Used for progressive calculation based on dispute amount
    var brackets: [(limit: Double, rate: Double)] { get }
    
    /// Calculates fee using bracket system for agreement cases
    /// - Parameter amount: Dispute amount in Turkish Lira
    /// - Returns: Calculated fee based on progressive brackets
    func calculateBracketFee(for amount: Double) -> Double

    /// Calculates fee using bracket system with detailed breakdown steps
    /// - Parameter amount: Dispute amount in Turkish Lira
    /// - Returns: Tuple of calculated fee and breakdown steps
    func calculateBracketFeeWithBreakdown(for amount: Double) -> (fee: Double, steps: [BracketBreakdownStep])
    
    // MARK: - Validation & Support
    
    /// Validates if dispute type is supported in this tariff
    /// - Parameter disputeType: Dispute type key to validate
    /// - Returns: True if supported, false otherwise
    func supportsDisputeType(_ disputeType: String) -> Bool
    
    /// Returns all supported dispute types for this tariff
    /// - Returns: Array of dispute type keys supported by this tariff
    func getSupportedDisputeTypes() -> [String]
    
    // MARK: - Calculation Methods
    
    /// Calculates mediation fee for monetary disputes without agreement
    /// Uses hourly rate × minimum 2 hours, compared with fixed fee
    /// - Parameters:
    ///   - disputeType: Type of dispute
    ///   - partyCount: Number of parties
    /// - Returns: Higher of (hourly rate × 2) or fixed fee
    func calculateNonAgreementFee(disputeType: String, partyCount: Int) -> Double
    
    /// Calculates mediation fee for monetary disputes with agreement
    /// Uses bracket calculation or minimum fee, whichever is higher
    /// - Parameters:
    ///   - disputeType: Type of dispute
    ///   - amount: Dispute amount in TL
    ///   - partyCount: Number of parties (for minimum fee comparison)
    /// - Returns: Higher of bracket calculation or minimum fee
    func calculateAgreementFee(disputeType: String, amount: Double, partyCount: Int) -> Double

    /// Calculates mediation fee for monetary disputes with agreement, returning detailed breakdown
    /// - Parameters:
    ///   - disputeType: Type of dispute
    ///   - amount: Dispute amount in TL
    ///   - partyCount: Number of parties
    /// - Returns: Tuple of final fee, bracket steps, bracket total, minimum fee threshold, and whether minimum was used
    func calculateAgreementFeeWithBreakdown(disputeType: String, amount: Double, partyCount: Int) -> (fee: Double, bracketSteps: [BracketBreakdownStep], bracketTotal: Double, minimumFee: Double, usedMinimumFee: Bool)
    
    /// Calculates mediation fee for non-monetary disputes
    /// Uses fixed fee based on party count
    /// - Parameters:
    ///   - disputeType: Type of dispute
    ///   - partyCount: Number of parties
    /// - Returns: Fixed fee for the dispute type and party count
    func calculateNonMonetaryFee(disputeType: String, partyCount: Int) -> Double
}

// MARK: - Tariff Protocol Default Implementation
extension TariffProtocol {
    
    // MARK: - Default Display Properties
    
    var displayName: String {
        return "\(year) Tarife"
    }
    
    var isActive: Bool {
        return year == TariffConstants.currentYear
    }
    
    // MARK: - Default Calculation Methods
    
    func getHourlyRate(for disputeType: String) -> Double {
        return hourlyRates[disputeType] ?? hourlyRates[DisputeConstants.DisputeTypeKeys.other] ?? 1000.0
    }
    
    func getFixedFee(for disputeType: String, partyCount: Int) -> Double {
        guard let fees = fixedFees[disputeType] else {
            // Fallback to 'other' dispute type fees
            return fixedFees[DisputeConstants.DisputeTypeKeys.other]?.first ?? 2000.0
        }
        
        // Find the appropriate fee index based on party count
        let thresholds = partyCountThresholds
        for (index, threshold) in thresholds.enumerated() {
            if partyCount <= threshold {
                // Safe array access with bounds checking
                if index < fees.count {
                    return fees[index]
                } else {
                    // If index is out of bounds, return last available fee
                    return fees.last ?? 2000.0
                }
            }
        }
        
        // If no threshold matched, return last fee
        return fees.last ?? 2000.0
    }
    
    func getMinimumFee(for disputeType: String) -> Double {
        // Commercial and partnership dissolution disputes have higher minimum fee
        if disputeType == DisputeConstants.DisputeTypeKeys.commercial ||
           disputeType == DisputeConstants.DisputeTypeKeys.partnershipDissolution {
            return minimumFees["commercial"] ?? 13000.0
        }
        return minimumFees["general"] ?? 9000.0
    }

    // MARK: - Rules of the Tariffs until 2026

    /// Art. 7/6 for commercial disputes and partition of co-ownership, Art. 7/7 for all others
    func minimumFeeRule(for disputeType: String, agreementAmount: Double?) -> MinimumFeeRule {
        let hasHigherMinimum = disputeType == DisputeConstants.DisputeTypeKeys.commercial ||
            disputeType == DisputeConstants.DisputeTypeKeys.partnershipDissolution
        return MinimumFeeRule(fee: getMinimumFee(for: disputeType), paragraph: hasHigherMinimum ? "7/6" : "7/7")
    }

    var distinguishesDisputeTypes: Bool { true }

    var additionalPartyRule: AdditionalPartyRule? { nil }

    var consumerMinistryPartMayChange: Bool { false }

    var articles: TariffArticleNumbers {
        TariffArticleNumbers(tenancyMediation: "7/5", separateClaims: "6/1", serialDisputes: "7/4")
    }
    
    func calculateBracketFee(for amount: Double) -> Double {
        return calculateBracketFeeWithBreakdown(for: amount).fee
    }

    func calculateBracketFeeWithBreakdown(for amount: Double) -> (fee: Double, steps: [BracketBreakdownStep]) {
        var totalFee: Double = 0.0
        var remainingAmount = amount
        var previousLimit: Double = 0.0
        var steps: [BracketBreakdownStep] = []

        for bracket in brackets {
            let bracketLimit = bracket.limit
            let bracketRate = bracket.rate

            if remainingAmount <= 0 {
                break
            }

            let bracketAmount: Double
            if bracketLimit == Double.infinity {
                bracketAmount = remainingAmount
            } else {
                bracketAmount = min(remainingAmount, bracketLimit - previousLimit)
            }

            let fee = bracketAmount * bracketRate
            totalFee += fee

            steps.append(BracketBreakdownStep(
                tierAmount: bracketAmount,
                rate: bracketRate,
                calculatedFee: fee,
                bracketLimit: bracketLimit,
                bracketLowerBound: previousLimit
            ))

            remainingAmount -= bracketAmount
            previousLimit = bracketLimit

            if bracketLimit == Double.infinity {
                break
            }
        }

        return (totalFee, steps)
    }
    
    func supportsDisputeType(_ disputeType: String) -> Bool {
        return hourlyRates.keys.contains(disputeType) && fixedFees.keys.contains(disputeType)
    }
    
    func getSupportedDisputeTypes() -> [String] {
        let hourlyRateTypes = Set(hourlyRates.keys)
        let fixedFeeTypes = Set(fixedFees.keys)
        return Array(hourlyRateTypes.intersection(fixedFeeTypes)).sorted()
    }
    
    // MARK: - Main Calculation Methods
    
    func calculateNonAgreementFee(disputeType: String, partyCount: Int) -> Double {
        // Non-agreement: Use fixed fee multiplied by minimum hours
        let fixedFee = getFixedFee(for: disputeType, partyCount: partyCount)
        return fixedFee * Double(minimumHoursMultiplier)
    }
    
    func calculateAgreementFee(disputeType: String, amount: Double, partyCount: Int) -> Double {
        return calculateAgreementFeeWithBreakdown(disputeType: disputeType, amount: amount, partyCount: partyCount).fee
    }

    func calculateAgreementFeeWithBreakdown(disputeType: String, amount: Double, partyCount: Int) -> (fee: Double, bracketSteps: [BracketBreakdownStep], bracketTotal: Double, minimumFee: Double, usedMinimumFee: Bool) {
        let (bracketFee, steps) = calculateBracketFeeWithBreakdown(for: amount)
        let minimumFee = minimumFeeRule(for: disputeType, agreementAmount: amount).fee
        let usedMinimum = bracketFee < minimumFee
        let finalFee = max(bracketFee, minimumFee)
        return (finalFee, steps, bracketFee, minimumFee, usedMinimum)
    }
    
    func calculateNonMonetaryFee(disputeType: String, partyCount: Int) -> Double {
        // Non-monetary: Use fixed fee multiplied by minimum hours
        let fixedFee = getFixedFee(for: disputeType, partyCount: partyCount)
        return fixedFee * Double(minimumHoursMultiplier)
    }
}

// MARK: - Tariff Validation Protocol
/// Additional protocol for tariff data validation
protocol TariffValidationProtocol {
    
    /// Validates all tariff data for consistency
    /// - Returns: ValidationResult indicating success or failure with details
    func validateTariffData() -> ValidationResult
    
    /// Validates hourly rates are within expected ranges
    /// - Returns: ValidationResult for hourly rates
    func validateHourlyRates() -> ValidationResult
    
    /// Validates fixed fees are properly structured
    /// - Returns: ValidationResult for fixed fees
    func validateFixedFees() -> ValidationResult
    
    /// Validates minimum fees are reasonable
    /// - Returns: ValidationResult for minimum fees
    func validateMinimumFees() -> ValidationResult
    
    /// Validates bracket calculation setup
    /// - Returns: ValidationResult for brackets
    func validateBrackets() -> ValidationResult
    
    /// Validates calculation input for this tariff
    /// - Parameters:
    ///   - disputeType: Type of dispute
    ///   - amount: Dispute amount (optional)
    ///   - partyCount: Number of parties
    /// - Returns: Validation result with success or error details
    func validateCalculationInput(disputeType: String, amount: Double?, partyCount: Int) -> ValidationResult
    
    /// Validates the tariff year is supported
    /// - Returns: ValidationResult for year
    func validateYear() -> ValidationResult
}

// MARK: - Tariff Factory Protocol
/// Protocol for creating tariff instances
protocol TariffFactoryProtocol {
    
    /// Creates a tariff instance for the specified year
    /// - Parameter year: Tariff year to create
    /// - Returns: TariffProtocol instance or nil if year not supported
    static func createTariff(for year: Int) -> TariffProtocol?
    
    /// Returns all available tariff years
    /// - Returns: Array of available years
    static func getAvailableYears() -> [Int]
    
    /// Returns the current active tariff
    /// - Returns: Currently active TariffProtocol instance
    static func getCurrentTariff() -> TariffProtocol
    
    /// Validates if a year is supported
    /// - Parameter year: Year to validate
    /// - Returns: True if supported, false otherwise
    static func isYearSupported(_ year: Int) -> Bool
}

// MARK: - Tariff Factory Implementation
/// Concrete implementation of TariffFactoryProtocol for creating tariff instances
struct TariffFactory: TariffFactoryProtocol {
    
    /// Creates a tariff instance for the specified year
    /// - Parameter year: Tariff year to create (2025, 2026, etc.)
    /// - Returns: TariffProtocol instance or nil if year not supported
    static func createTariff(for year: Int) -> TariffProtocol? {
        // The year → tariff mapping lives only in TariffYear.getTariffProtocol() (exhaustive switch)
        TariffYear(rawValue: year)?.getTariffProtocol()
    }
    
    /// Returns all available tariff years from TariffConstants
    /// - Returns: Array of supported years
    static func getAvailableYears() -> [Int] {
        return TariffConstants.availableYears
    }
    
    /// Returns the current active tariff based on TariffConstants.currentYear
    /// - Returns: Currently active TariffProtocol instance (defaults to 2025 if creation fails)
    static func getCurrentTariff() -> TariffProtocol {
        return createTariff(for: TariffConstants.currentYear) ?? Tariff2025()
    }
    
    /// Validates if a year is supported by checking TariffConstants.availableYears
    /// - Parameter year: Year to validate
    /// - Returns: True if year is in availableYears array, false otherwise
    static func isYearSupported(_ year: Int) -> Bool {
        return TariffConstants.availableYears.contains(year)
    }
}

// MARK: - Default TariffValidationProtocol Implementation
/// Provides default validation implementations for types conforming to both TariffValidationProtocol and TariffProtocol
extension TariffValidationProtocol where Self: TariffProtocol {
    
    func validateTariffData() -> ValidationResult {
        let hourlyValidation = validateHourlyRates()
        if !hourlyValidation.isValid { return hourlyValidation }
        
        let fixedValidation = validateFixedFees()
        if !fixedValidation.isValid { return fixedValidation }
        
        let minimumValidation = validateMinimumFees()
        if !minimumValidation.isValid { return minimumValidation }
        
        let bracketsValidation = validateBrackets()
        if !bracketsValidation.isValid { return bracketsValidation }
        
        return .success
    }
    
    func validateHourlyRates() -> ValidationResult {
        for (disputeType, rate) in hourlyRates {
            guard rate > 0 else {
                return .failure(
                    code: ValidationConstants.Amount.invalidInputErrorCode,
                    message: "Invalid hourly rate for \(disputeType): \(rate)"
                )
            }
        }
        return .success
    }
    
    func validateFixedFees() -> ValidationResult {
        for (disputeType, fees) in fixedFees {
            for (index, fee) in fees.enumerated() {
                guard fee > 0 else {
                    return .failure(
                        code: ValidationConstants.Amount.invalidInputErrorCode,
                        message: "Invalid fixed fee for \(disputeType) at index \(index): \(fee)"
                    )
                }
            }
        }
        return .success
    }
    
    func validateMinimumFees() -> ValidationResult {
        for (category, fee) in minimumFees {
            guard fee > 0 else {
                return .failure(
                    code: ValidationConstants.Amount.invalidInputErrorCode,
                    message: "Invalid minimum fee for \(category): \(fee)"
                )
            }
        }
        return .success
    }
    
    func validateBrackets() -> ValidationResult {
        var previousLimit: Double = 0.0
        for bracket in brackets {
            if bracket.limit <= previousLimit && bracket.limit != Double.infinity {
                return .failure(
                    code: ValidationConstants.Amount.validationErrorCode,
                    message: "Invalid bracket order: \(bracket.limit) <= \(previousLimit)"
                )
            }
            guard bracket.rate > 0 else {
                return .failure(
                    code: ValidationConstants.Amount.invalidInputErrorCode,
                    message: "Invalid bracket rate: \(bracket.rate)"
                )
            }
            previousLimit = bracket.limit
        }
        return .success
    }
    
    func validateCalculationInput(disputeType: String, amount: Double?, partyCount: Int) -> ValidationResult {
        guard supportsDisputeType(disputeType) else {
            return .failure(
                code: ValidationConstants.DisputeType.invalidTypeErrorCode,
                message: NSLocalizedString(LocalizationKeys.Validation.invalidDisputeType, comment: "")
            )
        }
        
        let partyValidation = ValidationConstants.validatePartyCount(partyCount)
        if !partyValidation.isValid {
            return partyValidation
        }
        
        if let amount = amount {
            let amountValidation = ValidationConstants.validateAmount(amount)
            if !amountValidation.isValid {
                return amountValidation
            }
        }
        
        return .success
    }
    
    func validateYear() -> ValidationResult {
        guard TariffConstants.availableYears.contains(year) else {
            return .failure(
                code: ValidationConstants.Year.invalidYearErrorCode,
                message: "Year \(year) is not supported"
            )
        }
        return .success
    }
}

// MARK: - TariffProtocol Convenience Methods
extension TariffProtocol {
    
    /// Validates the tariff data integrity
    func validateData() -> Bool {
        let disputeTypes = DisputeConstants.DisputeTypeKeys.allKeys
        
        for disputeType in disputeTypes {
            guard hourlyRates[disputeType] != nil,
                  fixedFees[disputeType] != nil else {
                return false
            }
        }
        
        var previousLimit: Double = 0.0
        for bracket in brackets {
            if bracket.limit <= previousLimit {
                return false
            }
            previousLimit = bracket.limit
        }
        
        return true
    }
    
    /// Returns a summary of the tariff data
    func getSummary() -> String {
        let supportedTypes = getSupportedDisputeTypes().count
        let minGeneralFee = minimumFees["general"] ?? 0.0
        let minCommercialFee = minimumFees["commercial"] ?? 0.0
        
        return """
        Tariff Year: \(year)
        Supported Dispute Types: \(supportedTypes)
        General Minimum Fee: \(LocalizationHelper.formatCurrency(minGeneralFee))
        Commercial Minimum Fee: \(LocalizationHelper.formatCurrency(minCommercialFee))
        Bracket Count: \(brackets.count)
        Data Status: \(isFinalized ? "Finalized" : "Draft")
        """
    }
}
