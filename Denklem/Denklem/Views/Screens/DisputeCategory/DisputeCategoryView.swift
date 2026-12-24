//
//  DisputeCategoryView.swift
//  Denklem
//
//  Created by ozkan on 01.01.2026.
//

import SwiftUI

// MARK: - Dispute Category View
/// Displays dispute category selection (Monetary, Non-Monetary, Time, SMM)
/// First screen after year selection in the calculation flow
/// Uses Apple native Liquid Glass button styles
@available(iOS 26.0, *)
struct DisputeCategoryView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel: DisputeCategoryViewModel
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @Environment(\.dismiss) private var dismiss

    // MARK: - Initialization
    
    /// Set by the introduction's Start button: opens the mediation fee screen
    @Binding private var openMediationFee: Bool

    init(selectedYear: TariffYear, openMediationFee: Binding<Bool> = .constant(false)) {
        _viewModel = StateObject(wrappedValue: DisputeCategoryViewModel(selectedYear: selectedYear))
        _openMediationFee = openMediationFee
    }
    
    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        GeometryReader { geometry in
            // Card and row heights follow the available height: the buttons fill the screen
            let layout = DisputeCategoryLayout(availableHeight: geometry.size.height, theme: theme)

            ScrollView {
                VStack(spacing: layout.sectionSpacing) {
                    // Glass card at the lower end of the header photo
                    // (texts come from here, so they follow language changes)
                    MediationFeeCard(
                        title: DisputeCategoryType.mediationFee.displayName,
                        subtitle: LocalizationKeys.DisputeCategory.mediationFeeSubtitle.localized,
                        accessibilityHint: LocalizationKeys.Accessibility.mediationFeeButtonHint.localized,
                        layout: layout
                    ) {
                        viewModel.selectCategory(.mediationFee)
                    }
                    .padding(.bottom, DisputeCategoryLayout.photoMargin)
                    .frame(height: layout.headerHeight, alignment: .bottom)

                    DisputeSectionCard(
                        categories: viewModel.calculationCategories,
                        layout: layout,
                        onCategoryTap: viewModel.selectCategory
                    )
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, layout.topPadding)
                .padding(.bottom, layout.bottomPadding)
                .frame(minHeight: geometry.size.height, alignment: .top)
            }
            // Handshake photo behind the status bar, the title and the card; stays in place
            .background(alignment: .top) {
                CalculationsHeaderPhoto(
                    height: geometry.safeAreaInsets.top + layout.topPadding + layout.headerHeight
                )
                .ignoresSafeArea()
            }
            // Grass under the animated sky, behind the tab bar; stays in place. Only where it fits
            // below the buttons: on iPhone Duo the tab bar is a side column
            .background {
                if isAnimatedBackground, geometry.safeAreaInsets.bottom >= TabBarGrass.height {
                    TabBarGrass()
                }
            }
        }
        .animatedBackground()
        // Navigation bar title for Tools screen ("Hesaplama Araçları" / "Calculation Tools")
        .navigationTitle(LocalizationKeys.Tools.title.localized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $viewModel.navigateToDisputeType) {
            MediationFeeView(selectedYear: viewModel.selectedYear)
        }
        .sheet(isPresented: $viewModel.navigateToTimeCalculation) {
            TimeCalculationSheet()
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
        .sheet(isPresented: $viewModel.showSerialDisputesSheet) {
            SerialDisputesSheet(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToReinstatement) {
            ReinstatementView(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToConsumerDispute) {
            ConsumerDisputeView(selectedYear: viewModel.selectedYear)
        }
        .alert(
            LocalizationKeys.General.comingSoonTitle.localized,
            isPresented: $viewModel.showComingSoonAlert
        ) {
            Button(LocalizationKeys.General.close.localized, role: .cancel) { }
        } message: {
            Text(LocalizationKeys.General.comingSoonMessage.localized)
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
