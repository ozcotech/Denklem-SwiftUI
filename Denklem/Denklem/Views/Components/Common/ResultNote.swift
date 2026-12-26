//
//  ResultNote.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Result Note
/// Orange reminder at the end of a details card: the fee is not the calculated one but the minimum of the tariff
@available(iOS 26.0, *)
struct ResultNote: View {
    @Environment(\.theme) private var theme

    let text: String

    var body: some View {
        HStack(spacing: theme.spacingXS) {
            Image(systemName: "info.circle.fill")
                .font(theme.footnote)
                .foregroundStyle(theme.reminder)
                .accessibilityHidden(true)

            Text(text)
                .font(theme.footnote)
                .foregroundStyle(theme.reminder)

            Spacer(minLength: 0)
        }
    }
}
