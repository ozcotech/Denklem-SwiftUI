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
        XCTAssertTrue(OnboardingViewModel.shouldShow(seenVersion: 1), "users of 2.6.5 see the new one once")
        XCTAssertFalse(OnboardingViewModel.shouldShow(seenVersion: AppConstants.Onboarding.version))
    }

    /// The home screen fits every iPhone without scrolling, and its buttons grow with the screen
    func testDisputeCategoryLayout_fitsEveryIPhone() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("DisputeCategoryLayout requires iOS 26") }
        // Available sizes measured on simulators: iPhone SE, Duo (folded), 14, 17 / 18 Pro, Air
        let sizes: [CGSize] = [(375, 510), (382, 562), (390, 660), (402, 675), (420, 707)].map { CGSize(width: $0.0, height: $0.1) }
        var previous: DisputeCategoryLayout?
        for (availableWidth, availableHeight) in sizes.map({ ($0.width, $0.height) }) {
            let layout = DisputeCategoryLayout(availableHeight: availableHeight, availableWidth: availableWidth, theme: LightTheme())
            XCTAssertLessThanOrEqual(layout.totalHeight, availableHeight + 0.001, "fits in \(availableHeight) pt")
            XCTAssertGreaterThanOrEqual(layout.rowHeight, DisputeCategoryLayout.minRowHeight)
            XCTAssertTrue(DisputeCategoryLayout.headerHeightRange.contains(layout.headerHeight))
            // Title, subtitle and icon of the Mediation Fee card fit into its height, and it is the largest button
            let mainText = (layout.cardTitleFontSize + layout.cardSubtitleFontSize) * DisputeCategoryLayout.lineHeightFactor + 3
            XCTAssertLessThanOrEqual(max(mainText, layout.cardIconSize), layout.mainButtonHeight - 22, "main button fits in \(availableHeight) pt")
            XCTAssertGreaterThan(layout.mainButtonHeight, layout.rowHeight * 1.05)
            // Icon and two title lines fit inside the button (glass padding excluded)…
            let inner = layout.rowHeight - DisputeCategoryLayout.glassVerticalPadding
            XCTAssertLessThanOrEqual(layout.buttonContentHeight, inner + 0.001, "button content fits in \(availableHeight) pt")
            // …without empty bands: at most 20 pt of air above and below a two-line title
            XCTAssertLessThanOrEqual((inner - layout.buttonContentHeight) / 2, 20, "no empty bands in \(availableHeight) pt")
            XCTAssertTrue(DisputeCategoryLayout.titleFontRange.contains(layout.titleFontSize))
            XCTAssertTrue(DisputeCategoryLayout.iconSizeRange.contains(layout.iconSize))
            if let previous {
                XCTAssertGreaterThanOrEqual(layout.rowHeight, previous.rowHeight, "rows grow with the screen")
                XCTAssertGreaterThanOrEqual(layout.titleFontSize, previous.titleFontSize, "text grows with the rows")
                XCTAssertGreaterThanOrEqual(layout.iconSize, previous.iconSize, "icons grow with the rows")
            }
            previous = layout
        }
        // iPhone SE keeps today's text size; the largest phones get the largest
        XCTAssertEqual(DisputeCategoryLayout(availableHeight: 510, availableWidth: 375, theme: LightTheme()).titleFontSize, 13)
        XCTAssertEqual(DisputeCategoryLayout(availableHeight: 707, availableWidth: 420, theme: LightTheme()).titleFontSize, 17)
        // iPhone Duo (folded): with a higher photo iOS draws the clock black on the dark sleeve
        XCTAssertLessThanOrEqual(DisputeCategoryLayout(availableHeight: 562, availableWidth: 382, theme: LightTheme()).headerHeight, 198)
        // The icons have their full size from iPhone 14 on
        XCTAssertEqual(DisputeCategoryLayout(availableHeight: 660, availableWidth: 390, theme: LightTheme()).iconSize, 52)
    }

    /// No word of a title breaks or shrinks next to the icon, in any language on any iPhone
    @MainActor
    func testHomeScreenTitlesFit() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("DisputeCategoryLayout requires iOS 26") }
        let languageBefore = LocaleManager.shared.currentLanguage
        defer { LocaleManager.shared.setLanguage(languageBefore) }
        // iPhone SE, 13 mini, Duo (folded), 14, 17 / 18 Pro, Air, Pro Max
        for (width, height): (CGFloat, CGFloat) in [(375, 510), (375, 628), (382, 562), (390, 660), (402, 675), (420, 707), (440, 750)] {
            let layout = DisputeCategoryLayout(availableHeight: height, availableWidth: width, theme: LightTheme())
            for language in SupportedLanguage.allCases {
                LocaleManager.shared.setLanguage(language)
                // Mediation Fee card: title and subtitle on one line, at full size, left of the arrow
                let arrow = UIImage(
                    systemName: "chevron.right",
                    withConfiguration: UIImage.SymbolConfiguration(pointSize: DisputeCategoryLayout.cardArrowFontSize, weight: .semibold)
                )
                let arrowRoom = try XCTUnwrap(arrow).size.width + DisputeCategoryLayout.cardArrowInset + 2 * layout.iconSpacing
                let cardTextWidth = width - 2 * LightTheme().spacingM - DisputeCategoryLayout.glassHorizontalPadding
                    - layout.iconSize - layout.iconSpacing - arrowRoom
                for (text, size, weight) in [
                    (DisputeCategoryType.mediationFee.displayName, layout.cardTitleFontSize, UIFont.Weight.bold),
                    (LocalizationKeys.DisputeCategory.mediationFeeSubtitle.localized, layout.cardSubtitleFontSize, .medium)
                ] {
                    let textWidth = (text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
                    XCTAssertLessThanOrEqual(textWidth, cardTextWidth, "\(text) in \(width) × \(height)")
                }
                for category in DisputeCategoryViewModel.calculationCategories {
                    for word in category.displayName.split(whereSeparator: \.isWhitespace) {
                        XCTAssertLessThanOrEqual(
                            DisputeCategoryLayout.wordWidth(String(word), titleFontSize: layout.titleFontSize), layout.titleWidth,
                            "\(word) in \(width) × \(height)"
                        )
                    }
                }
            }
        }
    }

    /// Every small button of the home screen has an icon, the grid is full, and the mediation fee is not among them
    @MainActor
    func testHomeScreenButtons() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("DisputeCategoryViewModel requires iOS 26") }
        let categories = DisputeCategoryViewModel.calculationCategories
        XCTAssertEqual(categories.count, 2 * DisputeCategoryLayout.rowCount)
        XCTAssertEqual(Set(categories).count, categories.count)
        XCTAssertFalse(categories.contains(.mediationFee))
        for category in categories + [.mediationFee] {
            XCTAssertNotNil(category.cardImageName.flatMap { UIImage(named: $0) }, "\(category)")
        }
    }

    /// Every tab has its two icons and a title in all languages
    func testTabs() throws {
        guard #available(iOS 26.0, *) else { throw XCTSkip("TabItem requires iOS 26") }
        XCTAssertEqual(TabItem.allCases, [.home, .time, .legislation, .settings])
        for tab in TabItem.allCases {
            for isSelected in [true, false] {
                XCTAssertNotNil(UIImage(named: tab.imageName(isSelected: isSelected)), "\(tab)")
            }
            for language in SupportedLanguage.allCases {
                XCTAssertFalse(tab.title(currentLanguage: language).isEmpty, "\(tab)")
            }
        }
    }

}
