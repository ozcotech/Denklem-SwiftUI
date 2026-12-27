//
//  TenancyMediationFeeResultSheet.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import SwiftUI

// MARK: - Tenancy Mediation Fee Result Sheet
/// Result sheet for tenancy mediation fee (Article 7/5).
/// Usually one fee and the calculation information. When eviction and determination are agreed together
/// and the two views on the calculation lead to different fees, the sheet first says why there are two
/// results; then each result has a card of its own: how it is calculated and what it is based on.
@available(iOS 26.0, *)
struct TenancyMediationFeeResultSheet: View {

    // MARK: - Properties

    let result: TenancyMediationFeeResult

    @Environment(\.theme) var theme
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localeManager = LocaleManager.shared
    @State private var showShareSheet = false
    @State private var showArticle = false

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        NavigationStack {
            ScrollView {
                VStack(spacing: theme.spacingL) {

                    if let separateFees = result.differingSeparateFees {
                        whyTwoResultsCard
                        onTotalCard
                        separatelyCard(separateFees)
                    } else {
                        FeeResultCard(
                            title: LocalizationKeys.Result.mediationFee.localized,
                            formattedAmount: LocalizationHelper.formatCurrency(result.totalFee)
                        )
                    }

                    // Calculation Info Card
                    calculationInfoCard

                    // Legal Reference Card
                    LegalReferenceCard(text: result.legalReference)
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.bottom, theme.spacingXXL)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showShareSheet = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(theme.body)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .accessibilityLabel(LocalizationKeys.Accessibility.share.localized)
                    .accessibilityHint(LocalizationKeys.Accessibility.shareHint.localized)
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
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [ShareTextFile.url(for: result.shareText, name: "Denklem_TenancyMediationFee")])
        }
        .sheet(isPresented: $showArticle) {
            LegalPDFSheet(pdf: .tenancyFeeArticle, title: LocalizationKeys.RentSpecial.articleTitle.localized)
        }
        .animatedBackground()
        .presentationBackground(.clear)
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Two Results

    private var whyTwoResultsCard: some View {
        DetailsCard(title: LocalizationKeys.RentSpecial.readingsTitle.localized) {
            explanation(LocalizationKeys.RentSpecial.readingsNote.localized)
        }
    }

    /// First reading: the amounts are added, then one fee
    private var onTotalCard: some View {
        DetailsCard(title: LocalizationKeys.RentSpecial.readingTotal.localized) {
            explanation(LocalizationKeys.RentSpecial.readingTotalText.localized)
            divider
            row(LocalizationKeys.RentSpecial.evictionBase, result.evictionInputAmount)
            divider
            row(LocalizationKeys.RentSpecial.determinationBase, result.determinationInputAmount)
            divider
            row(LocalizationKeys.RentSpecial.totalBase, result.totalInputAmount)
            strongDivider
            row(LocalizationKeys.Result.mediationFee, result.totalFee, isHighlighted: true)
            if let note = result.minimumFeeNote {
                ResultNote(text: note)
            }
            divider
            source(LocalizationKeys.RentSpecial.readingTotalSource.localized)
            articleButton
        }
    }

    /// Second reading: a fee for each claim, then the fees are added
    private func separatelyCard(_ fees: TenancyMediationFeeResult.SeparateFees) -> some View {
        DetailsCard(title: LocalizationKeys.RentSpecial.readingSeparate.localized) {
            explanation(LocalizationKeys.RentSpecial.readingSeparateText.localized)
            divider
            row(LocalizationKeys.RentSpecial.evictionMediationFee, fees.eviction)
            divider
            row(LocalizationKeys.RentSpecial.determinationMediationFee, fees.determination)
            strongDivider
            row(LocalizationKeys.Result.mediationFee, fees.total, isHighlighted: true)
            ForEach(fees.minimumFeeNotes, id: \.self) { note in
                ResultNote(text: note)
            }
            divider
            source(LocalizationKeys.RentSpecial.readingSeparateSource.localized)
        }
    }

    private var articleButton: some View {
        Button {
            showArticle = true
        } label: {
            HStack(spacing: theme.spacingXS) {
                Image(systemName: "doc.text")
                    .accessibilityHidden(true)
                Text(LocalizationKeys.RentSpecial.readArticle.localized)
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

    // MARK: - Calculation Info Card

    private var calculationInfoCard: some View {
        DetailsCard(title: LocalizationKeys.Result.calculationInfo.localized) {
            if result.differingSeparateFees != nil {
                // The cards above show the calculation: here is what was typed
                row(LocalizationKeys.RentSpecial.evictionAmountLabel, result.evictionOriginalAmount)
                divider
                row(LocalizationKeys.RentSpecial.determinationAmountLabel, result.determinationInputAmount)
                divider
            } else {
                if result.evictionOriginalAmount != nil {
                    row(LocalizationKeys.RentSpecial.evictionOriginalAmount, result.evictionOriginalAmount)
                    divider
                    row(LocalizationKeys.RentSpecial.evictionCalculationBase, result.evictionInputAmount)
                    divider
                }
                if result.determinationInputAmount != nil {
                    row(LocalizationKeys.RentSpecial.determination, result.determinationInputAmount)
                    divider
                }
                if result.hasBothTypes {
                    row(LocalizationKeys.RentSpecial.totalBase, result.totalInputAmount)
                    divider
                }
            }

            // Tariff Year
            DetailRow(label: LocalizationKeys.Result.tariffYear.localized, value: "\(result.tariffYear)")

            // Minimum Fee Applied indicator
            if result.differingSeparateFees == nil, let note = result.minimumFeeNote {
                divider
                ResultNote(text: note)
            }
        }
    }

    // MARK: - Rows

    @ViewBuilder
    private func row(_ labelKey: String, _ amount: Double?, isHighlighted: Bool = false) -> some View {
        if let amount {
            DetailRow(label: labelKey.localized, value: LocalizationHelper.formatCurrency(amount), isHighlighted: isHighlighted)
        }
    }

    private func explanation(_ text: String) -> some View {
        Text(text)
            .font(theme.subheadline)
            .foregroundStyle(theme.textPrimary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func source(_ text: String) -> some View {
        Text(text)
            .font(theme.footnote)
            .foregroundStyle(theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var divider: some View {
        Divider()
            .background(theme.outline.opacity(0.2))
    }

    private var strongDivider: some View {
        Divider()
            .background(theme.border)
    }
}

// MARK: - Notes

extension TenancyMediationFeeResult.SeparateFees {

    /// Says for each claim whose fee is the minimum what was calculated: "3.000 TL" would look like a mistake
    var minimumFeeNotes: [String] {
        [(LocalizationKeys.RentSpecial.eviction, calculatedEviction),
         (LocalizationKeys.RentSpecial.determination, calculatedDetermination)].compactMap { claim, calculated in
            // Equal on screen: no note
            guard (calculated * 100).rounded() < (minimumFee * 100).rounded() else { return nil }
            return String(format: LocalizationKeys.RentSpecial.minimumPerClaimFormat.localized, claim.localized,
                          LocalizationHelper.formatCurrency(calculated), LocalizationHelper.formatCurrency(minimumFee))
        }
    }
}

// MARK: - Share Text

extension TenancyMediationFeeResult {

    /// Plain-text summary for sharing; mirrors the cards of the result sheet
    var shareText: String {
        var lines: [String] = []
        func add(_ key: String, _ amount: Double?) {
            guard let amount else { return }
            lines.append("\(key.localized): \(LocalizationHelper.formatCurrency(amount))")
        }

        if let fees = differingSeparateFees {
            add(LocalizationKeys.RentSpecial.mediationFeeOnTotal, totalFee)
            add(LocalizationKeys.RentSpecial.mediationFeeSeparately, fees.total)
            lines.append("")

            lines.append(LocalizationKeys.RentSpecial.readingsTitle.localized)
            lines.append(LocalizationKeys.RentSpecial.readingsNote.localized)
            lines.append("")

            lines.append("\(LocalizationKeys.RentSpecial.readingTotal.localized):")
            lines.append(LocalizationKeys.RentSpecial.readingTotalText.localized)
            add(LocalizationKeys.RentSpecial.evictionBase, evictionInputAmount)
            add(LocalizationKeys.RentSpecial.determinationBase, determinationInputAmount)
            add(LocalizationKeys.RentSpecial.totalBase, totalInputAmount)
            add(LocalizationKeys.Result.mediationFee, totalFee)
            if let note = minimumFeeNote {
                lines.append(note)
            }
            lines.append(LocalizationKeys.RentSpecial.readingTotalSource.localized)
            lines.append("")

            lines.append("\(LocalizationKeys.RentSpecial.readingSeparate.localized):")
            lines.append(LocalizationKeys.RentSpecial.readingSeparateText.localized)
            add(LocalizationKeys.RentSpecial.evictionMediationFee, fees.eviction)
            add(LocalizationKeys.RentSpecial.determinationMediationFee, fees.determination)
            add(LocalizationKeys.Result.mediationFee, fees.total)
            lines.append(contentsOf: fees.minimumFeeNotes)
            lines.append(LocalizationKeys.RentSpecial.readingSeparateSource.localized)
            lines.append("")

            lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
            add(LocalizationKeys.RentSpecial.evictionAmountLabel, evictionOriginalAmount)
            add(LocalizationKeys.RentSpecial.determinationAmountLabel, determinationInputAmount)
            lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(tariffYear)")
        } else {
            lines.append("\(LocalizationKeys.Result.mediationFee.localized):")
            lines.append(LocalizationHelper.formatCurrency(totalFee))
            lines.append("")

            lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
            add(LocalizationKeys.RentSpecial.evictionOriginalAmount, evictionOriginalAmount)
            add(LocalizationKeys.RentSpecial.evictionCalculationBase, evictionInputAmount)
            add(LocalizationKeys.RentSpecial.determination, determinationInputAmount)
            if hasBothTypes {
                add(LocalizationKeys.RentSpecial.totalBase, totalInputAmount)
            }
            lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(tariffYear)")
            if let note = minimumFeeNote {
                lines.append(note)
            }
        }

        lines.append("")
        lines.append(legalReference)
        lines.append("")
        lines.append(LocalizationKeys.General.calculatedWithDenklem.localized)
        return lines.joined(separator: "\n")
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct TenancyMediationFeeResultSheet_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Both claims, two results
            TenancyMediationFeeResultSheet(result: TenancyCalculator.calculateMediationFee(
                tariffYear: .year2026, evictionAmount: 500_000, determinationAmount: 50_000))
            .injectTheme(LightTheme())
            .previewDisplayName("Two Results - Light")

            // Both claims, the readings lead to the same fee
            TenancyMediationFeeResultSheet(result: TenancyCalculator.calculateMediationFee(
                tariffYear: .year2026, evictionAmount: 600_000, determinationAmount: 200_000))
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Both, One Result - Dark")

            // Minimum fee applied
            TenancyMediationFeeResultSheet(result: TenancyCalculator.calculateMediationFee(
                tariffYear: .year2026, evictionAmount: 100_000))
            .injectTheme(LightTheme())
            .previewDisplayName("Minimum Fee Applied - Light")
        }
    }
}
