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
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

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
                VStack(spacing: layout.cardSpacing) {
                    Button {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        viewModel.selectCategory(.mediationFee)
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: DisputeCategoryType.mediationFee.systemImage)
                                .font(.system(size: 40, weight: .semibold))
                                .foregroundStyle(theme.primary)
                                .accessibilityHidden(true)
                            Text(DisputeCategoryType.mediationFee.displayName)
                                .font(theme.footnote)
                                .fontWeight(.semibold)
                                .foregroundStyle(theme.textPrimary)
                            Text(LocalizationKeys.DisputeCategory.mediationFeeSubtitle.localized)
                                .font(theme.caption2)
                                .foregroundStyle(theme.textSecondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .contentShape(Rectangle())
                    }
                    // Liquid Glass button style (clear when animated background is on)
                    .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
                    .buttonBorderShape(.roundedRectangle(radius: theme.cornerRadiusXXL))
                    .frame(height: layout.cardHeight)
                    .shadow(color: theme.primary.opacity(0.25), radius: 6)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(DisputeCategoryType.mediationFee.displayName)
                    .accessibilityHint(LocalizationKeys.Accessibility.mediationFeeButtonHint.localized)

                    DisputeSectionCard(
                        title: viewModel.specialCalculationsTitle,
                        categories: viewModel.specialCalculations,
                        shortcutCategories: viewModel.shortcutCalculations,
                        cardColor: theme.cardSpecial,
                        rowHeight: layout.rowHeight,
                        rowSpacing: layout.rowSpacing,
                        onCategoryTap: viewModel.selectCategory
                    )

                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, layout.topPadding)
                .padding(.bottom, layout.bottomPadding)
                .frame(minHeight: geometry.size.height, alignment: .top)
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
        .sheet(isPresented: $viewModel.showReinstatementSheet) {
            ReinstatementSheet(selectedYear: viewModel.selectedYear)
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
