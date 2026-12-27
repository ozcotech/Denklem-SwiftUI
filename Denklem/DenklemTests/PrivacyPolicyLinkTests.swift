//
//  PrivacyPolicyLinkTests.swift
//  DenklemTests
//
//  Created by ozkan on 27.12.2026.
//

import XCTest
@testable import Denklem

/// Settings open the privacy policy in the language of the app.
/// Before the fix every language got the English page.
@available(iOS 26.0, *)
@MainActor
final class PrivacyPolicyLinkTests: XCTestCase {

    private var languageBefore: SupportedLanguage?

    override func setUp() async throws {
        languageBefore = LocaleManager.shared.currentLanguage
    }

    override func tearDown() async throws {
        if let languageBefore {
            LocaleManager.shared.setLanguage(languageBefore)
        }
    }

    func testPrivacyPolicy_opensInTheLanguageOfTheApp() {
        let settings = AboutViewModel()
        for language in SupportedLanguage.allCases {
            LocaleManager.shared.setLanguage(language)
            settings.loadSections()  // AboutView does this when the language changes
            let title = LocalizationKeys.Legal.privacyPolicy.localized
            let row = settings.sections.flatMap(\.items).first { $0.title == title }
            XCTAssertEqual(row?.action, .openURL(AppConstants.privacyPolicyURL(for: language)), language.code)
        }
    }

    func testPrivacyPolicy_everyLanguageHasItsOwnPage() {
        let pages = SupportedLanguage.allCases.map(AppConstants.privacyPolicyURL(for:))
        XCTAssertEqual(Set(pages).count, SupportedLanguage.allCases.count)
        for page in pages {
            XCTAssertEqual(URL(string: page)?.host(), "ozcotech.github.io", page)
        }
    }
}
