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
    /// End dates of a mediation: a calculation of its own, not a fee, needed for every file
    case time
    case legislation
    case settings

    var id: String { rawValue }

    /// Localized title for the tab
    func title(currentLanguage: SupportedLanguage) -> String {
        switch self {
        case .home:
            return NSLocalizedString(LocalizationKeys.TabBar.home, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Home tab")
        case .time:
            return NSLocalizedString(LocalizationKeys.TabBar.time, tableName: nil, bundle: Bundle.localizedBundle, value: "", comment: "Time tab")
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
        case .time:
            name = "tab-time"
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
    @Environment(\.scenePhase) private var scenePhase

    /// Introduction version already seen (0 = never)
    @AppStorage(AppConstants.UserDefaultsKeys.onboardingVersionSeen) private var onboardingVersionSeen: Int = 0

    /// Shows the introduction: once per AppConstants.Onboarding.version, or on request from Settings
    @State private var showOnboarding = false

    /// A new value starts the Home tab again at the home screen
    @State private var homeStart = 0

    /// Currently selected tab
    @State private var selectedTab: TabItem = .home

    /// Day on the calendar of the Time tab
    @State private var today = Calendar.current.component(.day, from: Date())
    
    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID
        
        TabView(selection: $selectedTab) {
            // MARK: - Home Tab
            Tab(value: .home) {
                NavigationStack {
                    DisputeCategoryView()
                }
                .id(homeStart)
                .tint(theme.primary)
            } label: {
                tabLabel(.home)
            }

            // MARK: - Time Tab
            Tab(value: .time) {
                NavigationStack {
                    TimeCalculationView()
                }
                .tint(theme.primary)
            } label: {
                tabLabel(.time)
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
        // A new day: at midnight, or while the app was in the background
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { updateToday() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            updateToday()
        }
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
            let isSelected = selectedTab == tab
            let name = tab.imageName(isSelected: isSelected)
            if tab == .time {
                TimeTabIcon.image(named: name, isSelected: isSelected, day: today, colorScheme: colorScheme)
            } else {
                Image(name)
            }
        }
    }

    private func updateToday() {
        today = Calendar.current.component(.day, from: Date())
    }

    /// Skip or Start: marks the introduction as seen and closes it. The home screen is behind it, with the
    /// button the introduction has just shown, also when a calculation was open in the Home tab before.
    private func finishOnboarding() {
        onboardingVersionSeen = AppConstants.Onboarding.version
        selectedTab = .home
        homeStart += 1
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
