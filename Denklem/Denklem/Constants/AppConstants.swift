//
//  AppConstants.swift
//  Denklem
//
//  Created by ozkan on 15.07.2025.
//

import Foundation
import SwiftUI


// MARK: - App Constants
struct AppConstants {
    
    // MARK: - App Information
    static var appName: String {
        Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "Denklem"
    }

    static var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    static var buildNumber: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
    }

    static var bundleIdentifier: String {
        Bundle.main.bundleIdentifier ?? "unknown"
    }
    
    // MARK: - App Store Information
    static let appStoreID = "6746580824"
    static let appStoreURL = "https://apps.apple.com/tr/app/denklem/id6746580824"
    static let appStoreReviewURL = "https://apps.apple.com/tr/app/denklem/id6746580824?action=write-review"
    
    // MARK: - Developer Information
    static let developerName = "Özkan Cömert"
    static let developerEmail = "info@denklem.org"
    static let companyName = "OZCO Studio"
    static let companyWebsite = "https://denklem.org"
    static let githubURL = "https://github.com/ozcotech/Denklem-SwiftUI"
    
    // MARK: - Legal Information
    /// Returns localized tariff name
    static var legislationTitle: String {
        LocalizationKeys.Legislation.tariffName.localized
    }
    /// Returns localized ministry source
    static var legislationSource: String {
        LocalizationKeys.Legislation.ministrySource.localized
    }
    static let legislationURL = "https://www.adalet.gov.tr"
    /// Privacy policy in the given language: the same pages as in App Store Connect
    static func privacyPolicyURL(for language: SupportedLanguage) -> String {
        switch language {
        case .turkish: return "https://ozcotech.github.io/denklem-privacy/"
        case .english: return "https://ozcotech.github.io/Denklem-privacy-en/"
        case .swedish: return "https://ozcotech.github.io/Denklem-sekretess-sv/"
        }
    }
    
    // MARK: - Animation & UI
    static let fastAnimationDuration: Double = 0.2
    static let slowAnimationDuration: Double = 0.5
    
    // MARK: - File Management
    static let temporaryDirectory = "tmp"
    
    // MARK: - UserDefaults Keys
    struct UserDefaultsKeys {
        static let selectedLanguage = "selectedLanguage"
        static let selectedTheme = "selectedTheme"
        static let isFirstLaunch = "isFirstLaunch"
        static let calculationHistory = "calculationHistory"
        static let userPreferences = "userPreferences"
        static let animatedBackground = "animatedBackground"
        static let onboardingVersionSeen = "onboardingVersionSeen"
    }

    // MARK: - Onboarding
    /// The introduction opens once per `version`, not per app version.
    /// Raise `version` only when its content changes, so every user sees it once more.
    /// 1: version 2.6.5. 2: the redesign of 2.7.0. The film with the paper plane (January 2027) keeps 2: everybody had
    /// just seen the introduction a few days before.
    struct Onboarding {
        static let version = 2
    }

    // MARK: - Error Codes
    struct ErrorCodes {
        static let invalidInput = 1001
        static let calculationError = 1002
        static let networkError = 1003
        static let fileError = 1004
        static let validationError = 1005
    }
    
    // MARK: - Debug & Development
    #if DEBUG
    static let isDebugMode = true
    static let isProductionBuild = false
    static let showDebugInfo = true
    static let enableTestData = true
    #else
    static let isDebugMode = false
    static let isProductionBuild = true
    static let showDebugInfo = false
    static let enableTestData = false
    #endif
}

// MARK: - App Constants Extension
extension AppConstants {
    
    /// Returns the legal disclaimer using LocalizationKeys
    static func legalDisclaimer(for year: Int) -> String {
        return String(
            format: NSLocalizedString(LocalizationKeys.About.disclaimer, comment: "Legal disclaimer"),
            year
        )
    }
    
    /// Returns localized app name using LocalizationKeys
    static var localizedAppName: String {
        NSLocalizedString(LocalizationKeys.AppInfo.name, comment: "App name")
    }

    /// Returns localized app tagline using LocalizationKeys
    static var localizedAppTagline: String {
        NSLocalizedString(LocalizationKeys.AppInfo.tagline, comment: "App tagline")
    }

    /// Returns localized app description using LocalizationKeys
    static var localizedAppDescription: String {
        NSLocalizedString(LocalizationKeys.AppInfo.description, comment: "App description")
    }
    
    /// Returns localized contact info using LocalizationKeys
    static var localizedContactInfo: String {
        let emailLabel = NSLocalizedString(LocalizationKeys.Contact.email, comment: "")
        let websiteLabel = NSLocalizedString(LocalizationKeys.Contact.website, comment: "")
        return "\(emailLabel): \(developerEmail)\n\(websiteLabel): \(companyWebsite)"
    }
}

// MARK: - Supported Languages
/// Global enum for supported languages - used throughout the app
enum SupportedLanguage: String, CaseIterable, Identifiable, Hashable, Sendable {
    case turkish = "tr"
    case english = "en"
    case swedish = "sv"
    
    var id: String { rawValue }
    
    /// Returns localized display name for the language
    var displayName: String {
        switch self {
        case .turkish: 
            return NSLocalizedString(LocalizationKeys.Language.turkish, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Turkish language")
        case .english: 
            return NSLocalizedString(LocalizationKeys.Language.english, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "English language")
        case .swedish:
            return NSLocalizedString(LocalizationKeys.Language.swedish, tableName: nil, bundle: Bundle.localizedBundle, value: "Svenska", comment: "Swedish language")
        }
    }
    
    /// The language's name in the language itself, the same whatever the app language is
    var nativeName: String {
        switch self {
        case .turkish: return "Türkçe"
        case .english: return "English"
        case .swedish: return "Svenska"
        }
    }

    /// Returns short name (uppercase language code)
    var shortName: String {
        return rawValue.uppercased()
    }
    
    /// Returns flag emoji for the language
    var flagEmoji: String {
        switch self {
        case .turkish: return "🇹🇷"
        case .english: return "🇺🇸"
        case .swedish: return "🇸🇪"
        }
    }
    
    /// Returns locale identifier for the language
    var localeIdentifier: String {
        switch self {
        case .turkish: return "tr_TR"
        case .english: return "en_US"
        case .swedish: return "sv_SE"
        }
    }
    
    /// Returns the language code
    var code: String {
        return self.rawValue
    }
    
    /// Returns localized language name (alias for displayName)
    var localizedName: String {
        return displayName
    }
    
    /// Returns the opposite language for toggle functionality
    var toggled: SupportedLanguage {
        switch self {
        case .turkish: return .english
        case .english: return .swedish
        case .swedish: return .turkish
        }
    }
    
    /// System image name for the language
    var systemImage: String {
        return "globe"
    }
}
