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
        .navigationDestination(isPresented: $viewModel.navigateToDisputeType) {
            // Quick access: Navigate directly to MediationFeeView
            MediationFeeView(selectedYear: viewModel.selectedYear)
        }
        .onChange(of: viewModel.navigateToDisputeType) { _, isOpen in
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

    /// Exactly as large as the tab bar below it: 62 points high, 21 points from the edges of the screen
    /// (measured on iOS 27.3, the system does not tell these sizes)
    private static let buttonHeight: CGFloat = 62
    private static let buttonMargin: CGFloat = 21

    private var primaryActionButton: some View {
        Button {
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
            viewModel.proceedToDisputeType()
        } label: {
            HStack {
                Text(LocalizationKeys.Start.enterButton.localized)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.white)
                    // Clear glass lets the photo through: a soft shadow keeps the text crisp on light areas
                    .shadow(color: .black.opacity(0.3), radius: 3, y: 1)

                Spacer()

                ActionArrow()
            }
            .padding(.leading, theme.spacingL)
            // The arrow keeps one distance to the edge on three sides
            .padding(.trailing, (Self.buttonHeight - ActionArrow.size) / 2)
            .frame(height: Self.buttonHeight)
            .contentShape(Capsule())
        }
        // The glass gives the press response
        .buttonStyle(GlassLabelButtonStyle())
        .glassEffect(.clear.interactive(), in: Capsule())
        .padding(.horizontal, Self.buttonMargin - theme.spacingM)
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
