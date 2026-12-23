//
//  SerialDisputesResultView.swift
//  Denklem
//
//  Created by ozkan on 31.01.2026.
//

import SwiftUI

// MARK: - Serial Disputes Result View
/// View displaying serial disputes calculation result
/// Shown inline within SerialDisputesSheet after calculation
@available(iOS 26.0, *)
struct SerialDisputesResultView: View {

    // MARK: - Properties

    let result: SerialDisputesResult
    let theme: ThemeProtocol
    let onDismiss: () -> Void
    let onRecalculate: () -> Void

    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        ScrollView {
            VStack(spacing: theme.spacingL) {

                // Main Fee Card
                mainFeeCard

                // Details Card
                detailsCard

                // Legal Reference Card
                legalReferenceCard

                // Recalculate Button
                recalculateButton
            }
            .padding(.horizontal, theme.spacingM)
            .padding(.bottom, theme.spacingXXL)
        }
    }

    // MARK: - Main Fee Card

    private var mainFeeCard: some View {
        FeeResultCard(
            title: LocalizationKeys.Result.mediationFee.localized,
            formattedAmount: result.formattedTotalFee
        ) {
            Text(result.disputeType.displayName)
                .font(theme.caption)
                .fontWeight(.semibold)
                .foregroundStyle(theme.textSecondary)
        }
    }

    // MARK: - Details Card

    private var detailsCard: some View {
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

            // Dispute Type
            detailRow(
                label: LocalizationKeys.SerialDisputes.disputeTypeLabel.localized,
                value: result.disputeType.displayName
            )

            Divider()
                .background(theme.outline.opacity(0.2))

            // File Count
            detailRow(
                label: LocalizationKeys.SerialDisputes.fileCountLabel.localized,
                value: "\(result.fileCount)"
            )

            Divider()
                .background(theme.outline.opacity(0.2))

            // Fee Per File
            detailRow(
                label: LocalizationKeys.SerialDisputes.feePerFile.localized,
                value: result.formattedFeePerFile
            )

            Divider()
                .background(theme.outline.opacity(0.2))

            // Tariff Year
            detailRow(
                label: LocalizationKeys.SerialDisputes.tariffYearLabel.localized,
                value: "\(result.tariffYear)"
            )
        }
        .padding(theme.spacingL)
        .glassEffect(isAnimatedBackground ? .clear : .regular, in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))
    }

    // MARK: - Legal Reference Card

    private var legalReferenceCard: some View {
        LegalReferenceCard(text: result.legalReference)
    }

    // MARK: - Recalculate Button

    private var recalculateButton: some View {
        RecalculateButton(action: onRecalculate)
    }

    // MARK: - Detail Row

    private func detailRow(label: String, value: String) -> some View {
        DetailRow(label: label, value: value)
    }
}

// MARK: - Share Text

extension SerialDisputesResult {

    /// Plain-text summary for sharing; mirrors SerialDisputesResultView
    var shareText: String {
        var lines: [String] = []

        lines.append("\(LocalizationKeys.Result.mediationFee.localized):")
        lines.append(formattedTotalFee)
        lines.append("")

        lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
        lines.append("\(LocalizationKeys.SerialDisputes.disputeTypeLabel.localized): \(disputeType.displayName)")
        lines.append("\(LocalizationKeys.SerialDisputes.fileCountLabel.localized): \(fileCount)")
        lines.append("\(LocalizationKeys.SerialDisputes.feePerFile.localized): \(formattedFeePerFile)")
        lines.append("\(LocalizationKeys.SerialDisputes.tariffYearLabel.localized): \(tariffYear)")

        lines.append("")
        lines.append(legalReference)
        lines.append("")
        lines.append(LocalizationKeys.General.calculatedWithDenklem.localized)
        return lines.joined(separator: "\n")
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
struct SerialDisputesResultView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // Commercial 2026
            NavigationStack {
                SerialDisputesResultView(
                    result: SerialDisputesResult(
                        totalFee: 37500,
                        feePerFile: 7500,
                        disputeType: .commercial,
                        fileCount: 5,
                        tariffYear: 2026
                    ),
                    theme: LightTheme(),
                    onDismiss: {},
                    onRecalculate: {}
                )
                .navigationTitle(LocalizationKeys.SerialDisputes.resultTitle.localized)
                .navigationBarTitleDisplayMode(.inline)
            }
            .injectTheme(LightTheme())
            .previewDisplayName("Commercial 2026 - Light")

            // Non-Commercial 2025
            NavigationStack {
                SerialDisputesResultView(
                    result: SerialDisputesResult(
                        totalFee: 120000,
                        feePerFile: 4000,
                        disputeType: .nonCommercial,
                        fileCount: 30,
                        tariffYear: 2025
                    ),
                    theme: DarkTheme(),
                    onDismiss: {},
                    onRecalculate: {}
                )
                .navigationTitle(LocalizationKeys.SerialDisputes.resultTitle.localized)
                .navigationBarTitleDisplayMode(.inline)
            }
            .injectTheme(DarkTheme())
            .preferredColorScheme(.dark)
            .previewDisplayName("Non-Commercial 2025 - Dark")
        }
    }
}
