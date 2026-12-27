//
//  TimeLimit.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import Foundation

// MARK: - Time Limit
/// One time limit with all dispute types that share it. The eight dispute types have only a few different
/// limits (3 + 1, 6 + 2 and 2 + 1 weeks), so the screen shows one card per limit and not the same dates again and again.
struct TimeLimit: Identifiable {
    /// Day of the assignment
    let start: Date
    let normalWeeks: Int
    let extendedWeeks: Int
    /// Last day without the extension
    let deadline: Date
    /// Last day with the extension
    let extendedDeadline: Date
    let disputeTypes: [DisputeType]

    var id: String { "\(normalWeeks)-\(extendedWeeks)" }

    /// Puts results with equal weeks together, in the order of the results
    static func groups(of results: [DisputeTypeResult], start: Date) -> [TimeLimit] {
        var order: [[Int]] = []
        for result in results where !order.contains([result.normalWeeks, result.extendedWeeks]) {
            order.append([result.normalWeeks, result.extendedWeeks])
        }
        return order.compactMap { weeks in
            let group = results.filter { [$0.normalWeeks, $0.extendedWeeks] == weeks }
            guard let first = group.first else { return nil }
            return TimeLimit(
                start: start,
                normalWeeks: first.normalWeeks,
                extendedWeeks: first.extendedWeeks,
                deadline: first.normalDeadline,
                extendedDeadline: first.extendedDeadline,
                disputeTypes: group.map(\.disputeType)
            )
        }
    }

    // MARK: - Texts

    /// "3 + 1 hafta"
    var title: String {
        String(format: LocalizationKeys.TimeCalculation.weeksSum.localized, normalWeeks, extendedWeeks - normalWeeks)
    }

    /// "İşçi-İşveren, Tüketici, Kira, …"
    var shortNames: String {
        disputeTypes.map(\.shortName).joined(separator: ", ")
    }

    // MARK: - Status

    enum Status: Equatable {
        /// Days until the end without the extension
        case running(days: Int)
        case lastDay
        /// Only the extension is left
        case extended(days: Int)
        case lastExtendedDay
        case ended

        var text: String {
            typealias Keys = LocalizationKeys.TimeCalculation
            switch self {
            case .running(let days):
                return String(format: (days == 1 ? Keys.dayLeft : Keys.daysLeft).localized, days)
            case .lastDay:
                return Keys.lastDay.localized
            case .extended(let days):
                return String(format: (days == 1 ? Keys.extensionDayLeft : Keys.extensionDaysLeft).localized, days)
            case .lastExtendedDay:
                return Keys.extensionLastDay.localized
            case .ended:
                return Keys.ended.localized
            }
        }
    }

    func status(on today: Date) -> Status {
        let days = Self.days(from: today, to: deadline)
        if days > 0 { return .running(days: days) }
        if days == 0 { return .lastDay }
        let extendedDays = Self.days(from: today, to: extendedDeadline)
        if extendedDays > 0 { return .extended(days: extendedDays) }
        return extendedDays == 0 ? .lastExtendedDay : .ended
    }

    /// Days since the assignment; the day of the assignment itself does not count
    func daysPassed(on today: Date) -> Int {
        Self.days(from: start, to: today)
    }

    /// Part of the normal time limit and of the extension that has passed, each from 0 to 1
    func progress(on today: Date) -> (normal: Double, extension: Double) {
        let passed = Double(daysPassed(on: today)), normal = Double(normalWeeks * 7)
        let extra = Double((extendedWeeks - normalWeeks) * 7)
        return (min(max(passed / normal, 0), 1), min(max((passed - normal) / extra, 0), 1))
    }

    /// Whole calendar days, whatever the time of day is
    static func days(from first: Date, to second: Date) -> Int {
        let calendar = Calendar.current
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: first), to: calendar.startOfDay(for: second)).day ?? 0
    }
}

// MARK: - Legal Basis

extension DisputeType {

    /// Law and article with the time limit for the mediator, nil for dispute types without one
    var timeLimitBasis: String? {
        switch self {
        case .workerEmployer: return Self.basis("7036", "3/10")
        case .commercial: return Self.basis("6102", "5/A-2")
        case .consumer, .rent, .partnershipDissolution, .condominium, .neighbor: return Self.basis("6325", "18/A-9")
        case .agriculturalProduction: return Self.basis("5488", "13/2-e")
        case .family, .other: return nil
        }
    }

    private static func basis(_ law: String, _ article: String) -> String {
        String(format: LocalizationKeys.TimeCalculation.legalBasis.localized, law, article)
    }

    /// Full name on the Time Calculation screen
    var timeLimitName: String {
        switch self {
        case .workerEmployer:
            return LocalizationKeys.TimeCalculation.laborLaw.localized
        case .commercial:
            return LocalizationKeys.TimeCalculation.commercialLaw.localized
        case .consumer:
            return LocalizationKeys.TimeCalculation.consumerLaw.localized
        case .rent:
            return LocalizationKeys.TimeCalculation.rentalDisputes.localized
        case .partnershipDissolution:
            return LocalizationKeys.TimeCalculation.partnershipDissolution.localized
        case .condominium:
            return LocalizationKeys.TimeCalculation.condominiumLaw.localized
        case .neighbor:
            return LocalizationKeys.TimeCalculation.neighborLaw.localized
        case .agriculturalProduction:
            return LocalizationKeys.TimeCalculation.agriculturalProduction.localized
        case .family, .other:
            return displayName
        }
    }
}
