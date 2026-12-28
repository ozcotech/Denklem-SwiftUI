//
//  SerialDisputesResultSheet.swift
//  Denklem
//
//  Created by ozkan on 31.01.2026.
//

import SwiftUI

// MARK: - Serial Disputes Result Sheet
/// Bottom sheet with the details of the serial disputes calculation
/// Opened from the fee under the Calculate button of SerialDisputesView
@available(iOS 26.0, *)
struct SerialDisputesResultSheet: View {

    // MARK: - Properties

    let result: SerialDisputesResult

    @Environment(\.theme) var theme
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
                    mainFeeCard
                    detailsCard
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
            ShareSheet(items: [ShareTextFile.url(for: result.shareText, name: "Denklem_SerialDisputes")])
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
            title: LocalizationKeys.Result.mediationFee.localized,
            formattedAmount: result.formattedTotalFee
        ) {
            if result.showsDisputeType {
                Text(result.disputeType.displayName)
                    .font(theme.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(theme.textSecondary)
            }
        }
    }

    // MARK: - Details Card

    private var detailsCard: some View {
        DetailsCard(title: LocalizationKeys.Result.calculationInfo.localized) {
            // Dispute Type
            if result.showsDisputeType {
                detailRow(
                    label: LocalizationKeys.SerialDisputes.disputeTypeLabel.localized,
                    value: result.disputeType.displayName
                )

                Divider()
                    .background(theme.outline.opacity(0.2))
            }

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
    }

    // MARK: - Detail Row

    private func detailRow(label: String, value: String) -> some View {
        DetailRow(label: label, value: value)
    }
}

// MARK: - Share Text

extension SerialDisputesResult {

    /// Plain-text summary for sharing; mirrors SerialDisputesResultSheet
    var shareText: String {
        var lines: [String] = []

        lines.append("\(LocalizationKeys.Result.mediationFee.localized):")
        lines.append(formattedTotalFee)
        lines.append("")

        lines.append("\(LocalizationKeys.Result.calculationInfo.localized):")
        if showsDisputeType {
            lines.append("\(LocalizationKeys.SerialDisputes.disputeTypeLabel.localized): \(disputeType.displayName)")
        }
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
#Preview {
    SerialDisputesResultSheet(result: SerialDisputesCalculator.calculate(
        disputeType: .commercial, fileCount: 12, tariffYear: .year2026
    ))
    .injectTheme(LightTheme())
}
