//
//  TenancyMediationFeeResultSheet.swift
//  Denklem
//
//  Created by ozkan on 06.02.2026.
//

import SwiftUI

// MARK: - Tenancy Mediation Fee Result Sheet
/// Bottom sheet displaying tenancy mediation fee calculation result
/// If both types: shows eviction fee, determination fee, and total
/// If single type: shows just the fee
/// Eviction note: user entered full rent, app used half for calculation
@available(iOS 26.0, *)
struct TenancyMediationFeeResultSheet: View {

    // MARK: - Properties

    let result: TenancyMediationFeeResult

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

                    // Main Fee Card
                    mainFeeCard

                    // Fee Breakdown Card (if both types)
                    if result.hasBothTypes {
                        feeBreakdownCard
                    }

                    // Calculation Info Card
                    calculationInfoCard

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
            ShareSheet(items: [ShareTextFile.url(for: shareText, name: "Denklem_TenancyMediationFee")])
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

        let title = result.hasBothTypes
            ? LocalizationKeys.RentSpecial.totalMediationFee.localized
            : LocalizationKeys.Result.mediationFee.localized
        lines.append("\(title):")
        lines.append(result.formattedTotalFee)

        if result.hasBothTypes {
            if let formattedEvictionFee = result.formattedEvictionFee {
                lines.append("\(LocalizationKeys.RentSpecial.evictionMediationFee.localized): \(formattedEvictionFee)")
            }
            if let formattedDeterminationFee = result.formattedDeterminationFee {
                lines.append("\(LocalizationKeys.RentSpecial.determinationMediationFee.localized): \(formattedDeterminationFee)")
            }
        }
        lines.append("")

        lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
        if let evictionOriginalAmount = result.evictionOriginalAmount,
           let evictionInputAmount = result.evictionInputAmount {
            lines.append("\(LocalizationKeys.RentSpecial.evictionOriginalAmount.localized): \(LocalizationHelper.formatCurrency(evictionOriginalAmount))")
            lines.append("\(LocalizationKeys.RentSpecial.evictionCalculationBase.localized): \(LocalizationHelper.formatCurrency(evictionInputAmount))")
        }
        if let determinationInputAmount = result.determinationInputAmount {
            lines.append("\(LocalizationKeys.RentSpecial.determination.localized): \(LocalizationHelper.formatCurrency(determinationInputAmount))")
        }
        lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(result.tariffYear)")
        if result.isMinimumApplied {
            lines.append(LocalizationKeys.RentSpecial.mediationMinimumApplied.localized)
        }

        lines.append("")
        lines.append(result.legalReference)
        lines.append("")
        lines.append(LocalizationKeys.General.calculatedWithDenklem.localized)
        return lines.joined(separator: "\n")
    }

    // MARK: - Main Fee Card

    private var mainFeeCard: some View {
        FeeResultCard(
            title: result.hasBothTypes
                ? LocalizationKeys.RentSpecial.totalMediationFee.localized
                : LocalizationKeys.Result.mediationFee.localized,
            formattedAmount: result.formattedTotalFee
        )
    }

    // MARK: - Fee Breakdown Card

    private var feeBreakdownCard: some View {
        VStack(spacing: theme.spacingM) {
            // Eviction Fee
            if let formattedEvictionFee = result.formattedEvictionFee {
                detailRow(
                    label: LocalizationKeys.RentSpecial.evictionMediationFee.localized,
                    value: formattedEvictionFee
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

            // Determination Fee
            if let formattedDeterminationFee = result.formattedDeterminationFee {
                detailRow(
                    label: LocalizationKeys.RentSpecial.determinationMediationFee.localized,
                    value: formattedDeterminationFee
                )
            }
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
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

            // Eviction info (if selected)
            if let evictionOriginalAmount = result.evictionOriginalAmount,
               let evictionInputAmount = result.evictionInputAmount {
                // Original amount entered by user
                detailRow(
                    label: LocalizationKeys.RentSpecial.evictionOriginalAmount.localized,
                    value: LocalizationHelper.formatCurrency(evictionOriginalAmount)
                )

                Divider()
                    .background(theme.outline.opacity(0.2))

                // Calculation base (half)
                detailRow(
                    label: LocalizationKeys.RentSpecial.evictionCalculationBase.localized,
                    value: LocalizationHelper.formatCurrency(evictionInputAmount)
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

            // Determination info (if selected)
            if let determinationInputAmount = result.determinationInputAmount {
                detailRow(
                    label: LocalizationKeys.RentSpecial.determination.localized,
                    value: LocalizationHelper.formatCurrency(determinationInputAmount)
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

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

                    Text(LocalizationKeys.RentSpecial.mediationMinimumApplied.localized)
                        .font(theme.footnote)
                        .foregroundStyle(theme.textSecondary)

                    Spacer()
                }
            }
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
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
struct TenancyMediationFeeResultSheet_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Both types selected - no minimum applied
            TenancyMediationFeeResultSheet(result: TenancyMediationFeeResult(
                evictionFee: 18_000,
                determinationFee: 36_000,
                totalFee: 54_000,
                originalCalculatedFee: nil,
                isMinimumApplied: false,
                evictionInputAmount: 300_000,
                evictionOriginalAmount: 600_000,
                determinationInputAmount: 600_000,
                tariffYear: 2026
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Both Types - Light")

            // Eviction only - minimum applied (small amount → 9,000 TL)
            TenancyMediationFeeResultSheet(result: TenancyMediationFeeResult(
                evictionFee: 600,
                determinationFee: nil,
                totalFee: 9_000,
                originalCalculatedFee: 600,
                isMinimumApplied: true,
                evictionInputAmount: 10_000,
                evictionOriginalAmount: 20_000,
                determinationInputAmount: nil,
                tariffYear: 2026
            ))
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Minimum Applied - Dark")

            // Determination only
            TenancyMediationFeeResultSheet(result: TenancyMediationFeeResult(
                evictionFee: nil,
                determinationFee: 36_000,
                totalFee: 36_000,
                originalCalculatedFee: nil,
                isMinimumApplied: false,
                evictionInputAmount: nil,
                evictionOriginalAmount: nil,
                determinationInputAmount: 600_000,
                tariffYear: 2026
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Determination Only - Light")
        }
    }
}
