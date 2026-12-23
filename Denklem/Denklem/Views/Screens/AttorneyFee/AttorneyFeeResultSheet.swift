//
//  AttorneyFeeResultSheet.swift
//  Denklem
//
//  Created by ozkan on 28.01.2026.
//

import SwiftUI

// MARK: - Attorney Fee Result Sheet
/// Bottom sheet displaying attorney fee calculation result
@available(iOS 26.0, *)
struct AttorneyFeeResultSheet: View {

    // MARK: - Properties

    let result: AttorneyFeeResult

    @Environment(\.theme) var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground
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

                    // Calculation Info Card
                    calculationInfoCard

                    // Warnings Card (if any)
                    if !result.warnings.isEmpty {
                        warningsCard
                    }

                    // Legal Reference Card
                    legalReferenceCard
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.bottom, theme.spacingXXL)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .animatedBackground()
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
            ShareSheet(items: [ShareTextFile.url(for: shareText, name: "Denklem_AttorneyFee")])
        }
        .presentationBackground(.clear)
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Share Text

    /// Plain-text summary for sharing; mirrors the cards on this screen
    private var shareText: String {
        var lines: [String] = []

        lines.append("\(LocalizationKeys.AttorneyFee.calculatedFee.localized):")
        lines.append(LocalizationHelper.formatCurrency(result.fee))
        lines.append("")

        lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
        let type = calculationTypeDisplayName.replacingOccurrences(of: "\n", with: " – ")
        lines.append("\(LocalizationKeys.Calculation.typeHeader.localized): \(type)")
        if let baseAmount = result.breakdown.baseAmount {
            lines.append("\(baseAmountLabel): \(LocalizationHelper.formatCurrency(baseAmount))")
        }
        if let courtType = result.breakdown.courtType {
            lines.append("\(LocalizationKeys.AttorneyFee.courtType.localized): \(courtType.displayName)")
        }
        if let thirdPartFee = result.breakdown.thirdPartFee {
            lines.append("\(LocalizationKeys.AttorneyFee.thirdPartFee.localized): \(LocalizationHelper.formatCurrency(thirdPartFee))")
        }
        if let bonusAmount = result.breakdown.bonusAmount {
            lines.append("\(LocalizationKeys.AttorneyFee.bonusAmount.localized): \(LocalizationHelper.formatCurrency(bonusAmount))")
        }
        lines.append("\(LocalizationKeys.Result.tariffYear.localized): \(result.tariffYear)")
        if result.breakdown.isMinimumApplied {
            lines.append(LocalizationKeys.AttorneyFee.minimumFeeApplied.localized)
        }

        if !result.warnings.isEmpty {
            lines.append("")
            lines.append("\(LocalizationKeys.General.warning.localized):")
            lines.append(contentsOf: result.warnings)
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
            title: LocalizationKeys.AttorneyFee.calculatedFee.localized,
            formattedAmount: LocalizationHelper.formatCurrency(result.fee)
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

            // Calculation Type
            detailRow(
                label: LocalizationKeys.Calculation.typeHeader.localized,
                value: calculationTypeDisplayName
            )

            // Base Amount (if available)
            if let baseAmount = result.breakdown.baseAmount {
                Divider()
                    .background(theme.outline.opacity(0.2))

                detailRow(
                    label: baseAmountLabel,
                    value: LocalizationHelper.formatCurrency(baseAmount)
                )
            }

            // Court Type (if available)
            if let courtType = result.breakdown.courtType {
                Divider()
                    .background(theme.outline.opacity(0.2))

                detailRow(
                    label: LocalizationKeys.AttorneyFee.courtType.localized,
                    value: courtType.displayName
                )
            }

            // Third Part Fee (if available)
            if let thirdPartFee = result.breakdown.thirdPartFee {
                Divider()
                    .background(theme.outline.opacity(0.2))

                detailRow(
                    label: LocalizationKeys.AttorneyFee.thirdPartFee.localized,
                    value: LocalizationHelper.formatCurrency(thirdPartFee)
                )
            }

            // Bonus Amount (if available)
            if let bonusAmount = result.breakdown.bonusAmount {
                Divider()
                    .background(theme.outline.opacity(0.2))

                detailRow(
                    label: LocalizationKeys.AttorneyFee.bonusAmount.localized,
                    value: LocalizationHelper.formatCurrency(bonusAmount)
                )
            }

            Divider()
                .background(theme.outline.opacity(0.2))

            // Tariff Year
            detailRow(
                label: LocalizationKeys.Result.tariffYear.localized,
                value: "\(result.tariffYear)"
            )

            // Minimum Fee Applied indicator
            if result.breakdown.isMinimumApplied {
                Divider()
                    .background(theme.outline.opacity(0.2))

                HStack {
                    Image(systemName: "info.circle.fill")
                        .font(theme.footnote)
                        .foregroundStyle(theme.primaryText)
                        .accessibilityHidden(true)

                    Text(LocalizationKeys.AttorneyFee.minimumFeeApplied.localized)
                        .font(theme.footnote)
                        .foregroundStyle(theme.textSecondary)

                    Spacer()
                }
            }
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
    }

    // MARK: - Warnings Card

    private var warningsCard: some View {
        VStack(spacing: theme.spacingM) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(theme.headline)
                    .foregroundStyle(theme.warning)
                    .accessibilityHidden(true)

                Text(LocalizationKeys.General.warning.localized)
                    .font(theme.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)

                Spacer()
            }

            Divider()
                .background(theme.border)

            ForEach(result.warnings, id: \.self) { warning in
                HStack(alignment: .top, spacing: theme.spacingS) {
                    Image(systemName: "info.circle")
                        .font(theme.footnote)
                        .foregroundStyle(theme.warning)
                        .accessibilityHidden(true)

                    Text(warning)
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

    // MARK: - Computed Properties

    private var calculationTypeDisplayName: String {
        switch result.calculationType {
        case .monetaryAgreement:
            return "\(LocalizationKeys.AttorneyFee.monetaryType.localized)\n\(LocalizationKeys.AttorneyFee.agreed.localized)"
        case .monetaryNoAgreement:
            return "\(LocalizationKeys.AttorneyFee.monetaryType.localized)\n\(LocalizationKeys.AttorneyFee.notAgreed.localized)"
        case .nonMonetaryAgreement:
            return "\(LocalizationKeys.AttorneyFee.nonMonetaryType.localized)\n\(LocalizationKeys.AttorneyFee.agreed.localized)"
        case .nonMonetaryNoAgreement:
            return "\(LocalizationKeys.AttorneyFee.nonMonetaryType.localized)\n\(LocalizationKeys.AttorneyFee.notAgreed.localized)"
        }
    }

    /// Label for base amount row — changes based on calculation type
    private var baseAmountLabel: String {
        switch result.calculationType {
        case .monetaryNoAgreement:
            return LocalizationKeys.AttorneyFee.claimAmount.localized
        case .nonMonetaryAgreement, .nonMonetaryNoAgreement:
            return LocalizationKeys.AttorneyFee.flatFee.localized
        default:
            return LocalizationKeys.AttorneyFee.agreementAmount.localized
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct AttorneyFeeResultSheet_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Monetary Agreement Result
            AttorneyFeeResultSheet(result: AttorneyFeeResult(
                fee: 20000,
                calculationType: .monetaryAgreement,
                breakdown: AttorneyFeeBreakdown(
                    baseAmount: 100000,
                    thirdPartFee: 16000,
                    bonusAmount: 4000,
                    courtType: nil,
                    isMinimumApplied: false,
                    isMaximumApplied: false
                ),
                warnings: [],
                tariffYear: 2026
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Monetary Agreement - Light")

            // Non-Monetary Agreement Result
            AttorneyFeeResultSheet(result: AttorneyFeeResult(
                fee: 37500,
                calculationType: .nonMonetaryAgreement,
                breakdown: AttorneyFeeBreakdown(
                    baseAmount: 30000,
                    thirdPartFee: nil,
                    bonusAmount: 7500,
                    courtType: .civilPeace,
                    isMinimumApplied: false,
                    isMaximumApplied: false
                ),
                warnings: [],
                tariffYear: 2026
            ))
            .injectTheme(LightTheme())
            .previewDisplayName("Non-Monetary Agreement - Light")

            // No Agreement Result with Warning
            AttorneyFeeResultSheet(result: AttorneyFeeResult(
                fee: 8000,
                calculationType: .monetaryNoAgreement,
                breakdown: AttorneyFeeBreakdown(
                    baseAmount: nil,
                    thirdPartFee: nil,
                    bonusAmount: nil,
                    courtType: nil,
                    isMinimumApplied: true,
                    isMaximumApplied: false
                ),
                warnings: [LocalizationKeys.AttorneyFee.feeExceedsAmountWarning.localized],
                tariffYear: 2026
            ))
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("No Agreement - Dark")
        }
    }
}
