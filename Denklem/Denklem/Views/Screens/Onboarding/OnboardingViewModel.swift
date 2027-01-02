//
//  OnboardingViewModel.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI
import Combine

// MARK: - Onboarding Moment
/// What the phone of the introduction shows, in the order in which it happens: each change comes as the plane flies past
enum OnboardingMoment: Int, CaseIterable, Comparable {
    /// Calculations screen
    case calculations, passMediationFee
    /// Mediation Fee screen
    case form, amountBegun, amount, passCalculate, fee, passFee
    /// Details of the fee
    case details, detailRows, passDetailFee, words, end

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    /// Second of the film in which it begins. The flights in `OnboardingRoute` keep to these times.
    var start: Double {
        switch self {
        case .calculations: return 0
        case .passMediationFee: return 1.15
        case .form: return 1.35
        case .amountBegun: return 2.55
        case .amount: return 2.7
        case .passCalculate: return 2.82
        case .fee: return 2.95
        case .passFee: return 3.12
        case .details: return 3.65
        case .detailRows: return 3.95
        case .passDetailFee: return 4.77
        case .words: return 4.95
        case .end: return 6.8
        }
    }

    var animation: Animation {
        switch self {
        case .form, .details: return .timingCurve(0.3, 0.7, 0.2, 1, duration: 0.45)
        case .end: return .smooth(duration: 0.5)
        default: return .smooth(duration: 0.28)
        }
    }

    /// The element below the plane: it lights up for a moment
    var passed: OnboardingPlace? {
        switch self {
        case .passMediationFee: return .mediationFee
        case .amountBegun: return .amount
        case .passCalculate: return .calculate
        case .passFee: return .fee
        case .passDetailFee: return .detailFee
        default: return nil
        }
    }
}

// MARK: - Onboarding ViewModel
/// The film of the introduction, the rule for when it opens, and its example calculation
@available(iOS 26.0, *)
@MainActor
final class OnboardingViewModel: ObservableObject {

    /// What the phone shows right now
    @Published private(set) var moment: OnboardingMoment = .calculations
    /// Second of the film, for the words
    @Published private(set) var time: Double = 0
    /// When the film began, for the plane; nil before it and with Reduce Motion
    @Published private(set) var filmStart: CFTimeInterval?

    var isOver: Bool { moment == .end }

    /// Plays once and stops at the last moment; cancelled when the introduction closes.
    /// With Reduce Motion there is no film, only its last picture.
    func play(reduceMotion: Bool) async {
        guard !reduceMotion else {
            moment = .end
            time = OnboardingWords.end
            return
        }
        // The introduction is still sliding in
        try? await Task.sleep(for: .seconds(0.3))
        guard !Task.isCancelled else { return }

        let clock = ContinuousClock(), start = clock.now
        filmStart = CACurrentMediaTime()
        withAnimation(.linear(duration: OnboardingWords.end)) { time = OnboardingWords.end }
        for next in OnboardingMoment.allCases.dropFirst() {
            try? await clock.sleep(until: start + .seconds(next.start))
            guard !Task.isCancelled else { return }
            withAnimation(next.animation) { moment = next }
        }
    }

    /// Whether the introduction should open, given the version already seen (0 = never)
    nonisolated static func shouldShow(seenVersion: Int) -> Bool {
        seenVersion < AppConstants.Onboarding.version
    }

    // MARK: - Example

    /// Example on the phone. Calculated by the real engine with the tariff in force,
    /// so the introduction never shows a different figure than the app.
    /// The amount lies well above the minimum fee: that would need a note of its own.
    static let exampleDisputeType: DisputeType = .workerEmployer
    static let exampleAmount: Double = 300_000
    static let exampleResult = TariffCalculator.calculateFee(input: CalculationInput(
        disputeType: exampleDisputeType,
        calculationType: .monetary,
        agreementStatus: .agreed,
        partyCount: ValidationConstants.PartyCount.minimum,
        tariffYear: .current,
        disputeAmount: exampleAmount
    ))
}
