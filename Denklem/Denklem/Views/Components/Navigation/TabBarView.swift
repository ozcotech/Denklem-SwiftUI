//
//  TabBarView.swift
//  Denklem
//
//  Created by ozkan on 31.12.2025.
//

import SwiftUI

// MARK: - Tab Items
/// Enum representing available tabs in the app
enum TabItem: String, CaseIterable, Identifiable, Hashable {
    /// The calculations: the app has no separate start screen
    case home
    case legislation
    case settings

    var id: String { rawValue }

    /// Localized title for the tab
    func title(currentLanguage: SupportedLanguage) -> String {
        switch self {
        case .home:
            return NSLocalizedString(LocalizationKeys.TabBar.home, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Home tab")
        case .legislation:
            return NSLocalizedString(LocalizationKeys.TabBar.legislation, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Legislation tab")
        case .settings:
            return NSLocalizedString(LocalizationKeys.TabBar.settings, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Settings tab")
        }
    }

    /// Clay icon of the tab (DenklemTabIcons.xcassets): gray, the selected tab in color.
    /// The catalog also keeps a calculator, "tab-calculate", that no tab uses at the moment.
    func imageName(isSelected: Bool) -> String {
        let name: String
        switch self {
        case .home:
            name = "tab-home"
        case .legislation:
            name = "tab-legislation"
        case .settings:
            name = "tab-settings"
        }
        return isSelected ? "\(name)-on" : name
    }

    /// Accessibility label for the tab
    func accessibilityLabel(currentLanguage: SupportedLanguage) -> String {
        return title(currentLanguage: currentLanguage)
    }
}

// MARK: - Tab Bar View
/// Main tab bar view using iOS 26 native TabView with Liquid Glass effect
@available(iOS 26.0, *)
struct TabBarView: View {
    
    // MARK: - Properties

    @StateObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme

    /// Introduction version already seen (0 = never)
    @AppStorage(AppConstants.UserDefaultsKeys.onboardingVersionSeen) private var onboardingVersionSeen: Int = 0

    /// Shows the introduction: once per AppConstants.Onboarding.version, or on request from Settings
    @State private var showOnboarding = false

    /// Asks the home screen to open the mediation fee screen
    @State private var openMediationFee = false

    /// Currently selected tab
    @State private var selectedTab: TabItem = .home
    
    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID
        
        TabView(selection: $selectedTab) {
            // MARK: - Home Tab
            Tab(value: .home) {
                NavigationStack {
                    DisputeCategoryView(openMediationFee: $openMediationFee)
                }
                .tint(theme.primary)
            } label: {
                tabLabel(.home)
            }

            // MARK: - Legislation Tab
            Tab(value: .legislation) {
                NavigationStack {
                    LegislationView()
                }
                .tint(theme.primary)
            } label: {
                tabLabel(.legislation)
            }

            // MARK: - Settings Tab
            Tab(value: .settings) {
                NavigationStack {
                    AboutView(onReplayOnboarding: { showOnboarding = true })
                }
                .tint(theme.primary)
            } label: {
                tabLabel(.settings)
            }
        }
        // Colors only the title of the selected tab: the contents set their own tint above
        .tint(theme.tabSelected)
        .onAppear {
            showOnboarding = OnboardingViewModel.shouldShow(seenVersion: onboardingVersionSeen)
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(onFinish: finishOnboarding)
        }
    }

    /// Title and icon of a tab; the icon keeps its own colors (rendering mode "original" in the catalog)
    private func tabLabel(_ tab: TabItem) -> some View {
        Label {
            Text(tab.title(currentLanguage: localeManager.currentLanguage))
        } icon: {
            Image(tab.imageName(isSelected: selectedTab == tab))
        }
    }

    /// Skip or Start: marks the introduction as seen and closes it, opening the mediation fee
    /// screen behind it while it slides away
    private func finishOnboarding() {
        onboardingVersionSeen = AppConstants.Onboarding.version
        selectedTab = .home
        openMediationFee = true
        showOnboarding = false
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct TabBarView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Light Mode
            TabBarView()
                .injectTheme(LightTheme())
                .injectLocaleManager()
                .previewDisplayName("Light Mode")
            
            // Dark Mode
            TabBarView()
                .injectTheme(DarkTheme())
                .injectLocaleManager()
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
