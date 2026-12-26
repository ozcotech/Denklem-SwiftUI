//
//  DisputeCategoryView.swift
//  Denklem
//
//  Created by ozkan on 01.01.2026.
//

import SwiftUI

// MARK: - Dispute Category View
/// The home screen of the app: the calculations as small buttons and, within reach of the thumb right above the
/// tab bar, the mediation fee as the main button. Time Calculation has its own tab.
/// Uses Apple native Liquid Glass button styles
@available(iOS 26.0, *)
struct DisputeCategoryView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel: DisputeCategoryViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.dismiss) private var dismiss

    // MARK: - Initialization
    
    /// Set by the introduction's Start button: opens the mediation fee screen
    @Binding private var openMediationFee: Bool

    init(selectedYear: TariffYear = .current, openMediationFee: Binding<Bool> = .constant(false)) {
        _viewModel = StateObject(wrappedValue: DisputeCategoryViewModel(selectedYear: selectedYear))
        _openMediationFee = openMediationFee
    }
    
    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        GeometryReader { geometry in
            // Photo and row heights follow the available height: the buttons fill the screen
            let layout = DisputeCategoryLayout(availableHeight: geometry.size.height, theme: theme)

            ScrollView {
                VStack(spacing: layout.sectionSpacing) {
                    // The header photo lies behind this space
                    Color.clear
                        .frame(height: layout.headerHeight)

                    DisputeSectionCard(
                        categories: viewModel.calculationCategories,
                        layout: layout,
                        onCategoryTap: viewModel.selectCategory
                    )

                    // The texts come from here, so they follow language changes
                    MediationFeeCard(
                        title: DisputeCategoryType.mediationFee.displayName,
                        subtitle: LocalizationKeys.DisputeCategory.mediationFeeSubtitle.localized,
                        accessibilityHint: LocalizationKeys.Accessibility.mediationFeeButtonHint.localized,
                        layout: layout
                    ) {
                        viewModel.selectCategory(.mediationFee)
                    }
                    .padding(.horizontal, DisputeCategoryLayout.mainButtonMargin - theme.spacingM)
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, layout.topPadding)
                .padding(.bottom, layout.bottomPadding)
                .frame(minHeight: geometry.size.height, alignment: .top)
            }
            // Handshake photo behind the status bar and the title; stays in place
            .background(alignment: .top) {
                CalculationsHeaderPhoto(
                    height: geometry.safeAreaInsets.top + layout.topPadding + layout.headerHeight
                )
                .ignoresSafeArea()
            }
        }
        .tabBarGrass()
        .animatedBackground()
        // The tab says "Home", the screen carries the name of the app
        .navigationTitle(LocalizationKeys.AppInfo.name.localized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $viewModel.navigateToDisputeType) {
            MediationFeeView(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToSMMCalculation) {
            SMMCalculationView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToAttorneyFee) {
            // Attorney fee uses its own tariff year (the one in force today), not the mediation year
            AttorneyFeeView()
        }
        .navigationDestination(isPresented: $viewModel.navigateToTenancySpecial) {
            TenancySelectionView(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToSerialDisputes) {
            SerialDisputesView(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToReinstatement) {
            ReinstatementView(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToConsumerDispute) {
            ConsumerDisputeView(selectedYear: viewModel.selectedYear)
        }
        .onChange(of: openMediationFee, initial: true) { _, open in
            guard open else { return }
            openMediationFee = false
            viewModel.selectCategory(.mediationFee)
        }
    }
}


// MARK: - Preview

@available(iOS 26.0, *)
struct DisputeCategoryView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Light Mode
            NavigationStack {
                DisputeCategoryView(selectedYear: .year2025)
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Light Mode")

            // Dark Mode
            NavigationStack {
                DisputeCategoryView(selectedYear: .year2025)
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
