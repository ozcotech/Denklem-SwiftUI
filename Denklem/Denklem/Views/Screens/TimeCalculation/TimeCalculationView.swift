//
//  TimeCalculationView.swift
//  Denklem
//
//  Created by ozkan on 03.01.2026.
//

import SwiftUI

// MARK: - Time Calculation View
/// Screen for the end dates of a mediation: the day of the assignment and one card per time limit.
/// Nothing to calculate by hand, the end dates follow the day. A tap on a card opens the details. Has its own tab.
@available(iOS 26.0, *)
struct TimeCalculationView: View {

    // MARK: - Properties

    @StateObject private var viewModel = TimeCalculationViewModel()
    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) var theme
    @Environment(\.scenePhase) private var scenePhase

    @State private var selectedLimit: TimeLimit?

    // MARK: - Body

    var body: some View {
        // Observe language changes to trigger view refresh
        let _ = localeManager.refreshID

        ScrollView {
            VStack(spacing: theme.spacingM) {
                FormCard {
                    FormRow(label: LocalizationKeys.Input.assignmentDate.localized, isFirst: true) {
                        FormDateField(
                            date: $viewModel.startDate,
                            range: viewModel.dateRange,
                            label: LocalizationKeys.Input.assignmentDate.localized
                        )
                    }
                }

                if let errorMessage = viewModel.errorMessage {
                    ErrorBannerView(message: errorMessage)
                }

                ForEach(viewModel.limits) { limit in
                    TimeLimitCard(limit: limit, today: viewModel.today) {
                        selectedLimit = limit
                    }
                }
            }
            .padding(.horizontal, theme.spacingM)
            .padding(.top, theme.spacingS)
            .padding(.bottom, theme.spacingXXL)
        }
        .navigationTitle(LocalizationKeys.ScreenTitle.timeCalculation.localized)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // The way back from a far date
            if !viewModel.isStartToday {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(LocalizationKeys.TimeCalculation.today.localized) {
                        viewModel.selectToday()
                    }
                    .font(theme.callout)
                    .tint(theme.textPrimary)
                }
            }
        }
        .tabBarGrass()
        .animatedBackground()
        .sheet(item: $selectedLimit) { limit in
            TimeLimitSheet(limit: limit, today: viewModel.today)
        }
        // The days that are left change at midnight and while the app was in the background
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { viewModel.updateToday() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            viewModel.updateToday()
        }
    }
}

// MARK: - Time Limit Card
/// One time limit: its dispute types, both end dates, how much of it has passed and the days that are left
@available(iOS 26.0, *)
struct TimeLimitCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.isAnimatedBackground) private var isAnimatedBackground

    let limit: TimeLimit
    let today: Date
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Text(limit.bulletedNames)
                    .font(theme.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(theme.textPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(limit.spokenNames)

                HStack(alignment: .top, spacing: theme.spacingS) {
                    endDate(LocalizationKeys.TimeCalculation.Result.deadline.localized, limit.deadline, .leading)
                    Spacer(minLength: 0)
                    endDate(LocalizationKeys.TimeCalculation.Result.extendedDeadline.localized, limit.extendedDeadline,
                            .trailing, isLastDay: true)
                }

                TimeLimitBar(limit: limit, today: today)

                HStack(spacing: theme.spacingS) {
                    Text(limit.title)
                        .font(theme.headline)
                        .foregroundStyle(theme.textPrimary)
                        .fixedSize()

                    Spacer(minLength: 0)

                    TimeLimitStatusLabel(status: limit.status(on: today))

                    Image(systemName: "chevron.right")
                        .font(theme.footnote)
                        .fontWeight(.semibold)
                        .accentText()
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, theme.spacingM)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        // Plain: the glass belongs to the card; dims a little while pressed
        .buttonStyle(.plain)
        .glassEffect(isAnimatedBackground ? .clear : .regular,
                     in: RoundedRectangle(cornerRadius: theme.cornerRadiusXXL, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityHint(LocalizationKeys.Accessibility.expandCollapseHint.localized)
    }

    private func endDate(_ label: String, _ date: Date, _ alignment: HorizontalAlignment, isLastDay: Bool = false) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(label)
                .font(theme.footnote)
                .foregroundStyle(theme.textSecondary)

            Text(LocalizationHelper.formatDate(date))
                .font(theme.headline)
                .fontWeight(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .timeLimitDate(isLastDay: isLastDay)

            Text(LocalizationHelper.formatWeekday(date))
                .font(theme.footnote)
                .foregroundStyle(theme.textSecondary)
        }
    }
}

// MARK: - Time Limit Date Color
@available(iOS 26.0, *)
extension View {
    /// The last day of all in orange like the extension, the other dates in the color of the amounts
    func timeLimitDate(isLastDay: Bool) -> some View {
        modifier(TimeLimitDateColor(isLastDay: isLastDay))
    }
}

@available(iOS 26.0, *)
private struct TimeLimitDateColor: ViewModifier {
    @Environment(\.theme) private var theme
    let isLastDay: Bool

    func body(content: Content) -> some View {
        if isLastDay {
            content.foregroundStyle(theme.reminder)
        } else {
            content.accentText()
        }
    }
}

// MARK: - Time Limit Status Label
/// "9 gün kaldı": blue in the normal time, orange in the extension, gray when both ends have passed
@available(iOS 26.0, *)
struct TimeLimitStatusLabel: View {
    @Environment(\.theme) private var theme

    let status: TimeLimit.Status
    /// Orange as well when only the extension is left but the text does not name it
    var isExtension = false

    var body: some View {
        Text(status.text)
            .font(theme.footnote)
            .fontWeight(.semibold)
            .foregroundStyle(status == .ended ? theme.textSecondary : theme.textPrimary)
            .lineLimit(1)
            // The longest text ("Förlängning: 3 dagar kvar") on the smallest phone
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(tint, in: Capsule())
    }

    private var tint: Color {
        switch status {
        case .running where !isExtension: return theme.timeNormalSoft
        case .running: return theme.timeExtensionSoft
        case .lastDay, .extended, .lastExtendedDay: return theme.timeExtensionSoft
        case .ended: return Color(.tertiarySystemFill)
        }
    }
}

// MARK: - Time Limit Bar
/// The normal time (blue) and the extension (orange) in the right proportion, filled up to today
@available(iOS 26.0, *)
struct TimeLimitBar: View {
    @Environment(\.theme) private var theme

    let limit: TimeLimit
    let today: Date

    private let gap: CGFloat = 4

    var body: some View {
        GeometryReader { geometry in
            let normalWidth = (geometry.size.width - gap) * CGFloat(limit.normalWeeks) / CGFloat(limit.extendedWeeks)
            let progress = limit.progress(on: today)
            HStack(spacing: gap) {
                part(theme.timeNormal, soft: theme.timeNormalSoft, width: normalWidth, progress: progress.normal)
                part(theme.timeExtension, soft: theme.timeExtensionSoft,
                     width: geometry.size.width - gap - normalWidth, progress: progress.extension)
            }
        }
        .frame(height: 8)
        .animation(.glassAppear, value: limit.start)
        // The days that are left say the same
        .accessibilityHidden(true)
    }

    private func part(_ color: Color, soft: Color, width: CGFloat, progress: Double) -> some View {
        ZStack(alignment: .leading) {
            soft
            color.frame(width: width * CGFloat(progress))
        }
        .frame(width: width)
        .clipShape(Capsule())
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview("Light") {
    NavigationStack {
        TimeCalculationView()
    }
    .injectTheme(LightTheme())
}

@available(iOS 26.0, *)
#Preview("Dark") {
    NavigationStack {
        TimeCalculationView()
    }
    .injectTheme(DarkTheme())
    .preferredColorScheme(.dark)
}
