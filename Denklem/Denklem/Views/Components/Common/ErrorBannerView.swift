//
//  ErrorBannerView.swift
//  Denklem
//
//  Created by ozkan on 10.02.2026.
//

import SwiftUI

// MARK: - Error Banner View
/// Shared error/warning message banner used across input screens
/// Displays an error icon with descriptive text on a tinted background
/// `tint` defaults to the theme's error color (e.g. .orange for a note)
@available(iOS 26.0, *)
struct ErrorBannerView: View {
    @Environment(\.theme) var theme

    let message: String
    var showBorder: Bool = false
    var tint: Color? = nil

    var body: some View {
        let color = tint ?? theme.error


        HStack(spacing: theme.spacingS) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(theme.caption)
                .foregroundStyle(color)
                .accessibilityHidden(true)

            Text(message)
                .font(theme.footnote)
                .foregroundStyle(theme.textPrimary)
                .multilineTextAlignment(.leading)
        }
        .accessibilityElement(children: .combine)
        .padding(theme.spacingM)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: theme.cornerRadiusM)
                .fill(color.opacity(0.1))
        }
        .overlay {
            if showBorder {
                RoundedRectangle(cornerRadius: theme.cornerRadiusM)
                    .stroke(color, lineWidth: theme.borderWidth)
            }
        }
    }
}
