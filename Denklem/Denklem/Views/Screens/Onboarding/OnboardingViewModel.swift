//
//  OnboardingViewModel.swift
//  Denklem
//
//  Created by ozkan on 06.12.2026.
//

import SwiftUI
import Combine

// MARK: - Onboarding ViewModel
/// Page state of the introduction, the rule for when it opens, and its example calculation
@available(iOS 26.0, *)
@MainActor
final class OnboardingViewModel: ObservableObject {

    // MARK: - Published Properties

    /// Current page (0-based)
    @Published var page = 0

    // MARK: - Computed Properties

    let pageCount = 3

    var isLastPage: Bool { page == pageCount - 1 }

    // MARK: - Public Methods

    /// Shows the next page; on the last one finishes the introduction
    func next(onFinish: () -> Void) {
        if isLastPage {
            onFinish()
        } else {
            page += 1
        }
    }

    /// Whether the introduction should open, given the version already seen (0 = never)
    nonisolated static func shouldShow(seenVersion: Int) -> Bool {
        seenVersion < AppConstants.Onboarding.version
    }

    // MARK: - Example

    /// Example shown on pages 2 and 3. Calculated by the real engine with the tariff in force,
    /// so the introduction never shows a different figure than the app.
    static let exampleDisputeType: DisputeType = .workerEmployer
    static let exampleAmount: Double = 100_000
    static let exampleResult = TariffCalculator.calculateFee(input: CalculationInput(
        disputeType: exampleDisputeType,
        calculationType: .monetary,
        agreementStatus: .agreed,
        partyCount: ValidationConstants.PartyCount.minimum,
        tariffYear: .current,
        disputeAmount: exampleAmount
    ))
}
