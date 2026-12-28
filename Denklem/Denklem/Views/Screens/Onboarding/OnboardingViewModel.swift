//
//  OnboardingViewModel.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI
import Combine

// MARK: - Onboarding Moment
/// One moment of the story on the phone of the introduction, in the order in which they happen
enum OnboardingMoment: Int, CaseIterable, Comparable {
    /// Calculations screen
    case calculations, focusMediationFee, touchMediationFee
    /// Mediation Fee screen
    case form, focusDisputeType, touchDisputeType, disputeType, touchAmount, amountBegun, amount, touchCalculate, fee, touchFee
    /// Details of the fee
    case details, detailRows

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    /// How long it stays on the screen
    var seconds: Double {
        switch self {
        // Longer: the introduction is still sliding in
        case .calculations: return 1.6
        case .form: return 1
        case .focusMediationFee, .focusDisputeType: return 0.75
        case .touchMediationFee, .touchDisputeType, .touchAmount, .touchCalculate, .touchFee: return 0.65
        case .disputeType: return 0.5
        case .amountBegun: return 0.3
        case .amount: return 0.6
        case .fee: return 1.8
        case .details: return 0.4
        case .detailRows: return 3
        }
    }

    /// Slower when the camera goes a long way
    var animation: Animation {
        switch self {
        case .calculations, .focusMediationFee, .form, .focusDisputeType, .details: return .smooth(duration: 0.7)
        default: return .smooth(duration: 0.45)
        }
    }
}

// MARK: - Onboarding ViewModel
/// Steps and story of the introduction, the rule for when it opens, and its example calculation
@available(iOS 26.0, *)
@MainActor
final class OnboardingViewModel: ObservableObject {

    // MARK: - Published Properties

    /// Current step (0-based)
    @Published var page = 0

    /// What the phone shows right now
    @Published private(set) var moment: OnboardingMoment = .calculations

    // MARK: - Steps

    /// The part of the story that belongs to each step. It plays once and stops at its last moment, where the
    /// next step goes on: starting over again and again was confusing (user, 2026-12-26).
    static let stories = stories(asksDisputeType: asksDisputeType)

    /// Without the question about the dispute type when the form does not ask it (tariffs from 2027 on)
    static func stories(asksDisputeType: Bool) -> [[OnboardingMoment]] {
        [
            [.calculations, .focusMediationFee, .touchMediationFee, .form],
            [.form]
                + (asksDisputeType ? [.focusDisputeType, .touchDisputeType, .disputeType] : [])
                + [.touchAmount, .amountBegun, .amount, .touchCalculate, .fee],
            [.fee, .touchFee, .details, .detailRows]
        ]
    }

    /// One picture that says enough on its own, for Reduce Motion
    static let stills: [OnboardingMoment] = [.touchMediationFee, .fee, .detailRows]

    var pageCount: Int { Self.stories.count }

    var isLastPage: Bool { page == pageCount - 1 }

    // MARK: - Public Methods

    /// Shows the next step; on the last one finishes the introduction
    func next(onFinish: () -> Void) {
        if isLastPage {
            onFinish()
        } else {
            page += 1
        }
    }

    func previous() {
        page = max(page - 1, 0)
    }

    /// Plays the story of the current step once; cancelled by the next step or when the introduction closes
    func play(reduceMotion: Bool) async {
        guard !reduceMotion else {
            moment = Self.stills[page]
            return
        }
        for next in Self.stories[page] {
            withAnimation(next.animation) { moment = next }
            try? await Task.sleep(for: .seconds(next.seconds))
            guard !Task.isCancelled else { return }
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
    /// Whether the form of the example has the question about the dispute type
    static let asksDisputeType = exampleResult.input.tariffYear.getTariffProtocol().distinguishesDisputeTypes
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
