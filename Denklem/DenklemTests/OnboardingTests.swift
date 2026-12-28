//
//  OnboardingTests.swift
//  DenklemTests
//
//  Created by ozkan on 26.12.2026.
//

import XCTest
@testable import Denklem

/// The story of the introduction and its example
@available(iOS 26.0, *)
@MainActor
final class OnboardingTests: XCTestCase {

    /// Every step tells its part in the right order and begins where the one before it ended:
    /// the phone never jumps back when the next step opens
    func testStories() {
        for asksDisputeType in [true, false] {
            let stories = OnboardingViewModel.stories(asksDisputeType: asksDisputeType)
            XCTAssertEqual(stories.count, 3)
            for story in stories {
                XCTAssertEqual(story, story.sorted())
                XCTAssertEqual(Set(story).count, story.count)
            }
            for (story, next) in zip(stories, stories.dropFirst()) {
                XCTAssertEqual(story.last, next.first)
            }
            // The introduction shows the question about the dispute type exactly when the form asks it
            let question: Set<OnboardingMoment> = [.focusDisputeType, .touchDisputeType, .disputeType]
            XCTAssertEqual(Set(stories.joined()),
                           asksDisputeType ? Set(OnboardingMoment.allCases) : Set(OnboardingMoment.allCases).subtracting(question))
        }
        XCTAssertEqual(OnboardingViewModel.asksDisputeType, TariffYear.current != .year2027)
        XCTAssertEqual(OnboardingViewModel.stories, OnboardingViewModel.stories(asksDisputeType: OnboardingViewModel.asksDisputeType))
    }

    /// Reduce Motion: one still picture per step, taken from the story of that step
    func testStillPictures() async {
        let form = OnboardingViewModel()
        XCTAssertEqual(OnboardingViewModel.stills.count, OnboardingViewModel.stories.count)
        for page in 0..<form.pageCount {
            form.page = page
            await form.play(reduceMotion: true)
            XCTAssertEqual(form.moment, OnboardingViewModel.stills[page])
            XCTAssertTrue(OnboardingViewModel.stories[page].contains(form.moment))
        }
    }

    /// The story plays once and stops at its last moment
    func testStoryPlaysOnce() async {
        let form = OnboardingViewModel()
        await form.play(reduceMotion: false)
        XCTAssertEqual(form.moment, OnboardingViewModel.stories[0].last)
        XCTAssertEqual(form.page, 0)
    }

    func testStepsForwardAndBack() {
        let form = OnboardingViewModel()
        var isFinished = false
        form.previous()
        XCTAssertEqual(form.page, 0)
        form.next { isFinished = true }
        form.next { isFinished = true }
        XCTAssertTrue(form.isLastPage)
        XCTAssertFalse(isFinished)
        form.previous()
        XCTAssertEqual(form.page, 1)
        form.next { isFinished = true }
        form.next { isFinished = true }
        XCTAssertTrue(isFinished)
        XCTAssertEqual(form.page, 2)
    }

    /// The example must stay above the minimum fee, also with the next tariff: its note is not drawn
    func testExample() throws {
        let result = OnboardingViewModel.exampleResult
        let breakdown = result.mediationFee.calculationBreakdown
        XCTAssertNil(result.minimumFeeNote)
        XCTAssertEqual(result.amount, try XCTUnwrap(breakdown.bracketTotal), accuracy: 0.001)
        XCTAssertGreaterThan(result.amount, try XCTUnwrap(breakdown.minimumFeeThreshold))
        XCTAssertEqual(result.input.tariffYear, .current)
    }
}
