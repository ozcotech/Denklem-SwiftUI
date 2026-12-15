//
//  DisputeCategoryLayout.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import CoreGraphics

// MARK: - Dispute Category Layout
/// Heights of the Calculations screen, derived from the available height, so the
/// Mediation Fee card and the button rows fill the screen on every iPhone:
/// no empty bands on large phones, no scrolling on iPhone SE.
@available(iOS 26.0, *)
struct DisputeCategoryLayout {

    // MARK: - Limits

    /// Button rows below the Mediation Fee card (2 columns)
    static let rowCount = 4

    /// Whole button height (glass padding included): room for three text lines at the minimum,
    /// not oversized on large phones
    static let rowHeightRange: ClosedRange<CGFloat> = 64...112

    /// Mediation Fee card height
    static let cardHeightRange: ClosedRange<CGFloat> = 110...230

    /// Share of the free height the card gets before the rows are sized
    static let cardShare: CGFloat = 0.3

    // MARK: - Sizes

    let cardHeight: CGFloat
    let rowHeight: CGFloat

    // Gaps and padding, taken from the theme and used by the view as well

    /// Between the card and the buttons
    let sectionSpacing: CGFloat
    /// Between the button rows; also the column gap, so the buttons form an even grid
    let rowSpacing: CGFloat
    let topPadding: CGFloat
    let bottomPadding: CGFloat

    /// Gaps and padding together
    private let fixedHeight: CGFloat

    /// Height of the whole content
    var totalHeight: CGFloat {
        fixedHeight + cardHeight + rowHeight * CGFloat(Self.rowCount)
    }

    // MARK: - Initialization

    init(availableHeight: CGFloat, theme: ThemeProtocol) {
        sectionSpacing = theme.spacingM
        rowSpacing = theme.spacingS
        topPadding = theme.spacingXS
        bottomPadding = theme.spacingS
        fixedHeight = topPadding + sectionSpacing + rowSpacing * CGFloat(Self.rowCount - 1) + bottomPadding

        let free = max(0, availableHeight - fixedHeight)
        let cardEstimate = Self.clamp(free * Self.cardShare, to: Self.cardHeightRange)
        // Whole points: no sub-pixel overflow after the screen rounds the frames
        let row = Self.clamp(((free - cardEstimate) / CGFloat(Self.rowCount)).rounded(.down), to: Self.rowHeightRange)

        rowHeight = row
        // When the rows reach their limit, the card takes what is left (within its own limits)
        cardHeight = Self.clamp((free - row * CGFloat(Self.rowCount)).rounded(.down), to: Self.cardHeightRange)
    }

    private static func clamp(_ value: CGFloat, to range: ClosedRange<CGFloat>) -> CGFloat {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
