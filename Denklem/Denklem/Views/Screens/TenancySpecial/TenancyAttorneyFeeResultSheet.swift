//
//  TenancyAttorneyFeeResultSheet.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import SwiftUI

// MARK: - Tenancy Attorney Fee Result Sheet
/// Bottom sheet displaying tenancy attorney fee calculation result
/// Shows: main fee, calculation info (input amounts), court minimum warnings, legal reference
@available(iOS 26.0, *)
struct TenancyAttorneyFeeResultSheet: View {

    // MARK: - Properties

    let result: TenancyAttorneyFeeResult

    @Environment(\.theme) var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localeManager = LocaleManager.shared
    @State private var showShareSheet = false

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        NavigationStack {
            ScrollView {
                VStack(spacing: theme.spacingL) {

                    // Main Fee Cards
                    mainFeeCards

                    // Calculation Info Card
                    calculationInfoCard

                    // Court Minimum Warnings Card
                    if !result.courtMinimumWarnings.isEmpty {
                        courtMinimumWarningsCard
                    }

                    // Legal Reference Card
                    legalReferenceCard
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
            ShareSheet(items: [ShareTextFile.url(for: shareText, name: "Denklem_TenancyAttorneyFee")])
        }
        .animatedBackground()
        .presentationBackground(.clear)
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Share Text

    /// Plain-text summary for sharing; mirrors the cards on this screen
    private var shareText: String {
        var lines: [String] = []
        let feeTitle = LocalizationKeys.RentSpecial.calculatedAttorneyFee.localized

        if let evictionFee = result.evictionFee {
            lines.append("\(LocalizationKeys.RentSpecial.eviction.localized) \(feeTitle): \(LocalizationHelper.formatCurrency(evictionFee))")
        }
        if let determinationFee = result.determinationFee {
            lines.append("\(LocalizationKeys.RentSpecial.determination.localized) \(feeTitle): \(LocalizationHelper.formatCurrency(determinationFee))")
        }
        if result.evictionFee == nil && result.determinationFee == nil {
            lines.append("\(feeTitle): \(result.formattedFee)")
        }
        lines.append("")

        lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
        if let evictionAmount = result.evictionAmount {
            lines.append("\(LocalizationKeys.RentSpecial.eviction.localized): \(LocalizationHelper.formatCurrency(evictionAmount))")
        }
        if let determinationAmount = result.determinationAmount {
            lines.append("\(LocalizationKeys.RentSpecial.determination.localized): \(LocalizationHelper.formatCurrency(determinationAmount))")
        }
        lines.append("\(LocalizationKeys.RentSpecial.inputAmount.localized): \(result.formattedTotalInputAmount)")
        lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(result.tariffYear)")
        if result.isMinimumApplied {
            lines.append(LocalizationKeys.RentSpecial.attorneyMinimumApplied.localized)
        }

        if !result.courtMinimumWarnings.isEmpty {
            lines.append("")
            lines.append("\(LocalizationKeys.RentSpecial.courtMinimumWarningsTitle.localized):")
            lines.append(contentsOf: result.courtMinimumWarnings.map(\.warningMessage))
        }

        lines.append("")
        lines.append(result.legalReference)
        lines.append("")
        lines.append(LocalizationKeys.General.calculatedWithDenklem.localized)
        return lines.joined(separator: "\n")
    }

    // MARK: - Main Fee Cards

    private var mainFeeCards: some View {
        VStack(spacing: theme.spacingM) {
            if let evictionFee = result.evictionFee {
                mainFeeCard(
                    title: "\(LocalizationKeys.RentSpecial.eviction.localized) \(LocalizationKeys.RentSpecial.calculatedAttorneyFee.localized)",
                    amount: LocalizationHelper.formatCurrency(evictionFee)
                )
            }

            if let determinationFee = result.determinationFee {
                mainFeeCard(
                    title: "\(LocalizationKeys.RentSpecial.determination.localized) \(LocalizationKeys.RentSpecial.calculatedAttorneyFee.localized)",
                    amount: LocalizationHelper.formatCurrency(determinationFee)
                )
            }

            if result.evictionFee == nil && result.determinationFee == nil {
                mainFeeCard(
                    title: LocalizationKeys.RentSpecial.calculatedAttorneyFee.localized,
                    amount: result.formattedFee
                )
            }
        }
    }

    private func mainFeeCard(title: String, amount: String) -> some View {
        FeeResultCard(
            title: title,
            formattedAmount: amount,
            amountFontSize: 36
        )
    }

    // MARK: - Calculation Info Card

    private var calculationInfoCard: some View {
        VStack(spacing: theme.spacingM) {
            // Card Header
            HStack {
                Text(LocalizationKeys.Result.calculationInfo.localized)
                    .font(theme.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Spacer()
            }

            Divider()
                .background(theme.border)

            // Eviction Amount (if selected)
            if let evictionAmount = result.evictionAmount {
                detailRow(
                    label: LocalizationKeys.RentSpecial.eviction.localized,
                    value: LocalizationHelper.formatCurrency(evictionAmount)
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

            // Determination Amount (if selected)
            if let determinationAmount = result.determinationAmount {
                detailRow(
                    label: LocalizationKeys.RentSpecial.determination.localized,
                    value: LocalizationHelper.formatCurrency(determinationAmount)
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

            // Total Input Amount
            detailRow(
                label: LocalizationKeys.RentSpecial.inputAmount.localized,
                value: result.formattedTotalInputAmount
            )

            Divider()
                .background(theme.outline.opacity(0.2))

            // Tariff Year
            detailRow(
                label: LocalizationKeys.Result.tariffYear.localized,
                value: "\(result.tariffYear)"
            )

            // Minimum Fee Applied indicator
            if result.isMinimumApplied {
                Divider()
                    .background(theme.outline.opacity(0.2))

                HStack {
                    Image(systemName: "info.circle.fill")
                        .font(theme.footnote)
                        .foregroundStyle(theme.primaryText)
                        .accessibilityHidden(true)

                    Text(LocalizationKeys.RentSpecial.attorneyMinimumApplied.localized)
                        .font(theme.footnote)
                        .foregroundStyle(theme.textSecondary)

                    Spacer()
                }
            }
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
    }

    // MARK: - Court Minimum Warnings Card

    private var courtMinimumWarningsCard: some View {
        VStack(spacing: theme.spacingM) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(theme.headline)
                    .foregroundStyle(theme.warning)
                    .accessibilityHidden(true)

                Text(LocalizationKeys.RentSpecial.courtMinimumWarningsTitle.localized)
                    .font(theme.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)

                Spacer()
            }

            Divider()
                .background(theme.border)

            ForEach(result.courtMinimumWarnings) { warning in
                HStack(alignment: .top, spacing: theme.spacingS) {
                    Image(systemName: "info.circle")
                        .font(theme.footnote)
                        .foregroundStyle(theme.warning)
                        .accessibilityHidden(true)

                    Text(warning.warningMessage)
                        .font(theme.footnote)
                        .foregroundStyle(theme.textSecondary)
                        .multilineTextAlignment(.leading)

                    Spacer()
                }
            }
        }
        .padding(theme.spacingL)
        .background {
            RoundedRectangle(cornerRadius: theme.cornerRadiusL)
                .fill(theme.warning.opacity(0.1))
        }
        .overlay {
            RoundedRectangle(cornerRadius: theme.cornerRadiusL)
                .stroke(theme.warning.opacity(0.3), lineWidth: 1)
        }
    }

    // MARK: - Legal Reference Card

    private var legalReferenceCard: some View {
        LegalReferenceCard(text: result.legalReference)
    }

    // MARK: - Detail Row

    private func detailRow(label: String, value: String) -> some View {
        DetailRow(label: label, value: value)
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct TenancyAttorneyFeeResultSheet_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Both types selected
            TenancyAttorneyFeeResultSheet(result: TenancyAttorneyFeeResult(
                fee: 188_000,
                evictionFee: 156_000,
                determinationFee: 32_000,
                originalCalculatedFee: nil,
                isMinimumApplied: false,
                totalInputAmount: 1_200_000,
                evictionAmount: 1_000_000,
                determinationAmount: 200_000,
                courtMinimumWarnings: [
                    CourtMinimumWarning(
                        courtType: .civilPeace,
                        minimumFee: 30_000,
                        warningMessage: "Sulh Hukuk Mahkemesi asgari ücreti: 30.000 TL"
                    ),
                    CourtMinimumWarning(
                        courtType: .firstInstance,
                        minimumFee: 45_000,
                        warningMessage: "Asliye Mahkemesi asgari ücreti: 45.000 TL"
                    ),
                    CourtMinimumWarning(
                        courtType: .enforcement,
                        minimumFee: 18_000,
                        warningMessage: "İcra Mahkemesi asgari ücreti: 18.000 TL"
                    )
                ],
                tariffYear: 2026
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Both Types - Light")

            // Eviction only - minimum applied (88.90 TL → 30,000 TL)
            TenancyAttorneyFeeResultSheet(result: TenancyAttorneyFeeResult(
                fee: 30_000,
                evictionFee: 30_000,
                determinationFee: nil,
                originalCalculatedFee: 88.90,
                isMinimumApplied: true,
                totalInputAmount: 555,
                evictionAmount: 555,
                determinationAmount: nil,
                courtMinimumWarnings: [
                    CourtMinimumWarning(
                        courtType: .civilPeace,
                        minimumFee: 30_000,
                        warningMessage: "Sulh Hukuk Mahkemesi asgari ücreti: 30.000 TL"
                    )
                ],
                tariffYear: 2026
            ))
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Eviction Only - Dark")
        }
    }
}
