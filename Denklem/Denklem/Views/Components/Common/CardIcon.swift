//
//  CardIcon.swift
//  Denklem
//
//  Created by ozkan on 23.12.2026.
//

import SwiftUI

// MARK: - Card Icon
/// Clay icon of a home screen button (images in DenklemCardIcons.xcassets, drawn for 52 pt, the calculator of
/// the Mediation Fee card for 64 pt).
/// Hidden from VoiceOver: the button speaks.
/// Also drawn in miniature by the onboarding.
@available(iOS 26.0, *)
struct CardIcon: View {
    let category: DisputeCategoryType
    let size: CGFloat

    var body: some View {
        if let imageName = category.cardImageName {
            Image(decorative: imageName)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    LazyVGrid(columns: Array(repeating: GridItem(), count: 4)) {
        ForEach(DisputeCategoryViewModel.calculationCategories) { category in
            CardIcon(category: category, size: 52)
        }
    }
    .padding()
}
