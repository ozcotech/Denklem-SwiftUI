//
//  DisputeCategoryLayout.swift
//  Denklem
//
//  Created by ozkan on 15.12.2026.
//

import UIKit

// MARK: - Dispute Category Layout
/// Sizes of the Calculations screen, derived from the available size:
/// - Text and icons grow from iPhone SE to iPhone Air (they cannot grow more: the width is used up).
/// - Button rows are only as tall as their content needs plus some air, so there are no empty bands
///   inside the buttons (as in the reference: icon and title with even margins).
/// - The Mediation Fee card below the rows is a fixed share higher than a row; the header photo takes the rest
///   of the height (up to a share of the screen), so nothing scrolls on iPhone SE and nothing is left
///   empty on large phones.
@available(iOS 26.0, *)
struct DisputeCategoryLayout {

    // MARK: - Limits

    /// Button rows below the header photo (2 columns)
    static let rowCount = 3

    /// The Mediation Fee card below the rows is as wide as the grid and at least this much higher than a small button
    static let mainButtonRatio: CGFloat = 1.1

    /// Thin arrow at the right end of the card, a little further in than the side padding
    static let cardArrowFontSize: CGFloat = 17
    static let cardArrowInset: CGFloat = 6

    /// Available heights of the smallest (iPhone SE) and largest (iPhone Air) screens;
    /// text and icons grow between them
    static let growthHeights: ClosedRange<CGFloat> = 510...707

    /// Button title size (SE … Air)
    static let titleFontRange: ClosedRange<CGFloat> = 13...17

    /// Icon edge (clay icon left of the title): 3.25 × the title size, up to the 52 pt it is drawn for,
    /// but only as large as the widest word leaves room for: the title is more important, it must
    /// neither shrink nor break inside a word.
    static let iconFontRatio: CGFloat = 3.25
    static let iconSizeRange: ClosedRange<CGFloat> = 36...52

    /// The widest word of the titles in all languages; "Uyuşmazlığı" is almost as wide
    static let widestWord = "Konsument-"
    static let titleFontWeight = UIFont.Weight.medium

    /// SF line height is about 1.2 × the font size. Titles are one or two lines; the one Swedish
    /// three-line title ("Åter- / insättning / av anställd") shrinks slightly to fit.
    static let lineHeightFactor: CGFloat = 1.2
    static let titleLineLimit = 3

    /// The glass button style adds about 7 pt above and below the label
    static let glassVerticalPadding: CGFloat = 14

    /// … and 12 pt on each side of it; a long title may use 4 pt of the right side
    static let glassHorizontalPadding: CGFloat = 24
    static let titleOverhang: CGFloat = 4

    /// Air above and below a two-line title, inside the glass padding
    static let rowInset: CGFloat = 11.5

    /// Lowest button height, whatever the screen
    static let minRowHeight: CGFloat = 64

    /// Header: at most this share of the available height; extra height goes to the rows
    static let headerMaxShare: CGFloat = 0.4
    static let headerHeightRange: ClosedRange<CGFloat> = 110...300

    /// Corner radius of the small buttons and the Mediation Fee card
    /// (softer than the theme's 20 pt, a little below the old 26 pt)
    static let cornerRadius: CGFloat = 24

    // MARK: - Sizes

    /// From the navigation bar to the lower edge of the header photo; the photo itself also runs
    /// behind the navigation bar and the status bar
    let headerHeight: CGFloat
    let rowHeight: CGFloat
    let mainButtonHeight: CGFloat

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

    /// Room for the title right of the icon
    let titleWidth: CGFloat

    /// Mediation Fee card: title, subtitle and icon grow with the small buttons
    var cardTitleFontSize: CGFloat { titleFontSize + 8 }
    var cardSubtitleFontSize: CGFloat { titleFontSize }
    /// The clay calculator is narrow: larger than the icons above it, but no wider than their column
    var cardIconSize: CGFloat { (iconSize * 1.23).rounded() }

    // Gaps and padding, taken from the theme and used by the view as well

    /// Between the header, the small buttons and the Mediation Fee button
    let sectionSpacing: CGFloat
    /// Between the button rows; also the column gap, so the buttons form an even grid
    let rowSpacing: CGFloat
    let topPadding: CGFloat
    let bottomPadding: CGFloat

    /// Gaps and padding together
    private let fixedHeight: CGFloat

    /// Height of the whole content
    var totalHeight: CGFloat {
        fixedHeight + headerHeight + rowHeight * CGFloat(Self.rowCount) + mainButtonHeight
    }

    // MARK: - Initialization

    init(availableHeight: CGFloat, availableWidth: CGFloat, theme: ThemeProtocol) {
        sectionSpacing = theme.spacingM
        rowSpacing = theme.spacingS + theme.spacingXS
        // The header starts right under the navigation bar; the Mediation Fee button keeps the same 16 pt from the tab bar as the other section gaps
        topPadding = 0
        bottomPadding = sectionSpacing
        iconSpacing = theme.spacingS
        fixedHeight = topPadding + sectionSpacing
            + rowSpacing * CGFloat(Self.rowCount - 1)
            + sectionSpacing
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
        let buttonWidth = (availableWidth - 2 * theme.spacingM - rowSpacing) / 2
        let contentWidth = buttonWidth - Self.glassHorizontalPadding + Self.titleOverhang - iconSpacing
        let iconRoom = contentWidth - Self.wordWidth(Self.widestWord, titleFontSize: title)
        iconSize = Self.clamp(min(title * Self.iconFontRatio, iconRoom).rounded(.down), to: Self.iconSizeRange)
        titleWidth = contentWidth - iconSize

        // 2. Rows as tall as a two-line title needs, plus air
        let rowNeed = max(
            Self.minRowHeight,
            (Self.twoLineHeight(titleFontSize: title) + Self.glassVerticalPadding + 2 * Self.rowInset).rounded(.up)
        )

        // 3. Header takes the rest, up to its share; the buttons take any extra
        let free = max(0, availableHeight - fixedHeight)
        // Height of all buttons in rows: the Mediation Fee card counts for a little more than one
        let rows = CGFloat(Self.rowCount) + Self.mainButtonRatio
        let headerRoom = min(availableHeight * Self.headerMaxShare, free - rowNeed * rows)
        let header = Self.clamp(headerRoom.rounded(.down), to: Self.headerHeightRange)
        // Whole points: no sub-pixel overflow after the screen rounds the frames
        let row = max(Self.minRowHeight, ((free - header) / rows).rounded(.down))
        rowHeight = row
        headerHeight = header
        // The points left over by the rounding go to the card, not to the photo: on iPhone Duo the clock lies on
        // the photo, and iOS draws it black on the dark sleeve as soon as the photo is higher than 200 pt
        mainButtonHeight = max(
            (row * Self.mainButtonRatio).rounded(.down),
            (free - header - row * CGFloat(Self.rowCount)).rounded(.down)
        )
    }

    static func wordWidth(_ word: String, titleFontSize: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: titleFontSize, weight: titleFontWeight)
        return (word as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
    }

    private static func twoLineHeight(titleFontSize: CGFloat) -> CGFloat {
        titleFontSize * lineHeightFactor * 2
    }

    private static func clamp(_ value: CGFloat, to range: ClosedRange<CGFloat>) -> CGFloat {
        min(max(value, range.lowerBound), range.upperBound)
    }
}
