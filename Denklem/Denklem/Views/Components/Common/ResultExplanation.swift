//
//  ResultExplanation.swift
//  Denklem
//
//  Created by ozkan on 27.12.2026.
//

import SwiftUI

// MARK: - Why Two Results
/// First card of a details sheet with two results: there are two views on the calculation, the mediator
/// chooses. The cards of the two results follow, each with a `ResultExplanation` and a `ResultSource`.
@available(iOS 26.0, *)
struct WhyTwoResultsCard: View {
    let text: String

    var body: some View {
        DetailsCard(title: LocalizationKeys.Result.twoViewsTitle.localized) {
            ResultExplanation(text: text)
        }
    }
}

// MARK: - Result Explanation
/// How a result is calculated, in one or two sentences above its rows
@available(iOS 26.0, *)
struct ResultExplanation: View {
    @Environment(\.theme) private var theme

    let text: String

    var body: some View {
        Text(text)
            .font(theme.subheadline)
            .foregroundStyle(theme.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Result Source
/// What a result is based on, below its rows
@available(iOS 26.0, *)
struct ResultSource: View {
    @Environment(\.theme) private var theme

    let text: String

    var body: some View {
        Text(text)
            .font(theme.footnote)
            .foregroundStyle(theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Source Document Button
/// Opens the source document (`LegalPDFSheet`)
@available(iOS 26.0, *)
struct SourceDocumentButton: View {
    @Environment(\.theme) private var theme

    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacingXS) {
                Image(systemName: "doc.text")
                    .accessibilityHidden(true)
                Text(title)
                    .fontWeight(.medium)
                Spacer(minLength: 0)
            }
            .font(theme.subheadline)
            .accentText()
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
