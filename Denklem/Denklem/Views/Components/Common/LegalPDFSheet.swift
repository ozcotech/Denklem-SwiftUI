//
//  LegalPDFSheet.swift
//  Denklem
//
//  Created by ozkan on 27.12.2026.
//

import SwiftUI
import PDFKit

// MARK: - Legal PDF
/// A bundled source document (Resources/Legal), and the passage it is opened for
struct LegalPDF: Equatable {
    /// Filename without extension; see README.md in Resources/Legal
    let resourceName: String
    /// First and last words of the passage, nil to open the document at its beginning.
    /// The first words must stand on one line of the page.
    var passage: Passage?

    struct Passage: Equatable {
        let start: String
        let end: String
    }

    var url: URL? {
        Bundle.main.url(forResource: resourceName, withExtension: "pdf")
    }

    /// The passage in the document
    func selection(in document: PDFDocument) -> PDFSelection? {
        guard let passage else { return nil }
        for index in 0..<document.pageCount {
            guard let page = document.page(at: index), let text = page.string,
                  let start = text.range(of: passage.start),
                  let end = text.range(of: passage.end, range: start.upperBound..<text.endIndex) else { continue }
            return page.selection(for: NSRange(start.lowerBound..<end.upperBound, in: text))
        }
        return nil
    }
}

extension LegalPDF {
    /// Opinion of the Ministry of Justice on the fee of consumer disputes
    static let consumerDisputeOpinion = LegalPDF(resourceName: "consumer_dispute_opinion")

    /// Article on the mediation tariff (CC BY-NC 4.0), opened at the passage about eviction and
    /// determination of the rent in one mediation (p. 112)
    static let tenancyFeeArticle = LegalPDF(
        resourceName: "tenancy_fee_article",
        passage: Passage(start: "tahliye talebi ile kira bedelinin tespiti talebi aynı kira", end: "düzenlemektedir.")
    )
}

// MARK: - Legal PDF Sheet
/// Shows a bundled PDF, so the mediator can read the original source.
@available(iOS 26.0, *)
struct LegalPDFSheet: View {
    let pdf: LegalPDF
    let title: String

    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localeManager = LocaleManager.shared

    var body: some View {
        let _ = localeManager.refreshID

        NavigationStack {
            Group {
                if let url = pdf.url {
                    PDFKitView(pdf: pdf, url: url)
                        .ignoresSafeArea(edges: .bottom)
                } else {
                    missingPDFMessage
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(theme.body)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .accessibilityLabel(LocalizationKeys.General.done.localized)
                    .accessibilityHint(LocalizationKeys.Accessibility.dismissHint.localized)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }

    // MARK: - Fallback

    private var missingPDFMessage: some View {
        VStack(spacing: theme.spacingM) {
            Image(systemName: "doc.questionmark")
                .font(.system(size: 60, weight: .light))
                .foregroundStyle(theme.textSecondary)
                .accessibilityHidden(true)

            Text(LocalizationKeys.ConsumerDispute.opinionPdfMissing.localized)
                .font(theme.body)
                .foregroundStyle(theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, theme.spacingL)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - PDFKit Bridge

@available(iOS 26.0, *)
private struct PDFKitView: UIViewRepresentable {

    let pdf: LegalPDF
    let url: URL

    func makeUIView(context: Context) -> PassagePDFView {
        let view = PassagePDFView()
        view.document = PDFDocument(url: url)
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.backgroundColor = .systemBackground
        view.passage = view.document.flatMap(pdf.selection(in:))
        return view
    }

    func updateUIView(_ uiView: PassagePDFView, context: Context) {}
}

/// PDF view that marks a passage and opens at it
private final class PassagePDFView: PDFView {

    var passage: PDFSelection? {
        didSet {
            let lines = passage?.selectionsByLine() ?? []
            lines.forEach { $0.color = .systemYellow.withAlphaComponent(0.45) }
            highlightedSelections = lines
        }
    }

    private var hasOpenedPassage = false

    override func layoutSubviews() {
        super.layoutSubviews()
        // The place on the page is known only after the first layout; later the reader scrolls
        guard !hasOpenedPassage, bounds.height > 0, let passage, let page = passage.pages.first else { return }
        hasOpenedPassage = true
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            let place = passage.bounds(for: page)
            // Some lines above the passage stay visible
            go(to: PDFDestination(page: page, at: CGPoint(x: 0, y: place.maxY + 60)))
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    LegalPDFSheet(pdf: .tenancyFeeArticle, title: "Makale")
        .injectTheme(LightTheme())
}
