//
//  TimeCalculationViewModel.swift
//  Denklem
//
//  Created by ozkan on 03.01.2026.
//

import SwiftUI
import Combine

// MARK: - Time Calculation ViewModel
/// ViewModel for TimeCalculationView - manages time calculation logic
@available(iOS 26.0, *)
@MainActor
final class TimeCalculationViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    /// Day of the assignment. Every other day is calculated at once: there is no Calculate button.
    @Published var startDate: Date = Date() {
        didSet { if oldValue != startDate { calculate() } }
    }

    /// Calculation results for all dispute types
    @Published private(set) var results: [DisputeTypeResult] = []

    /// Error message if calculation fails
    @Published private(set) var errorMessage: String?

    /// For the days that are left; the screen sets it again when a new day begins
    @Published var today: Date = Date()

    // MARK: - Computed Properties

    /// One entry per different time limit
    var limits: [TimeLimit] {
        TimeLimit.groups(of: results, start: startDate)
    }

    /// Days the calculation accepts: up to ten years back and one year ahead (TimeCalculator)
    var dateRange: ClosedRange<Date> {
        let calendar = Calendar.current, now = Date()
        // One day inside the limits, so that the time of day never matters
        let first = calendar.date(byAdding: .year, value: -10, to: now).flatMap { calendar.date(byAdding: .day, value: 1, to: $0) }
        let last = calendar.date(byAdding: .year, value: 1, to: now).flatMap { calendar.date(byAdding: .day, value: -1, to: $0) }
        return (first ?? now)...(last ?? now)
    }

    var isStartToday: Bool {
        Calendar.current.isDate(startDate, inSameDayAs: today)
    }

    // MARK: - Private Properties
    
    private let calculator = TimeCalculator()
    
    // MARK: - Initialization
    
    init() {
        // Assigned today: the end dates are there without a tap
        calculate()
    }
    
    // MARK: - Public Methods
    
    /// Performs time calculation for all dispute types
    func calculate() {
        errorMessage = nil
        
        // Calculate for all available dispute types
        let disputeTypes: [DisputeType] = [
            .workerEmployer,
            .commercial,
            .consumer,
            .rent,
            .partnershipDissolution,
            .condominium,
            .neighbor,
            .agriculturalProduction
        ]
        
        var calculatedResults: [DisputeTypeResult] = []
        
        for disputeType in disputeTypes {
            calculator.updateDisputeType(disputeType)
            calculator.updateStartDate(startDate)
            
            let result = calculator.calculate()
            
            if result.isValid {
                calculatedResults.append(
                    DisputeTypeResult(
                        disputeType: disputeType,
                        normalWeeks: result.weekCount,
                        normalDeadline: result.deadline,
                        extendedWeeks: getExtendedWeeks(for: disputeType),
                        extendedDeadline: result.extendedDeadline
                    )
                )
            }
        }
        
        results = calculatedResults
        if results.isEmpty {
            errorMessage = LocalizationKeys.Error.calculationFailed.localized
        }
    }

    /// The screen is a tab and stays alive for days. When a new day begins, the days that are left change, and a
    /// start date that was "today" moves along; a day the user has chosen stays.
    func updateToday(to now: Date = Date()) {
        let calendar = Calendar.current
        let wasToday = isStartToday
        today = now
        if wasToday, !calendar.isDate(startDate, inSameDayAs: now) { startDate = now }
    }

    /// Back to the current date
    func selectToday() {
        today = Date()
        startDate = today
    }

    // MARK: - Private Methods
    
    /// Gets extended week count for dispute type
    private func getExtendedWeeks(for disputeType: DisputeType) -> Int {
        let key = mapDisputeTypeToKey(disputeType)
        let weeks = TariffConstants.timeCalculationDisputeTypes[key] ?? [4, 5]
        return weeks[1] // Extended weeks
    }
    
    /// Maps DisputeType to TariffConstants key
    private func mapDisputeTypeToKey(_ disputeType: DisputeType) -> String {
        switch disputeType {
        case .workerEmployer:
            return "labor_law"
        case .commercial:
            return "commercial_law"
        case .consumer:
            return "consumer_law"
        case .rent:
            return "rental_disputes"
        case .neighbor:
            return "neighbor_law"
        case .condominium:
            return "condominium_law"
        case .family:
            return "labor_law"
        case .partnershipDissolution:
            return "partnership_dissolution"
        case .agriculturalProduction:
            return "agricultural_production"
        case .other:
            return "labor_law"
        }
    }
}

// MARK: - Dispute Type Result Model
/// Result model for a single dispute type time calculation
struct DisputeTypeResult: Identifiable {
    let id = UUID()
    let disputeType: DisputeType
    let normalWeeks: Int
    let normalDeadline: Date
    let extendedWeeks: Int
    let extendedDeadline: Date
}
