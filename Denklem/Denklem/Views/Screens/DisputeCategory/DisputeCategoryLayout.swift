//
//  DisputeCategoryLayout.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import CoreGraphics

// MARK: - Dispute Category Layout
/// Sizes of the Calculations screen, derived from the available height:
/// - Text and icons grow from iPhone SE to iPhone Air (they cannot grow more: the width is used up).
/// - Button rows are only as tall as their content needs plus some air, so there are no empty bands
///   inside the buttons (as in the reference: icon and title with even margins).
/// - The header (the visible photo with the Mediation Fee card at its lower end) takes the rest of
///   the height (up to a share of the screen), so nothing scrolls on iPhone SE and nothing is left
///   empty on large phones.
@available(iOS 26.0, *)
struct DisputeCategoryLayout {

    // MARK: - Limits

    /// Button rows below the header (2 columns)
    static let rowCount = 4

    /// The rows come in two groups with a wider gap between them
    static let rowsPerGroup = 2
    static var groupCount: Int { rowCount / rowsPerGroup }

    /// Available heights of the smallest (iPhone SE) and largest (iPhone Air) screens;
    /// text and icons grow between them
    static let growthHeights: ClosedRange<CGFloat> = 510...707

    /// Button title size (SE … Air)
    static let titleFontRange: ClosedRange<CGFloat> = 13...17

    /// Icon edge (clay icon left of the title): 2.8 × the title size, up to the 44 pt it is drawn for.
    /// Smaller on small screens so the title keeps its width: the widest word ("Konsument-") must
    /// fit next to the icon at the largest font on every iPhone.
    static let iconFontRatio: CGFloat = 2.8
    static let iconSizeRange: ClosedRange<CGFloat> = 36...44

    /// Round chevron of the Mediation Fee card: 2.5 × the title size
    static let chevronFontRatio: CGFloat = 2.5
    static let chevronSizeRange: ClosedRange<CGFloat> = 30...42

    /// SF line height is about 1.2 × the font size. Titles are one or two lines; the one Swedish
    /// three-line title ("Åter- / insättning / av anställd") shrinks slightly to fit.
    static let lineHeightFactor: CGFloat = 1.2
    static let titleLineLimit = 3

    /// The glass button style adds about 7 pt above and below the label
    static let glassVerticalPadding: CGFloat = 14

    /// Air above and below a two-line title, inside the glass padding
    static let rowInset: CGFloat = 14

    /// Lowest button height, whatever the screen
    static let minRowHeight: CGFloat = 64

    /// Header: at most this share of the available height; extra height goes to the rows
    static let headerMaxShare: CGFloat = 0.4
    static let headerHeightRange: ClosedRange<CGFloat> = 110...300

    /// The header photo ends this far below the Mediation Fee card
    static let photoMargin: CGFloat = 12

    /// Corner radius of the buttons and the Mediation Fee card
    /// (softer than the theme's 20 pt, a little below the old 26 pt)
    static let cornerRadius: CGFloat = 24

    // MARK: - Sizes

    /// From the navigation bar to the lower edge of the header photo; the photo itself also runs
    /// behind the navigation bar and the status bar
    let headerHeight: CGFloat
    let rowHeight: CGFloat

    /// Button content
    let iconSize: CGFloat
    let titleFontSize: CGFloat
    let subtitleFontSize: CGFloat
    /// Gap between the icon and the title
    let iconSpacing: CGFloat

    /// Height of a two-line title or the icon, whichever is taller (fits in rowHeight − glass padding)
    var buttonContentHeight: CGFloat {
        max(iconSize, Self.twoLineHeight(titleFontSize: titleFontSize))
    }

    /// Mediation Fee card: as tall as a button; title, subtitle and round chevron grow with the buttons
    var cardHeight: CGFloat { min(rowHeight, headerHeight - Self.photoMargin) }
    var cardTitleFontSize: CGFloat { titleFontSize + 4 }
    var cardSubtitleFontSize: CGFloat { titleFontSize - 1 }
    let cardChevronSize: CGFloat

    // Gaps and padding, taken from the theme and used by the view as well

    /// Between the header and the buttons
    let sectionSpacing: CGFloat
    /// Between the button rows; also the column gap, so the buttons form an even grid
    let rowSpacing: CGFloat
    /// Between the two groups: the same as between the header and the buttons,
    /// a little wider than rowSpacing, so the groups stand apart without a line or a header
    /// (user's choice; 24 pt was too wide)
    let groupSpacing: CGFloat
    let topPadding: CGFloat
    let bottomPadding: CGFloat

    /// Gaps and padding together
    private let fixedHeight: CGFloat

    /// Height of the whole content
    var totalHeight: CGFloat {
        fixedHeight + headerHeight + rowHeight * CGFloat(Self.rowCount)
    }

    // MARK: - Initialization

    init(availableHeight: CGFloat, theme: ThemeProtocol) {
        sectionSpacing = theme.spacingM
        rowSpacing = theme.spacingS + theme.spacingXS
        groupSpacing = sectionSpacing
        // The header starts right under the navigation bar; the last row keeps the same 16 pt from the tab bar as the other section gaps
        topPadding = 0
        bottomPadding = sectionSpacing
        iconSpacing = theme.spacingS
        // Row gaps inside the groups, then the wider gaps between the groups
        fixedHeight = topPadding + sectionSpacing
            + rowSpacing * CGFloat(Self.rowCount - Self.groupCount)
            + groupSpacing * CGFloat(Self.groupCount - 1)
            + bottomPadding

        // 1. Text and icon by screen size, title in half points
        let growth = Self.clamp(
            (availableHeight - Self.growthHeights.lowerBound)
                / (Self.growthHeights.upperBound - Self.growthHeights.lowerBound),
            to: 0...1
        )
        let fonts = Self.titleFontRange
        let title = ((fonts.lowerBound + (fonts.upperBound - fonts.lowerBound) * growth) * 2).rounded(.down) / 2
        titleFontSize = title
        subtitleFontSize = max(11, (title * 0.8).rounded(.down))
        iconSize = Self.clamp((title * Self.iconFontRatio).rounded(.down), to: Self.iconSizeRange)
        cardChevronSize = Self.clamp((title * Self.chevronFontRatio).rounded(.down), to: Self.chevronSizeRange)

        // 2. Rows as tall as a two-line title needs, plus air
        let rowNeed = max(
            Self.minRowHeight,
            (Self.twoLineHeight(titleFontSize: title) + Self.glassVerticalPadding + 2 * Self.rowInset).rounded(.up)
        )

        // 3. Header takes the rest, up to its share; rows take any extra
        let free = max(0, availableHeight - fixedHeight)
        let rows = CGFloat(Self.rowCount)
        let headerRoom = min((availableHeight * Self.headerMaxShare).rounded(.down), free - rowNeed * rows)
        let header = Self.clamp(headerRoom, to: Self.headerHeightRange)
        // Whole points: no sub-pixel overflow after the screen rounds the frames
        let row = max(Self.minRowHeight, ((free - header) / rows).rounded(.down))
        rowHeight = row
        headerHeight = Self.clamp((free - row * rows).rounded(.down), to: Self.headerHeightRange)
    }

    private static func twoLineHeight(titleFontSize: CGFloat) -> CGFloat {
        titleFontSize * lineHeightFactor * 2
    }

    private static func clamp(_ value: CGFloat, to range: ClosedRange<CGFloat>) -> CGFloat {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
