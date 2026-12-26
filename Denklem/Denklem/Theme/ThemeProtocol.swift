//
//  ThemeProtocol.swift
//  Denklem
//
//  Created by ozkan on 09.10.2025.
//

import SwiftUI

/// Protocol defining the theme interface for the app
/// Supports both Light and Dark modes with Liquid Glass design
@available(iOS 26.0, *)
protocol ThemeProtocol {
    // MARK: - Colors
    
    /// Primary brand color - used for main actions and highlights
    var primary: Color { get }
    
    /// The primary color for text and small line icons: dark blue in light mode, where the light blue
    /// is too pale on white and on the animated sky; the same as `primary` in dark mode
    var primaryText: Color { get }
    
    /// Secondary brand color - used for supporting elements
    var secondary: Color { get }
    
    /// Background color for main views
    var background: Color { get }
    
    /// Surface color for cards and elevated elements
    var surface: Color { get }
    
    /// Elevated surface color for layered components
    var surfaceElevated: Color { get }
    
    /// Primary text color - main content
    var textPrimary: Color { get }
    
    /// Secondary text color - supporting content
    var textSecondary: Color { get }
    
    /// Tertiary text color - hints and disabled text
    var textTertiary: Color { get }
    
    /// Border color for dividers and outlines
    var border: Color { get }
    
    /// Success state color - positive feedback
    var success: Color { get }
    
    /// Vivid sky blue: the background of the introduction
    var iconBlue: Color { get }

    /// Time Calculation: the normal time (blue) and the extension (orange). Dark enough in light mode, bright in
    /// dark mode. The soft tones are for the days that are still to come, the labels and the calendar.
    var timeNormal: Color { get }
    var timeNormalSoft: Color { get }
    var timeExtension: Color { get }
    var timeExtensionSoft: Color { get }

    /// Title of the selected tab: the app's navy in light mode, its light tone in dark mode
    var tabSelected: Color { get }

    /// Glass tint of the main button of a form: the app's navy in both modes, for white text
    var action: Color { get }

    /// Glass tint of the main button of the home screen: livelier than `action`, because the clear glass lets the
    /// background through and the navy turns gray there
    var homeAction: Color { get }

    /// Raised part of a form control (plus and minus), like the selected part of a segmented control
    var segment: Color { get }

    /// Text of the parts of a segmented control that are not selected
    var segmentText: Color { get }
    
    /// Warning state color - caution feedback
    var warning: Color { get }
    
    /// Error state color - negative feedback
    var error: Color { get }
    
    /// The error color for text: the same red in light mode, a lighter one in dark mode,
    /// where `error` is too dark to read on the cards
    var errorText: Color { get }

    /// Outline color for borders and dividers
    var outline: Color { get }
    
    /// Fill color for subtle backgrounds
    var fill: Color { get }

    /// Main category card background color
    var cardMain: Color { get }

    /// Special calculations card background color
    var cardSpecial: Color { get }

    /// Other calculations card background color
    var cardOther: Color { get }
    
    // MARK: - Typography
    
    /// Large title font - main headings (34pt)
    var largeTitle: Font { get }
    
    /// Title font - section headings (28pt)
    var title: Font { get }
    
    /// Title 2 font - subsection headings (22pt)
    var title2: Font { get }
    
    /// Title 3 font - card headings (20pt)
    var title3: Font { get }
    
    /// Headline font - emphasized text (17pt semibold)
    var headline: Font { get }
    
    /// Body font - main content (17pt)
    var body: Font { get }
    
    /// Callout font - supporting content (16pt)
    var callout: Font { get }
    
    /// Subheadline font - metadata (15pt)
    var subheadline: Font { get }
    
    /// Footnote font - minor details (13pt)
    var footnote: Font { get }
    
    /// Caption font - labels and hints (12pt)
    var caption: Font { get }
    
    /// Caption 2 font - smallest text (11pt)
    var caption2: Font { get }

    /// Calculated fee on the result cards of all screens (40pt)
    var feeAmount: Font { get }
    
    // MARK: - Dimensions
    
    /// Extra small spacing (4pt)
    var spacingXS: CGFloat { get }
    
    /// Small spacing (8pt)
    var spacingS: CGFloat { get }
    
    /// Medium spacing (16pt)
    var spacingM: CGFloat { get }
    
    /// Large spacing (24pt)
    var spacingL: CGFloat { get }
    
    /// Extra large spacing (32pt)
    var spacingXL: CGFloat { get }
    
    /// Extra extra large spacing (48pt)
    var spacingXXL: CGFloat { get }
    
    /// Small corner radius (8pt)
    var cornerRadiusS: CGFloat { get }
    
    /// Medium corner radius (12pt)
    var cornerRadiusM: CGFloat { get }
    
    /// Large corner radius (16pt)
    var cornerRadiusL: CGFloat { get }
    
    /// Extra large corner radius (20pt)
    var cornerRadiusXL: CGFloat { get }

    /// Extra extra large corner radius (26pt)
    var cornerRadiusXXL: CGFloat { get }

    /// Standard border width (1pt)
    var borderWidth: CGFloat { get }
    
    /// Thick border width (2pt)
    var borderWidthThick: CGFloat { get }
    
    /// Standard icon size (24pt)
    var iconSize: CGFloat { get }
    
    /// Large icon size (32pt)
    var iconSizeLarge: CGFloat { get }
    
    /// Standard button height (44pt) - iOS minimum touch target
    var buttonHeight: CGFloat { get }
    
    /// Large button height (56pt) - iOS 26 extra-large control
    var buttonHeightLarge: CGFloat { get }
    
    // MARK: - Shapes
    
    /// Returns a rounded rectangle with specified corner radius size
    func roundedRectangle(_ size: CornerRadiusSize) -> RoundedRectangle
    
    /// Capsule shape for pills and buttons
    var capsuleShape: Capsule { get }
    
    // MARK: - Animations
    
    /// Standard animation duration (0.3s)
    var animationDuration: Double { get }
    
    /// Fast animation duration (0.2s)
    var fastAnimationDuration: Double { get }
    
    /// Slow animation duration (0.5s)
    var slowAnimationDuration: Double { get }
    
    /// Spring animation response (0.5)
    var springResponse: Double { get }
    
    /// Spring animation damping (0.7)
    var springDamping: Double { get }
}

// MARK: - Default Implementations

@available(iOS 26.0, *)
extension ThemeProtocol {

    // MARK: - Card Colors

    var primaryText: Color { primary }
    var action: Color { Color("AppAction") }
    var homeAction: Color { Color("AppHomeAction") }

    var timeNormal: Color { Color("AppTimeNormal") }
    var timeNormalSoft: Color { Color("AppTimeNormalSoft") }
    var timeExtension: Color { Color("AppTimeExtension") }
    var timeExtensionSoft: Color { Color("AppTimeExtensionSoft") }

    /// Orange for the text of a reminder, dark enough to be read on a light card
    var reminder: Color { Color("AppReminder") }
    var segment: Color { Color("AppSegment") }
    var segmentText: Color { Color("AppSegmentText") }
    var cardMain: Color { primary.opacity(0.12) }
    var cardSpecial: Color { secondary.opacity(0.12) }
    var cardOther: Color { fill.opacity(0.5) }

    // MARK: - Typography

    var largeTitle: Font { .system(size: 34, weight: .bold, design: .default) }
    var title: Font { .system(size: 28, weight: .bold, design: .default) }
    var title2: Font { .system(size: 22, weight: .bold, design: .default) }
    var title3: Font { .system(size: 20, weight: .semibold, design: .default) }
    var headline: Font { .system(size: 17, weight: .semibold, design: .default) }
    var body: Font { .system(size: 17, weight: .regular, design: .default) }
    var callout: Font { .system(size: 16, weight: .regular, design: .default) }
    var subheadline: Font { .system(size: 15, weight: .regular, design: .default) }
    var footnote: Font { .system(size: 13, weight: .regular, design: .default) }
    var caption: Font { .system(size: 12, weight: .regular, design: .default) }
    var caption2: Font { .system(size: 11, weight: .regular, design: .default) }
    var feeAmount: Font { .system(size: 40, weight: .bold, design: .rounded) }

    // MARK: - Dimensions

    var spacingXS: CGFloat { 4 }
    var spacingS: CGFloat { 8 }
    var spacingM: CGFloat { 16 }
    var spacingL: CGFloat { 24 }
    var spacingXL: CGFloat { 32 }
    var spacingXXL: CGFloat { 48 }

    var cornerRadiusS: CGFloat { 8 }
    var cornerRadiusM: CGFloat { 12 }
    var cornerRadiusL: CGFloat { 16 }
    var cornerRadiusXL: CGFloat { 20 }
    var cornerRadiusXXL: CGFloat { 26 }

    var borderWidth: CGFloat { 1 }
    var borderWidthThick: CGFloat { 2 }

    var iconSize: CGFloat { 24 }
    var iconSizeLarge: CGFloat { 32 }

    var buttonHeight: CGFloat { 44 }
    var buttonHeightLarge: CGFloat { 56 }

    // MARK: - Shapes

    func roundedRectangle(_ size: CornerRadiusSize) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: size.value(from: self))
    }

    var capsuleShape: Capsule { Capsule() }

    // MARK: - Animations

    var animationDuration: Double { 0.3 }
    var fastAnimationDuration: Double { 0.2 }
    var slowAnimationDuration: Double { 0.5 }
    var springResponse: Double { 0.5 }
    var springDamping: Double { 0.7 }
}

// MARK: - Supporting Types

/// Corner radius size categories
enum CornerRadiusSize {
    case small      // 8pt
    case medium     // 12pt
    case large      // 16pt
    case extraLarge // 20pt
    case extraExtraLarge // 26pt

    @available(iOS 26.0, *)
    func value(from theme: ThemeProtocol) -> CGFloat {
        switch self {
        case .small: return theme.cornerRadiusS
        case .medium: return theme.cornerRadiusM
        case .large: return theme.cornerRadiusL
        case .extraLarge: return theme.cornerRadiusXL
        case .extraExtraLarge: return theme.cornerRadiusXXL
        }
    }
}

// MARK: - Theme Type Enum

/// Available theme types
enum ThemeType: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"

    /// Returns the corresponding theme instance
    @available(iOS 26.0, *)
    var theme: ThemeProtocol {
        switch self {
        case .light:
            return LightTheme()
        case .dark:
            return DarkTheme()
        }
    }

    /// Display name for the theme
    var displayName: String {
        return rawValue
    }
}

// MARK: - Appearance Mode Enum

/// User-selectable appearance modes including system option
enum AppearanceMode: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case system = "system"
}
