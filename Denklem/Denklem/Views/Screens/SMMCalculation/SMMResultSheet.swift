//
//  SMMResultSheet.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - SMM Result Sheet
/// Details of the SMM calculation: one paper receipt for a real person and one for a legal person
@available(iOS 26.0, *)
struct SMMResultSheet: View {

    let result: SMMCalculationResult

    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        // Observe language changes to trigger view refresh while sheet is open
        let _ = localeManager.refreshID

        NavigationStack {
            ScrollView {
                VStack(spacing: theme.spacingL) {
                    SMMReceipt(input: result.input, person: result.realPersonResult)
                    SMMReceipt(input: result.input, person: result.legalPersonResult)
                }
                .padding(.horizontal, theme.spacingL)
                .padding(.top, theme.spacingS)
                .padding(.bottom, theme.spacingXXL)
            }
            .animatedBackground()
            .navigationTitle(LocalizationKeys.SMMResult.title.localized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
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
        .presentationBackground(.clear)
        .presentationBackgroundInteraction(.enabled)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - SMM Receipt
/// Result for one kind of person, drawn like a paper receipt. It only looks like one: the last line says so.
/// Also used in the details of the mediation fee when there is no agreement: with a title of its own and only the amounts.
@available(iOS 26.0, *)
struct SMMReceipt: View {
    @Environment(\.theme) private var theme

    let input: SMMCalculationInput
    let person: SMMPersonResult
    /// Set: this title on the left like on the other cards, in place of "receipt" and the kind of person,
    /// and without the entered fee and the note at the end
    var title: String? = nil
    /// False: only the empty paper. When it turns true the rows fade in one after another.
    var isRevealed = true
    /// Place of the first row in the order of all rows on the screen, for the delay
    var firstRevealOrder = 0

    var body: some View {
        VStack(spacing: theme.spacingM) {
            VStack(spacing: theme.spacingM) {
                header
                cutLine
            }
            .modifier(reveal(0))

            if title == nil {
                VStack(spacing: theme.spacingS) {
                    row(LocalizationKeys.SMMResult.calculatedFee.localized, LocalizationHelper.formatCurrency(input.amount))

                    includedTaxes
                }

                cutLine
            }

            VStack(spacing: theme.spacingS + theme.spacingXS) {
                row(LocalizationKeys.SMMResult.grossFee.localized, person.formattedBrutFee)
                    .modifier(reveal(1))
                row(LocalizationKeys.SMMResult.withholding.localized, person.formattedStopaj)
                    .modifier(reveal(2))
                row(LocalizationKeys.SMMResult.netFee.localized, person.receiptNetFee)
                    .modifier(reveal(3))
                row(LocalizationKeys.SMMResult.vat.localized, person.formattedKdv)
                    .modifier(reveal(4))
            }

            cutLine
                .modifier(reveal(5))

            HStack(alignment: .firstTextBaseline) {
                Text(LocalizationKeys.SMMResult.totalCollected.localized)
                    .font(theme.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                    .layoutPriority(1)

                Spacer(minLength: theme.spacingS)

                Text(person.formattedTahsilEdilecekTutar)
                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                    .accentText()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .accessibilityElement(children: .combine)
            .modifier(reveal(5))

            if title == nil {
                Text(LocalizationKeys.SMMResult.receiptNote.localized)
                    .font(theme.caption)
                    .foregroundStyle(theme.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, theme.spacingL)
        .padding(.vertical, theme.spacingL + ReceiptPaper.toothHeight)
        // Between the glass cards of the mediation fee the receipt is glass too: solid paper did not match (user)
        .modifier(ReceiptBackground(isGlass: title != nil))
    }

    private func reveal(_ order: Int) -> RowReveal {
        RowReveal(isRevealed: isRevealed, order: firstRevealOrder + order)
    }

    // MARK: - Header

    @ViewBuilder
    private var header: some View {
        if let title {
            VStack(spacing: theme.spacingXS) {
                Text(title)
                    .font(theme.headline)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)

                includedTaxes
            }
        } else {
            VStack(spacing: theme.spacingXS) {
                Text(LocalizationKeys.SMMResult.receipt.localized)
                    .font(theme.footnote)
                    .foregroundStyle(theme.textSecondary)

                Text(person.personType.displayName)
                    .font(theme.title3)
                    .fontWeight(.bold)
                    .foregroundStyle(theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
            }
        }
    }

    /// "KDV Dahil, Stopaj Dahil"
    private var includedTaxes: some View {
        Text(input.calculationType.displayName)
            .font(theme.footnote)
            .foregroundStyle(theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Rows

    /// Label and amount with dots between them
    private func row(_ label: String, _ amount: String) -> some View {
        HStack(alignment: .lastTextBaseline, spacing: theme.spacingXS) {
            Text(label)
                .font(theme.footnote)
                .foregroundStyle(theme.textSecondary)
                .layoutPriority(1)

            HorizontalLine()
                .stroke(theme.textSecondary.opacity(0.6), style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [0.5, 4]))
                .frame(minWidth: theme.spacingS, maxWidth: .infinity)
                .frame(height: 1)

            Text(amount)
                .font(.system(size: 15, weight: .medium, design: .monospaced))
                .foregroundStyle(theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .layoutPriority(2)
        }
        .accessibilityElement(children: .combine)
    }

    private var cutLine: some View {
        HorizontalLine()
            .stroke(theme.textSecondary.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
            .frame(height: 1)
            .accessibilityHidden(true)
    }
}

// MARK: - Receipt Background
/// The torn-off shape of the receipt: solid paper, or the glass of the other details cards (`DetailsCard`)
@available(iOS 26.0, *)
private struct ReceiptBackground: ViewModifier {
    @Environment(\.theme) private var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let isGlass: Bool

    func body(content: Content) -> some View {
        if isGlass {
            content.glassEffect(isAnimatedBackground ? .clear : .regular, in: ReceiptPaper())
        } else {
            content.background {
                ReceiptPaper()
                    .fill(Self.paper)
                    .stroke(theme.outline.opacity(0.25), lineWidth: 0.5)
                    .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
            }
        }
    }

    /// Warm white, dark gray in dark mode
    private static let paper = Color(UIColor {
        $0.userInterfaceStyle == .dark
            ? UIColor(red: 0.16, green: 0.16, blue: 0.18, alpha: 1)
            : UIColor(red: 1, green: 0.992, blue: 0.97, alpha: 1)
    })
}

// MARK: - Row Reveal
/// Rows of the result sheets fade in one after another, 0.07 seconds apart
struct RowReveal: ViewModifier {
    let isRevealed: Bool
    let order: Int

    func body(content: Content) -> some View {
        content
            .opacity(isRevealed ? 1 : 0)
            .animation(.easeOut(duration: 0.35).delay(Double(order) * 0.07), value: isRevealed)
    }
}

// MARK: - Shapes

private struct HorizontalLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

/// Paper torn off a roll: small teeth along the top and the bottom edge
private struct ReceiptPaper: Shape {
    static let toothHeight: CGFloat = 6
    private static let toothWidth: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        // Whole teeth only, whatever the width is
        let count = max(1, Int((rect.width / Self.toothWidth).rounded()))
        let width = rect.width / CGFloat(count)

        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY + Self.toothHeight))
            for tooth in 0..<count {
                let x = rect.minX + CGFloat(tooth) * width
                path.addLine(to: CGPoint(x: x + width / 2, y: rect.minY))
                path.addLine(to: CGPoint(x: x + width, y: rect.minY + Self.toothHeight))
            }
            for tooth in 0..<count {
                let x = rect.maxX - CGFloat(tooth) * width
                if tooth == 0 { path.addLine(to: CGPoint(x: x, y: rect.maxY - Self.toothHeight)) }
                path.addLine(to: CGPoint(x: x - width / 2, y: rect.maxY))
                path.addLine(to: CGPoint(x: x - width, y: rect.maxY - Self.toothHeight))
            }
            path.closeSubpath()
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    SMMResultSheet(result: SMMCalculator.calculateSMM(
        input: SMMCalculationInput(amount: 4_520, calculationType: .vatIncludedWithholdingIncluded)
    ))
    .injectTheme(LightTheme())
}
