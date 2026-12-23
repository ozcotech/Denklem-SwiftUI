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
    case home
    case tools
    case legislation
    case settings

    var id: String { rawValue }

    /// Localized title for the tab
    func title(currentLanguage: SupportedLanguage) -> String {
        switch self {
        case .home:
            return NSLocalizedString(LocalizationKeys.TabBar.home, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Home tab")
        case .tools:
            return NSLocalizedString(LocalizationKeys.TabBar.tools, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Tools tab")
        case .legislation:
            return NSLocalizedString(LocalizationKeys.TabBar.legislation, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Legislation tab")
        case .settings:
            return NSLocalizedString(LocalizationKeys.TabBar.settings, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Settings tab")
        }
    }

    /// Clay icon of the tab (DenklemTabIcons.xcassets): gray, the selected tab in color
    func imageName(isSelected: Bool) -> String {
        let name: String
        switch self {
        case .home:
            name = "tab-home"
        case .tools:
            name = "tab-calculate"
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
    @Environment(\.colorScheme) private var colorScheme

    /// Tracks whether the user has opened the app before
    @AppStorage(AppConstants.UserDefaultsKeys.hasSeenOnboarding) private var hasSeenOnboarding: Bool = false

    /// Introduction version already seen (0 = never); independent of hasSeenOnboarding
    @AppStorage(AppConstants.UserDefaultsKeys.onboardingVersionSeen) private var onboardingVersionSeen: Int = 0

    /// Shows the introduction: once per AppConstants.Onboarding.version, or on request from Settings
    @State private var showOnboarding = false

    /// Asks the Calculations tab to open the mediation fee screen
    @State private var openMediationFee = false

    /// Currently selected tab — first launch: home, subsequent: tools
    @State private var selectedTab: TabItem = .home

    /// A screen opened from the start screen (mediation fee, quiz) covers its photo
    @State private var isHomePhotoCovered = false

    /// Selected tariff year (passed from StartScreen or managed here)
    @State private var selectedYear: TariffYear = .current
    
    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID
        
        TabView(selection: $selectedTab) {
            // MARK: - Home Tab
            Tab(value: .home) {
                NavigationStack {
                    StartScreenView(isPhotoCovered: $isHomePhotoCovered)
                }
                .tint(theme.primary)
            } label: {
                tabLabel(.home)
            }

            // MARK: - Tools Tab
            Tab(value: .tools) {
                NavigationStack {
                    DisputeCategoryView(selectedYear: selectedYear, openMediationFee: $openMediationFee)
                }
                .tint(theme.primary)
            } label: {
                tabLabel(.tools)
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
        .tint(selectedTabColor)
        .onAppear {
            if hasSeenOnboarding {
                selectedTab = .tools
            }
            hasSeenOnboarding = true
            showOnboarding = OnboardingViewModel.shouldShow(seenVersion: onboardingVersionSeen)
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView(onFinish: finishOnboarding)
        }
    }

    /// The start screen has a dark photo behind the tab bar. In light mode iOS darkens a blue title
    /// on that gray glass until it is hard to read; white stays white. The screens opened from it have
    /// a light background and need the blue title again.
    private var selectedTabColor: Color {
        selectedTab == .home && !isHomePhotoCovered && colorScheme == .light ? .white : theme.tabSelected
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
        selectedTab = .tools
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
