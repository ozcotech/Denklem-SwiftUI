//
//  TenancyCalculator.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import Foundation

// MARK: - Tenancy Calculator
/// Calculator for tenancy (eviction/determination) fee calculation
/// Legal basis:
/// - Attorney Fee: Attorney Fee Tariff Art. 9/1 (Third Part brackets)
/// - Mediation Fee: Mediation Fee Tariff Art. 7/5, from 2027 on Art. 5/4 (Second Part brackets)
struct TenancyCalculator {

    // MARK: - Attorney Fee Calculation (Article 9/1)

    /// Calculate attorney fee for tenancy disputes
    /// Uses AttorneyFeeConstants.MonetaryBrackets (Third Part) brackets
    /// - When both eviction and determination selected: calculate each separately, then SUM
    /// - Parameter input: TenancyCalculationInput with feeMode = .attorneyFee
    /// - Returns: TenancyAttorneyFeeResult
    static func calculateAttorneyFee(input: TenancyCalculationInput) -> TenancyAttorneyFeeResult {
        // Attorney fee follows the attorney fee tariff year, not the mediation tariff year
        let year = input.attorneyTariffYear.rawValue
        let sulhMinimum = TenancyCalculationConstants.TenancyCourtType.civilPeace.minimumFee(for: year)

        // Calculate total input amount
        var totalInputAmount: Double = 0
        if input.selectedTypes.contains(.eviction), let eviction = input.evictionAmount {
            totalInputAmount += eviction
        }
        if input.selectedTypes.contains(.determination), let determination = input.determinationAmount {
            totalInputAmount += determination
        }

        // Calculate each selected claim separately (conservative interpretation)
        var evictionFee: Double?
        var determinationFee: Double?
        var evictionRawFee: Double?
        var determinationRawFee: Double?
        var isMinimumApplied = false

        if input.selectedTypes.contains(.eviction), let evictionAmount = input.evictionAmount {
            let raw = calculateThirdPartFee(amount: evictionAmount, year: year)
            let final = max(raw, sulhMinimum)
            evictionRawFee = raw
            evictionFee = final
            if final > raw { isMinimumApplied = true }
        }

        if input.selectedTypes.contains(.determination), let determinationAmount = input.determinationAmount {
            let raw = calculateThirdPartFee(amount: determinationAmount, year: year)
            let final = max(raw, sulhMinimum)
            determinationRawFee = raw
            determinationFee = final
            if final > raw { isMinimumApplied = true }
        }

        let finalFee = (evictionFee ?? 0) + (determinationFee ?? 0)
        let originalCalculatedFee: Double?
        if isMinimumApplied {
            originalCalculatedFee = (evictionRawFee ?? evictionFee ?? 0) + (determinationRawFee ?? determinationFee ?? 0)
        } else {
            originalCalculatedFee = nil
        }

        // Generate court minimum warnings
        let courtMinimumWarnings = TenancyCalculationConstants.TenancyCourtType.allCases.map { courtType in
            CourtMinimumWarning(
                courtType: courtType,
                minimumFee: courtType.minimumFee(for: year),
                warningMessage: courtType.warningMessage(for: year)
            )
        }

        return TenancyAttorneyFeeResult(
            fee: finalFee,
            evictionFee: evictionFee,
            determinationFee: determinationFee,
            originalCalculatedFee: originalCalculatedFee,
            isMinimumApplied: isMinimumApplied,
            totalInputAmount: totalInputAmount,
            evictionAmount: input.selectedTypes.contains(.eviction) ? input.evictionAmount : nil,
            determinationAmount: input.selectedTypes.contains(.determination) ? input.determinationAmount : nil,
            courtMinimumWarnings: courtMinimumWarnings,
            tariffYear: year
        )
    }

    // MARK: - Mediation Fee Calculation (Article 7/5, from 2027 on 5/4)

    /// Calculate mediation fee for tenancy disputes
    /// Uses TariffProtocol.calculateBracketFee() (Second Part) brackets
    /// - Eviction: HALF of 1-year rent amount
    /// - Determination: FULL 1-year rent difference
    /// - Both: the fee on the total, and the fees of the second reading (each claim separately)
    /// - Parameter input: TenancyCalculationInput with feeMode = .mediationFee
    /// - Returns: TenancyMediationFeeResult
    static func calculateMediationFee(input: TenancyCalculationInput) -> TenancyMediationFeeResult {
        let tariff = input.tariffYear.getTariffProtocol()
        let evictionAmount = input.selectedTypes.contains(.eviction) ? input.evictionAmount : nil
        let determinationAmount = input.selectedTypes.contains(.determination) ? input.determinationAmount : nil
        let evictionBase = evictionAmount.map { $0 / 2.0 }

        // Minimum fee of the selected tariff for the amount the rates are applied to
        // (rent is not a commercial / partnership dissolution dispute)
        func minimum(for base: Double) -> MinimumFeeRule {
            tariff.minimumFeeRule(for: DisputeConstants.DisputeTypeKeys.rent, agreementAmount: base)
        }

        // On the total: one amount, one fee, one minimum
        let totalBase = (evictionBase ?? 0) + (determinationAmount ?? 0)
        let calculatedFee = tariff.calculateBracketFee(for: totalBase)
        let minimumFee = minimum(for: totalBase).fee
        let isMinimumApplied = calculatedFee < minimumFee

        // Each claim separately: the rates start again and the minimum applies to each fee
        var separateFees: TenancyMediationFeeResult.SeparateFees?
        if let evictionBase, let determinationAmount {
            separateFees = .init(
                calculatedEviction: tariff.calculateBracketFee(for: evictionBase),
                calculatedDetermination: tariff.calculateBracketFee(for: determinationAmount),
                evictionMinimum: minimum(for: evictionBase),
                determinationMinimum: minimum(for: determinationAmount)
            )
        }

        return TenancyMediationFeeResult(
            totalFee: max(calculatedFee, minimumFee),
            originalCalculatedFee: isMinimumApplied ? calculatedFee : nil,
            isMinimumApplied: isMinimumApplied,
            separateFees: separateFees,
            evictionInputAmount: evictionBase,
            evictionOriginalAmount: evictionAmount,
            determinationInputAmount: determinationAmount,
            tariffYear: input.tariffYear.rawValue
        )
    }

    // MARK: - Calculation with Validation

    /// Calculate with input validation
    /// - Parameter input: TenancyCalculationInput to validate and calculate
    /// - Returns: Result containing either attorney/mediation result or ValidationResult error
    static func calculateWithValidation(
        input: TenancyCalculationInput
    ) -> Result<Any, ValidationResult> {
        // Validate input first
        let validation = input.validate()

        guard validation.isValid else {
            return .failure(validation)
        }

        // Calculate based on fee mode
        switch input.feeMode {
        case .attorneyFee:
            let result = calculateAttorneyFee(input: input)
            return .success(result)
        case .mediationFee:
            let result = calculateMediationFee(input: input)
            return .success(result)
        }
    }

    // MARK: - Private Helper Methods

    /// Calculate fee using Third Part brackets (AttorneyFeeConstants)
    /// Progressive bracket calculation: each bracket has a limit (bracket SIZE) and rate
    /// - Parameters:
    ///   - amount: Total amount to calculate fee for
    ///   - year: Tariff year (2025 or 2026)
    /// - Returns: Calculated fee
    private static func calculateThirdPartFee(amount: Double, year: Int) -> Double {
        return BracketCalculator.calculateFee(amount: amount, brackets: getBrackets(for: year))
    }

    /// Returns brackets for specific year from AttorneyFeeConstants
    private static func getBrackets(for year: Int) -> [(limit: Double, rate: Double, cumulativeLimit: Double)] {
        switch year {
        case 2025:
            return AttorneyFeeConstants.MonetaryBrackets2025.brackets
        case 2026:
            return AttorneyFeeConstants.MonetaryBrackets2026.brackets
        case 2027:
            return AttorneyFeeConstants.MonetaryBrackets2027.brackets
        default:
            return getBrackets(for: AttorneyFeeTariffYear.latest.rawValue)
        }
    }
}

// MARK: - Convenience Methods
extension TenancyCalculator {

    /// Quick attorney fee calculation
    static func calculateAttorneyFee(
        tariffYear: AttorneyFeeTariffYear,
        evictionAmount: Double? = nil,
        determinationAmount: Double? = nil
    ) -> TenancyAttorneyFeeResult {
        var selectedTypes: Set<TenancyCalculationConstants.TenancyType> = []
        if evictionAmount != nil { selectedTypes.insert(.eviction) }
        if determinationAmount != nil { selectedTypes.insert(.determination) }

        let input = TenancyCalculationInput(
            feeMode: .attorneyFee,
            selectedTypes: selectedTypes,
            evictionAmount: evictionAmount,
            determinationAmount: determinationAmount,
            tariffYear: .current,
            attorneyTariffYear: tariffYear
        )
        return calculateAttorneyFee(input: input)
    }

    /// Quick mediation fee calculation
    static func calculateMediationFee(
        tariffYear: TariffYear,
        evictionAmount: Double? = nil,
        determinationAmount: Double? = nil
    ) -> TenancyMediationFeeResult {
        var selectedTypes: Set<TenancyCalculationConstants.TenancyType> = []
        if evictionAmount != nil { selectedTypes.insert(.eviction) }
        if determinationAmount != nil { selectedTypes.insert(.determination) }

        let input = TenancyCalculationInput(
            feeMode: .mediationFee,
            selectedTypes: selectedTypes,
            evictionAmount: evictionAmount,
            determinationAmount: determinationAmount,
            tariffYear: tariffYear
        )
        return calculateMediationFee(input: input)
    }
}

// MARK: - Preview & Testing Support
#if DEBUG
extension TenancyCalculator {

    /// Sample results for preview
    static var sampleAttorneyFeeResults: [TenancyAttorneyFeeResult] {
        return [
            // Test 1: Eviction only, 2026, 350K → 56,000 TL
            calculateAttorneyFee(tariffYear: .year2026, evictionAmount: 350_000),
            // Test 2: Eviction only, 2026, 1M → 156,000 TL
            calculateAttorneyFee(tariffYear: .year2026, evictionAmount: 1_000_000),
            // Test 3: Determination only, 2026, 500K → 80,000 TL
            calculateAttorneyFee(tariffYear: .year2026, determinationAmount: 500_000),
            // Test 4: Both, 2026, separate calculation: 1M→156,000 + 200K→32,000 = 188,000 TL
            calculateAttorneyFee(tariffYear: .year2026, evictionAmount: 1_000_000, determinationAmount: 200_000),
            // Test 5: Eviction only, 2025, 1M → 152,000 TL
            calculateAttorneyFee(tariffYear: .year2025, evictionAmount: 1_000_000)
        ]
    }

    /// Sample mediation results for preview
    static var sampleMediationFeeResults: [TenancyMediationFeeResult] {
        return [
            // Test 6: Eviction only, 2026, rent=600K → base=300K → 18,000 TL
            calculateMediationFee(tariffYear: .year2026, evictionAmount: 600_000),
            // Test 7: Determination only, 2026, diff=600K → 36,000 TL
            calculateMediationFee(tariffYear: .year2026, determinationAmount: 600_000),
            // Test 8: Both, 2026, rent=600K, diff=600K → base=900K → 51,000 TL (separately 18K+36K)
            calculateMediationFee(tariffYear: .year2026, evictionAmount: 600_000, determinationAmount: 600_000),
            // Test 9: Both, 2025, rent=400K, diff=400K → base=600K → 33,000 TL (separately 12K+23K)
            calculateMediationFee(tariffYear: .year2025, evictionAmount: 400_000, determinationAmount: 400_000)
        ]
    }

    /// Test calculation verification
    static func verifySampleCalculations() -> [(description: String, passed: Bool)] {
        var results: [(String, Bool)] = []

        // Attorney Fee Tests
        // Test 1: Eviction only, 2026, 350K → bracket=56,000 but Sulh min=30K, so 56,000 TL
        let atty1 = calculateAttorneyFee(tariffYear: .year2026, evictionAmount: 350_000)
        results.append(("Attorney: Eviction 350K 2026 = 56,000", abs(atty1.fee - 56_000) < 1))

        // Test 2: Eviction only, 2026, 1M → 156,000 TL
        let atty2 = calculateAttorneyFee(tariffYear: .year2026, evictionAmount: 1_000_000)
        results.append(("Attorney: Eviction 1M 2026 = 156,000", abs(atty2.fee - 156_000) < 1))

        // Test 3: Determination only, 2026, 500K → 80,000 TL
        let atty3 = calculateAttorneyFee(tariffYear: .year2026, determinationAmount: 500_000)
        results.append(("Attorney: Determination 500K 2026 = 80,000", abs(atty3.fee - 80_000) < 1))

        // Test 4: Both, 2026, separate calculation: 1M→156,000 + 200K→32,000 = 188,000 TL
        let atty4 = calculateAttorneyFee(tariffYear: .year2026, evictionAmount: 1_000_000, determinationAmount: 200_000)
        results.append(("Attorney: Both 1M+200K 2026 = 188,000", abs(atty4.fee - 188_000) < 1))

        // Test 5: Eviction only, 2025, 1M → 152,000 TL
        let atty5 = calculateAttorneyFee(tariffYear: .year2025, evictionAmount: 1_000_000)
        results.append(("Attorney: Eviction 1M 2025 = 152,000", abs(atty5.fee - 152_000) < 1))

        // Test 5b: Eviction only, 2027, 1M → 800K×16% + 200K×15% = 158,000 TL (Sulh min 40K)
        let atty5b = calculateAttorneyFee(tariffYear: .year2027, evictionAmount: 1_000_000)
        results.append(("Attorney: Eviction 1M 2027 = 158,000", abs(atty5b.fee - 158_000) < 1))

        // Test 5c: Eviction only, 2027, 200K → 32,000 < Sulh min → 40,000 TL
        let atty5c = calculateAttorneyFee(tariffYear: .year2027, evictionAmount: 200_000)
        results.append(("Attorney: Eviction 200K 2027 = 40,000 (Sulh min)", abs(atty5c.fee - 40_000) < 1))

        // Mediation Fee Tests
        // Test 6: Eviction only, 2026, rent=600K → base=300K → 18,000 TL
        let med6 = calculateMediationFee(tariffYear: .year2026, evictionAmount: 600_000)
        results.append(("Mediation: Eviction 600K 2026 = 18,000", abs(med6.totalFee - 18_000) < 1))

        // Test 7: Determination only, 2026, diff=600K → 36,000 TL
        let med7 = calculateMediationFee(tariffYear: .year2026, determinationAmount: 600_000)
        results.append(("Mediation: Determination 600K 2026 = 36,000", abs(med7.totalFee - 36_000) < 1))

        // Test 8: Both, 2026, rent=600K, diff=600K → base=900K → 51,000 TL (separately 18K+36K)
        let med8 = calculateMediationFee(tariffYear: .year2026, evictionAmount: 600_000, determinationAmount: 600_000)
        results.append(("Mediation: Both 600K+600K 2026 = 51,000", abs(med8.totalFee - 51_000) < 1))

        // Test 9: Both, 2025, rent=400K, diff=400K → base=600K → 33,000 TL (separately 12K+23K)
        let med9 = calculateMediationFee(tariffYear: .year2025, evictionAmount: 400_000, determinationAmount: 400_000)
        results.append(("Mediation: Both 400K+400K 2025 = 33,000", abs(med9.totalFee - 33_000) < 1))

        return results
    }
}
#endif
