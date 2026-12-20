//
//  DenklemTests.swift
//  DenklemTests
//
//  Created by ozkan on 15.07.2025.
//

import XCTest
@testable import Denklem

final class DenklemTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    func testExample() throws {
        // This is an example of a functional test case.
        // Use XCTAssert and related functions to verify your tests produce the correct results.
        // Any test you write for XCTest can be annotated as throws and async.
        // Mark your test throws to produce an unexpected failure when your test encounters an uncaught error.
        // Mark your test async to allow awaiting for asynchronous code to complete. Check the results with assertions afterwards.
    }

    func testPerformanceExample() throws {
        // This is an example of a performance test case.
        self.measure {
            // Put the code you want to measure the time of here.
        }
    }

    func testSMM_vatIncluded_withholdingIncluded_legalPerson_math() throws {
        let input = SMMCalculationInput(amount: 4_520.00, calculationType: .vatIncludedWithholdingIncluded)
        let result = SMMCalculator.calculateSMM(input: input)

        let legal = result.legalPersonResult

        // Expected (20% VAT, 20% withholding)
        // Gross (VAT excluded) = 4520 / 1.2 = 3766.666...
        // VAT = 753.333...
        // Withholding = 753.333...
        // Net = 3013.333...
        // Collected from payer (VAT included minus withholding) = 3766.666...
        XCTAssertEqual(legal.brutFee, 3_766.6667, accuracy: 0.01)
        XCTAssertEqual(legal.kdv, 753.3333, accuracy: 0.01)
        XCTAssertEqual(legal.stopaj, 753.3333, accuracy: 0.01)
        XCTAssertEqual(legal.netFee, 3_013.3333, accuracy: 0.01)
        XCTAssertEqual(legal.tahsilEdilecekTutar, 3_766.6667, accuracy: 0.01)
    }

    /// The introduction opens for new users and once after an update, then never again
    func testOnboarding_shownOncePerVersion() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("OnboardingViewModel requires iOS 26") }
        XCTAssertTrue(OnboardingViewModel.shouldShow(seenVersion: 0))
        XCTAssertFalse(OnboardingViewModel.shouldShow(seenVersion: AppConstants.Onboarding.version))
    }

    /// The Calculations screen fits every iPhone without scrolling, and its buttons grow with the screen
    func testDisputeCategoryLayout_fitsEveryIPhone() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("DisputeCategoryLayout requires iOS 26") }
        // Available heights measured on simulators: iPhone SE, Duo (folded), 14, 17 / 18 Pro, Air
        var previous: DisputeCategoryLayout?
        for availableHeight: CGFloat in [510, 562, 660, 675, 707] {
            let layout = DisputeCategoryLayout(availableHeight: availableHeight, theme: LightTheme())
            XCTAssertLessThanOrEqual(layout.totalHeight, availableHeight + 0.001, "fits in \(availableHeight) pt")
            XCTAssertGreaterThanOrEqual(layout.rowHeight, DisputeCategoryLayout.minRowHeight)
            XCTAssertTrue(DisputeCategoryLayout.headerHeightRange.contains(layout.headerHeight))
            // The glass card lies on the header photo, with photo left above it
            XCTAssertLessThan(layout.cardHeight + DisputeCategoryLayout.photoMargin, layout.headerHeight)
            // The blue and green groups stand apart by a wider gap than the rows
            XCTAssertGreaterThan(layout.groupSpacing, layout.rowSpacing)
            // Tile and two title lines fit inside the button (glass padding excluded)…
            let inner = layout.rowHeight - DisputeCategoryLayout.glassVerticalPadding
            XCTAssertLessThanOrEqual(layout.buttonContentHeight, inner + 0.001, "button content fits in \(availableHeight) pt")
            // …without empty bands: at most 20 pt of air above and below a two-line title
            XCTAssertLessThanOrEqual((inner - layout.buttonContentHeight) / 2, 20, "no empty bands in \(availableHeight) pt")
            XCTAssertTrue(DisputeCategoryLayout.titleFontRange.contains(layout.titleFontSize))
            XCTAssertTrue(DisputeCategoryLayout.tileSizeRange.contains(layout.tileSize))
            if let previous {
                XCTAssertGreaterThanOrEqual(layout.rowHeight, previous.rowHeight, "rows grow with the screen")
                XCTAssertGreaterThanOrEqual(layout.titleFontSize, previous.titleFontSize, "text grows with the rows")
                XCTAssertGreaterThanOrEqual(layout.tileSize, previous.tileSize, "tiles grow with the rows")
            }
            previous = layout
        }
        // iPhone SE keeps today's text size; the largest phones get the largest
        XCTAssertEqual(DisputeCategoryLayout(availableHeight: 510, theme: LightTheme()).titleFontSize, 13)
        XCTAssertEqual(DisputeCategoryLayout(availableHeight: 707, theme: LightTheme()).titleFontSize, 17)
    }

}
