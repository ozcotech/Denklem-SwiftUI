//
//  LegislationView.swift
//  Denklem
//
//  Created by ozkan on 31.12.2025.
//

import SwiftUI

// MARK: - Legislation View
/// Displays legislation documents related to mediation
/// Provides access to tariff documents, laws, and regulations
@available(iOS 26.0, *)
struct LegislationView: View {
    
    // MARK: - Properties
    
    @StateObject private var viewModel = LegislationViewModel()
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    
    // MARK: - Body
    
    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID
        
        ScrollView {
            VStack(spacing: theme.spacingL) {
                // Header Section
                headerSection
                
                // Documents List
                documentsSection
            }
            .padding(.horizontal, theme.spacingM)
            .padding(.top, theme.spacingM)
            .padding(.bottom, theme.spacingXXL)
        }
        .animatedBackground()
        .navigationTitle(LocalizationKeys.Legislation.title.localized)
        .navigationBarTitleDisplayMode(.large)
        .searchable(
            text: $viewModel.searchText,
            prompt: Text(LocalizationKeys.Legislation.searchPrompt.localized)
        )
        .refreshable {
            viewModel.loadDocuments()
        }
        .sheet(isPresented: $viewModel.showPDFViewer) {
            if let document = viewModel.selectedDocument {
                DocumentDetailSheet(document: document)
            }
        }
        .alert(
            LocalizationKeys.General.error.localized,
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button(LocalizationKeys.General.ok.localized, role: .cancel) {}
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: theme.spacingS) {
            Text(LocalizationKeys.Legislation.subtitle.localized)
                .font(theme.body)
                .foregroundStyle(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, theme.spacingS)
    }
    
    // MARK: - Documents Section
    
    private var documentsSection: some View {
        LazyVStack(spacing: theme.spacingM) {
            ForEach(viewModel.filteredDocuments) { document in
                DocumentCard(document: document) {
                    viewModel.selectDocument(document)
                } onOpenInSafari: {
                    viewModel.openInSafari(document)
                }
            }
        }
    }
}

// MARK: - Document Card

@available(iOS 26.0, *)
struct DocumentCard: View {
    
    let document: LegislationDocument
    let onTap: () -> Void
    let onOpenInSafari: () -> Void

    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    var body: some View {
        Button {
            onTap()
        } label: {
            HStack(spacing: theme.spacingM) {
                DocumentIcon(type: document.type)

                // Document Info
                VStack(alignment: .leading, spacing: theme.spacingXS) {
                    Text(document.title)
                        .font(theme.headline)
                        .fontWeight(.medium)
                        .foregroundStyle(theme.textPrimary)
                        // In full: the 6325 law and its regulation differ only in the last words
                        .multilineTextAlignment(.leading)
                    
                    Text(document.subtitle)
                        .font(theme.caption)
                        .foregroundStyle(theme.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Chevron
                Image(systemName: "chevron.right")
                    .font(theme.caption)
                    .foregroundStyle(theme.textTertiary)
                    .accessibilityHidden(true)
            }
            // Narrow at the sides: the glass button adds its own margin, and the gazette line needs the width
            .padding(.vertical, theme.spacingM)
            .padding(.horizontal, theme.spacingXS)
        }
        // Liquid Glass button style (clear when animated background is on)
        .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
        .buttonBorderShape(.roundedRectangle(radius: theme.cornerRadiusXXL))
        .accessibilityHint(LocalizationKeys.Accessibility.documentCardHint.localized)
        .contextMenu {
            if document.url != nil {
                Button {
                    onOpenInSafari()
                } label: {
                    Label(
                        LocalizationKeys.Legislation.openInSafari.localized,
                        systemImage: "safari"
                    )
                }
            }
        }
    }
}

// MARK: - Document Icon

/// Clay icon of a document type (images in DenklemCardIcons.xcassets, drawn for 44 pt).
/// Hidden from VoiceOver: the title beside it speaks.
@available(iOS 26.0, *)
private struct DocumentIcon: View {

    let type: LegislationDocument.DocumentType

    var body: some View {
        Image(decorative: type.imageName)
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(width: 44, height: 44)
    }
}

// MARK: - Document Detail Sheet

@available(iOS 26.0, *)
struct DocumentDetailSheet: View {

    let document: LegislationDocument

    @Environment(\.theme) var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @State private var showShareSheet = false
    @State private var searchText = ""
    /// All search hits in display order
    @State private var matches: [DocumentSearchMatch] = []
    /// Index of the highlighted / focused hit in `matches`
    @State private var currentMatchIndex = 0

    /// Tariff content for arabuluculuk tariff-type documents
    private var tariffContent: TariffDocumentContent? {
        guard document.type == .tariff else { return nil }
        return TariffDocumentContent.content(for: document.year)
    }

    /// Attorney fee tariff content
    private var attorneyFeeTariffContent: AttorneyFeeTariffContent? {
        guard document.type == .attorneyTariff else { return nil }
        return AttorneyFeeTariffContent.content(for: document.year)
    }

    /// Law/regulation content for documents with in-app content
    private var lawContent: LawDocumentContent? {
        guard let contentId = document.contentId else { return nil }
        return LawDocumentContent.content(for: contentId)
    }

    /// Whether the document has in-app content (tariff or law)
    private var hasInAppContent: Bool {
        tariffContent != nil || attorneyFeeTariffContent != nil || lawContent != nil
    }

    /// Plain text for sharing
    private var shareText: String? {
        if let content = tariffContent {
            return content.toPlainText()
        } else if let content = attorneyFeeTariffContent {
            return content.toPlainText()
        } else if let content = lawContent {
            return content.toPlainText()
        }
        return nil
    }

    /// Searchable text of the in-app content, in display order
    private var searchBlocks: [DocumentSearchBlock] {
        if let content = tariffContent {
            return content.searchBlocks
        } else if let content = attorneyFeeTariffContent {
            return content.searchBlocks
        } else if let content = lawContent {
            return content.searchBlocks
        }
        return []
    }

    /// The search hit currently focused by the find bar
    private var activeMatch: DocumentSearchMatch? {
        matches.indices.contains(currentMatchIndex) ? matches[currentMatchIndex] : nil
    }

    private var isSearching: Bool {
        hasInAppContent && DocumentSearch.normalizedQuery(searchText) != nil
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: theme.spacingL) {
                        // Document Header
                        documentHeader

                        // In-app Content or Document Info
                        if let content = tariffContent {
                            TariffDocumentView(content: content)
                        } else if let content = attorneyFeeTariffContent {
                            AttorneyFeeTariffView(content: content)
                        } else if let content = lawContent {
                            LawDocumentView(content: content)
                        } else {
                            documentInfo
                        }

                        // Actions
                        actionButtons
                    }
                    .padding(.horizontal, theme.spacingM)
                    .padding(.bottom, theme.spacingXXL)
                }
                .environment(\.documentSearch, DocumentSearchContext(query: searchText, activeMatch: activeMatch))
                .safeAreaInset(edge: .bottom) {
                    if isSearching {
                        DocumentSearchNavigator(
                            currentIndex: currentMatchIndex,
                            total: matches.count,
                            onPrevious: { moveMatch(by: -1) },
                            onNext: { moveMatch(by: 1) }
                        )
                        .padding(.bottom, theme.spacingS)
                        .transition(.opacity)
                    }
                }
                .onChange(of: searchText) { _, query in
                    matches = DocumentSearch.matches(of: query, in: searchBlocks)
                    currentMatchIndex = 0
                }
                .onChange(of: activeMatch) { _, match in
                    scroll(to: match, with: proxy)
                }
            }
            .background(theme.background)
            .navigationTitle(document.type.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $searchText,
                prompt: Text("legislation.document.search.prompt".localized)
            )
            .searchPresentationToolbarBehavior(.avoidHidingContent)
            // Keyboard "Search" key jumps to the next result
            .onSubmit(of: .search) {
                moveMatch(by: 1)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if hasInAppContent {
                        Button {
                            showShareSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .font(theme.body)
                                .foregroundStyle(theme.textSecondary)
                        }
                        .accessibilityLabel(LocalizationKeys.Accessibility.share.localized)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                            .font(theme.body)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .accessibilityLabel(LocalizationKeys.Accessibility.done.localized)
                    .accessibilityHint(LocalizationKeys.Accessibility.dismissHint.localized)
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let text = shareText {
                    ShareSheet(items: [text])
                }
            }
        }
    }

    // MARK: - Find in Document

    /// Steps to the previous / next match, wrapping around at both ends
    private func moveMatch(by offset: Int) {
        guard !matches.isEmpty else { return }
        currentMatchIndex = (currentMatchIndex + offset + matches.count) % matches.count
        let position = LocalizationKeys.Accessibility.searchResultPosition.localized(currentMatchIndex + 1, matches.count)
        AccessibilityNotification.Announcement(position).post()
    }

    /// Scrolls the active match into view after its row has had a chance to expand
    private func scroll(to match: DocumentSearchMatch?, with proxy: ScrollViewProxy) {
        guard let match else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(80))
            withAnimation(.easeInOut(duration: 0.3)) {
                proxy.scrollTo(match.blockID, anchor: .center)
            }
        }
    }

    private var documentHeader: some View {
        VStack(spacing: theme.spacingM) {
            DocumentIcon(type: document.type)

            Text(document.title)
                .font(theme.title3)
                .fontWeight(.bold)
                .foregroundStyle(theme.textPrimary)
                .multilineTextAlignment(.center)

            if !hasInAppContent {
                Text(document.subtitle)
                    .font(theme.body)
                    .foregroundStyle(theme.textSecondary)
            }
        }
        .padding(.vertical, theme.spacingM)
    }

    private var documentInfo: some View {
        VStack(spacing: theme.spacingS) {
            InfoRow(
                label: LocalizationKeys.Legislation.infoYear.localized,
                value: String(document.year)
            )
            InfoRow(
                label: LocalizationKeys.Legislation.infoType.localized,
                value: document.type.displayName
            )
            InfoRow(
                label: LocalizationKeys.Legislation.infoStatus.localized,
                value: document.isOfficial ?
                    LocalizationKeys.Legislation.statusOfficial.localized :
                    LocalizationKeys.Legislation.statusDraft.localized
            )
        }
        .padding(theme.spacingM)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusM))
    }

    private var actionButtons: some View {
        VStack(spacing: theme.spacingM) {
            if let urlString = document.url, let url = URL(string: urlString) {
                Button {
                    UIApplication.shared.open(url)
                } label: {
                    Label(
                        LocalizationKeys.Legislation.openDocument.localized,
                        systemImage: "safari"
                    )
                    .font(theme.headline)
                    .foregroundStyle(theme.primaryText)
                    .frame(maxWidth: .infinity, minHeight: theme.buttonHeightLarge)
                }
                .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
            }
        }
    }

}

// MARK: - Info Row

@available(iOS 26.0, *)
struct InfoRow: View {
    
    let label: String
    let value: String
    
    @Environment(\.theme) var theme
    
    var body: some View {
        HStack {
            Text(label)
                .font(theme.body)
                .foregroundStyle(theme.textSecondary)

            Spacer()

            Text(value)
                .font(theme.body)
                .fontWeight(.medium)
                .foregroundStyle(theme.textPrimary)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct LegislationView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                LegislationView()
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Light Mode")
            
            NavigationStack {
                LegislationView()
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark Mode")
        }
    }
}
