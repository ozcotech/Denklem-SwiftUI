//
//  StartScreenView.swift
//  Denklem
//
//  Created by ozkan on 14.11.2025.
//

import SwiftUI

@available(iOS 26.0, *)
struct StartScreenView: View {
    // MARK: - Properties

    @StateObject private var viewModel = StartScreenViewModel()
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.colorScheme) var colorScheme

    /// Tells the tab bar that an opened screen covers the photo (title color of the selected tab)
    @Binding var isPhotoCovered: Bool

    init(isPhotoCovered: Binding<Bool> = .constant(false)) {
        _isPhotoCovered = isPhotoCovered
    }

    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        // Content
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: theme.spacingXXL) {

                    // Header Section at top
                    headerSection

                    // Spacer pushes content to bottom
                    Spacer(minLength: 0)

                    // Primary Action Button
                    primaryActionButton
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.bottom, theme.spacingXXL * 1.6)
                .frame(minHeight: geometry.size.height)
                .frame(maxWidth: .infinity)
            }
            .scrollDisabled(true)
        }
        // Navigation container background: fills the whole screen edge to edge.
        // A plain .background + .ignoresSafeArea() left a white strip under the trailing
        // status bar and tab bar on iPhone Duo.
        .containerBackground(for: .navigation) {
            // Background: Image first, then Gradient overlay on top
            ZStack {
                // Background Image
                Image("AppStartBackground")
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)

                // Gradient Overlay for readability (light: subtle, dark: stronger)
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [Color.black.opacity(0.4), Color.black.opacity(0.6)]
                        : [Color.black.opacity(0.05), Color.black.opacity(0.15)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .accessibilityHidden(true)
            }
            .ignoresSafeArea()
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        // Survey button: Not a toolbar item — toolbar applies opaque glass in light theme.
        // Placed as overlay with .glass(.clear) + .buttonBorderShape(.circle) for a
        // theme-independent transparent circular button (like iOS lock screen buttons).
        .overlay(alignment: .topTrailing) {
            if !viewModel.isSurveyCompleted {
                Button {
                    viewModel.navigateToSurvey = true
                } label: {
                    Image(systemName: "list.bullet")
                        .font(.title3)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                }
                .buttonStyle(.glass(.clear))
                .buttonBorderShape(.circle)
                .padding(.trailing, theme.spacingM)
                .padding(.top, theme.spacingXS)
                .accessibilityLabel(LocalizationKeys.Accessibility.surveyButton.localized)
                .accessibilityHint(LocalizationKeys.Accessibility.surveyButtonHint.localized)
            }
        }
        .navigationDestination(isPresented: $viewModel.navigateToDisputeType) {
            // Quick access: Navigate directly to MediationFeeView
            MediationFeeView(selectedYear: viewModel.selectedYear)
        }
        .navigationDestination(isPresented: $viewModel.navigateToSurvey) {
            SurveyView()
        }
        .onChange(of: viewModel.navigateToDisputeType || viewModel.navigateToSurvey) { _, isOpen in
            isPhotoCovered = isOpen
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(spacing: theme.spacingXS) {
            // App Title - LOCALIZED ✅
            Text(LocalizationKeys.AppInfo.name.localized)
                .font(theme.title2)
                .foregroundColor(.white)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
            
            // App Subtitle - LOCALIZED ✅
            Text(LocalizationKeys.AppInfo.tagline.localized)
                .font(theme.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, theme.spacingXL)
    }
    
    // MARK: - Primary Action Button

    private var primaryActionButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            viewModel.proceedToDisputeType()
        } label: {
            Text(LocalizationKeys.Start.enterButton.localized)
                .font(theme.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: theme.buttonHeightLarge)
                .contentShape(Rectangle())
        }
        .buttonStyle(.glass(.clear))
        .frame(maxWidth: .infinity)
        .accessibilityHint(LocalizationKeys.Accessibility.enterButtonHint.localized)
    }
    
}

// MARK: - Preview

@available(iOS 26.0, *)
struct StartScreenView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Light Mode
            StartScreenView()
                .injectTheme(LightTheme())
                .previewDisplayName("Light Mode")
            
            // Dark Mode
            StartScreenView()
                .injectTheme(DarkTheme())
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
