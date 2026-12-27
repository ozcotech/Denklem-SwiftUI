//
//  TimeTabIcon.swift
//  Denklem
//
//  Created by ozkan on 27.12.2026.
//

import SwiftUI

// MARK: - Time Tab Icon
/// Clay calendar of the Time tab with today's day on its empty page.
/// Drawn into one image: the tab bar takes only a plain image, no view on top of it.
@available(iOS 26.0, *)
enum TimeTabIcon {
    private static let size = CGSize(width: 30, height: 30)

    /// - Parameter isSelected: in color, otherwise gray like the icons of the other tabs
    static func image(named name: String, isSelected: Bool, day: Int, colorScheme: ColorScheme) -> Image {
        let traits = UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light)
        let calendar = UIImage(named: name, in: .main, compatibleWith: traits)

        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let icon = UIGraphicsImageRenderer(size: size, format: format).image { _ in
            calendar?.draw(in: CGRect(origin: .zero, size: size))

            let text = NSAttributedString(string: "\(day)", attributes: [
                .font: UIFont.systemFont(ofSize: 15, weight: .heavy),
                .foregroundColor: dayColor(isSelected: isSelected)
            ])
            let textSize = text.size()
            // The page lies a little below the middle of the icon
            text.draw(at: CGPoint(x: (size.width - textSize.width) / 2, y: (size.height - textSize.height) / 2 + 2.7))
        }
        return Image(uiImage: icon.withRenderingMode(.alwaysOriginal))
    }

    /// Brown of the clay icons, dark gray on the gray calendar
    private static func dayColor(isSelected: Bool) -> UIColor {
        isSelected ? UIColor(red: 91 / 255, green: 64 / 255, blue: 56 / 255, alpha: 1) : UIColor(white: 0.2, alpha: 1)
    }
}
