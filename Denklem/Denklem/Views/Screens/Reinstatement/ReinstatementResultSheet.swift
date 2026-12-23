//
//  ReinstatementResultSheet.swift
//  Denklem
//
//  Created by ozkan on 03.02.2026.
//

import SwiftUI

// MARK: - Reinstatement Result Sheet
/// Bottom sheet with the details of the reinstatement calculation
/// Opened from the result under the Calculate button of ReinstatementView
@available(iOS 26.0, *)
struct ReinstatementResultSheet: View {

    // MARK: - Properties

    let result: ReinstatementResult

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

                    // Details Card - conditional based on agreement status
                    if result.agreementStatus == .agreed {
                        agreementDetailsCard
                    } else {
                        noAgreementDetailsCard
                    }

                    // Warning Card (only for no agreement case)
                    if result.agreementStatus == .notAgreed {
                        warningCard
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
            ShareSheet(items: [ShareTextFile.url(for: result.shareText, name: "Denklem_Reinstatement")])
        }
        .animatedBackground()
        .presentationBackground(.clear)
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Main Fee Card

    private var mainFeeCard: some View {
        FeeResultCard(
            title: LocalizationKeys.Reinstatement.totalFee.localized,
            formattedAmount: result.formattedTotalFee,
            amountFontSize: 32
        ) {
            HStack(spacing: theme.spacingXS) {
                Image(systemName: result.agreementStatus == .agreed ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(theme.caption)
                    .accessibilityHidden(true)

                Text(result.agreementStatus.displayName)
                    .font(theme.caption)
                    .fontWeight(.semibold)
            }
            .foregroundStyle(theme.textSecondary)
        }
    }

    // MARK: - Agreement Details Card

    private var agreementDetailsCard: some View {
        VStack(spacing: theme.spacingM) {
            // Card Header
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(theme.headline)
                    .foregroundStyle(theme.primaryText)
                    .accessibilityHidden(true)

                Text(LocalizationKeys.Reinstatement.calculationBreakdown.localized)
                    .font(theme.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Spacer()
            }

            Divider()
                .background(theme.border)

            if let breakdown = result.breakdown {
                // Non-Reinstatement Compensation
                detailRow(
                    label: LocalizationKeys.Reinstatement.nonReinstatementCompensation.localized,
                    value: breakdown.formattedCompensation
                )

                Divider()
                    .background(theme.outline.opacity(0.2))

                // Idle Period Wage
                detailRow(
                    label: LocalizationKeys.Reinstatement.idlePeriodWage.localized,
                    value: breakdown.formattedIdleWage
                )

                // Other Rights (if present)
                if let otherRights = breakdown.formattedOtherRights {
                    Divider()
                        .background(theme.outline.opacity(0.2))

                    detailRow(
                        label: LocalizationKeys.Reinstatement.otherRights.localized,
                        value: otherRights
                    )
                }

                Divider()
                    .background(theme.outline.opacity(0.2))

                // Total Amount
                detailRow(
                    label: LocalizationKeys.Reinstatement.totalAmount.localized,
                    value: breakdown.formattedTotalAmount,
                    isHighlighted: true
                )

                // Minimum Fee Note (if applied)
                if breakdown.isMinimumApplied {
                    Divider()
                        .background(theme.outline.opacity(0.2))

                    HStack(spacing: theme.spacingXS) {
                        Image(systemName: "info.circle")
                            .font(theme.caption)
                            .foregroundStyle(theme.warning)
                            .accessibilityHidden(true)

                        Text(LocalizationKeys.Reinstatement.minimumFeeApplied.localized)
                            .font(theme.caption)
                            .foregroundStyle(theme.warning)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            Divider()
                .background(theme.outline.opacity(0.2))

            // Tariff Year
            detailRow(
                label: LocalizationKeys.Result.tariffYear.localized,
                value: "\(result.tariffYear.rawValue)"
            )
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
    }

    // MARK: - No Agreement Details Card

    private var noAgreementDetailsCard: some View {
        VStack(spacing: theme.spacingM) {
            // Card Header
            HStack {
                Image(systemName: "info.circle.fill")
                    .font(theme.headline)
                    .foregroundStyle(theme.primaryText)
                    .accessibilityHidden(true)

                Text(LocalizationKeys.Result.calculationInfo.localized)
                    .font(theme.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Spacer()
            }

            Divider()
                .background(theme.border)

            // Fixed Fee Used
            if let fixedFee = result.formattedFixedFee {
                detailRow(
                    label: LocalizationKeys.Result.mediationFee.localized + " (x2)",
                    value: fixedFee
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

            // Party Count
            detailRow(
                label: LocalizationKeys.Reinstatement.partyCount.localized,
                value: "\(result.partyCount)"
            )

            Divider()
                .background(theme.outline.opacity(0.2))

            // Tariff Year
            detailRow(
                label: LocalizationKeys.Result.tariffYear.localized,
                value: "\(result.tariffYear.rawValue)"
            )
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
    }

    // MARK: - Warning Card

    private var warningCard: some View {
        VStack(spacing: theme.spacingS) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(theme.subheadline)
                    .foregroundStyle(theme.warning)
                    .accessibilityHidden(true)

                Text(LocalizationKeys.General.warning.localized)
                    .font(theme.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(theme.textPrimary)

                Spacer()
            }

            HStack(alignment: .top, spacing: theme.spacingS) {
                Text(LocalizationKeys.Reinstatement.noAgreementWarning.localized)
                    .font(theme.caption)
                    .foregroundStyle(theme.textSecondary)
                    .multilineTextAlignment(.leading)

                Spacer()
            }
        }
        .padding(theme.spacingM)
        .background {
            RoundedRectangle(cornerRadius: theme.cornerRadiusM)
                .fill(theme.warning.opacity(0.1))
        }
        .overlay {
            RoundedRectangle(cornerRadius: theme.cornerRadiusM)
                .stroke(theme.warning.opacity(0.3), lineWidth: 1)
        }
    }

    // MARK: - Legal Reference Card

    private var legalReferenceCard: some View {
        LegalReferenceCard(text: result.fullLegalReference)
    }

    // MARK: - Detail Row

    private func detailRow(label: String, value: String, isHighlighted: Bool = false) -> some View {
        DetailRow(label: label, value: value, isHighlighted: isHighlighted)
    }
}

// MARK: - Share Text

extension ReinstatementResult {

    /// Plain-text summary for sharing; mirrors ReinstatementResultSheet
    var shareText: String {
        var lines: [String] = []

        lines.append("\(LocalizationKeys.Reinstatement.totalFee.localized):")
        lines.append(formattedTotalFee)
        lines.append(agreementStatus.displayName)
        lines.append("")

        if agreementStatus == .agreed {
            lines.append("\(LocalizationKeys.Reinstatement.calculationBreakdown.localized):")
            if let breakdown {
                lines.append("\(LocalizationKeys.Reinstatement.nonReinstatementCompensation.localized): \(breakdown.formattedCompensation)")
                lines.append("\(LocalizationKeys.Reinstatement.idlePeriodWage.localized): \(breakdown.formattedIdleWage)")
                if let otherRights = breakdown.formattedOtherRights {
                    lines.append("\(LocalizationKeys.Reinstatement.otherRights.localized): \(otherRights)")
                }
                lines.append("\(LocalizationKeys.Reinstatement.totalAmount.localized): \(breakdown.formattedTotalAmount)")
                if breakdown.isMinimumApplied {
                    lines.append(LocalizationKeys.Reinstatement.minimumFeeApplied.localized)
                }
            }
            lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(tariffYear.rawValue)")
        } else {
            lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
            if let fixedFee = formattedFixedFee {
                lines.append("\(LocalizationKeys.Result.mediationFee.localized) (x2): \(fixedFee)")
            }
            lines.append("\(LocalizationKeys.Reinstatement.partyCount.localized): \(partyCount)")
            lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(tariffYear.rawValue)")
            lines.append("")
            lines.append("\(LocalizationKeys.General.warning.localized):")
            lines.append(LocalizationKeys.Reinstatement.noAgreementWarning.localized)
        }

        lines.append("")
        lines.append(fullLegalReference)
        lines.append("")
        lines.append(LocalizationKeys.General.calculatedWithDenklem.localized)
        return lines.joined(separator: "\n")
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct ReinstatementResultSheet_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Agreement Case - 2026
            ReinstatementResultSheet(result: ReinstatementResult.agreed(
                totalFee: 9600,
                tariffYear: .year2026,
                partyCount: 2,
                breakdown: ReinstatementBreakdown(
                    nonReinstatementCompensation: 100_000,
                    idlePeriodWage: 50_000,
                    otherRights: 10_000,
                    totalAmount: 160_000,
                    bracketFee: 9600,
                    isMinimumApplied: false
                )
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Agreement 2026 - Light")

            // No Agreement Case - 2026
            ReinstatementResultSheet(result: ReinstatementResult.notAgreed(
                totalFee: 4520,
                tariffYear: .year2026,
                partyCount: 2,
                fixedFeeUsed: 2260
            ))
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("No Agreement 2026 - Dark")

            // Agreement Case with Minimum Fee Applied
            ReinstatementResultSheet(result: ReinstatementResult.agreed(
                totalFee: 9000,
                tariffYear: .year2026,
                partyCount: 2,
                breakdown: ReinstatementBreakdown(
                    nonReinstatementCompensation: 50_000,
                    idlePeriodWage: 30_000,
                    otherRights: nil,
                    totalAmount: 80_000,
                    bracketFee: 4800,
                    isMinimumApplied: true
                )
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Min Fee Applied - Light")
        }
    }
}
