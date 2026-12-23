//
//  CardIcon.swift
//  Denklem
//
//  Created by ozkan on 23.12.2026.
//

import SwiftUI

// MARK: - Card Icon
/// Clay icon of a Calculations screen button (images in DenklemCardIcons.xcassets, drawn for 44 pt).
/// Time Calculation shows today's day on its empty calendar page. Hidden from VoiceOver: the button speaks.
/// Also drawn in miniature by the onboarding.
@available(iOS 26.0, *)
struct CardIcon: View {
    let category: DisputeCategoryType
    let size: CGFloat

    /// Brown of the clay icons
    private static let dayColor = Color(red: 91 / 255, green: 64 / 255, blue: 56 / 255)

    var body: some View {
        if let imageName = category.cardImageName {
            Image(decorative: imageName)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
                .overlay {
                    if category == .timeCalculation {
                        // 22 pt and 4 pt down on the 44 pt icon
                        Text(verbatim: "\(Calendar.current.component(.day, from: Date()))")
                            .font(.system(size: size / 2, weight: .heavy))
                            .foregroundStyle(Self.dayColor)
                            .offset(y: size / 11)
                    }
                }
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    LazyVGrid(columns: Array(repeating: GridItem(), count: 4)) {
        ForEach(DisputeCategoryViewModel.calculationCategories) { category in
            CardIcon(category: category, size: 44)
        }
    }
    .padding()
}
