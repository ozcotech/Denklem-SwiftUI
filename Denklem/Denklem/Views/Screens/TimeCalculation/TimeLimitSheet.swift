//
//  TimeLimitSheet.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Time Limit Sheet
/// Details of one time limit: a time line from the assignment to the end of the extension, the same days
/// in a calendar, and the dispute types with the law behind it
@available(iOS 26.0, *)
struct TimeLimitSheet: View {

    let limit: TimeLimit
    let today: Date

    @ObservedObject private var localeManager = LocaleManager.shared
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        // Observe language changes to trigger view refresh while sheet is open
        let _ = localeManager.refreshID

        NavigationStack {
            ScrollView {
                VStack(spacing: theme.spacingL) {
                    DetailsCard {
                        TimeLine(limit: limit, today: today)
                    }

                    DetailsCard {
                        TimeLimitCalendar(limit: limit, today: today)
                    }
                    // The time line says the same days
                    .accessibilityHidden(true)

                    disputeTypesCard
                }
                .padding(.horizontal, theme.spacingM)
                .padding(.top, theme.spacingS)
                .padding(.bottom, theme.spacingXXL)
            }
            .animatedBackground()
            .navigationTitle(limit.title)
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

    // MARK: - Dispute Types

    /// Dispute types under the law that gives them this time limit
    private var disputeTypesCard: some View {
        DetailsCard(title: LocalizationKeys.TimeCalculation.disputeTypes.localized) {
            VStack(alignment: .leading, spacing: theme.spacingM) {
                ForEach(laws, id: \.self) { law in
                    VStack(alignment: .leading, spacing: theme.spacingXS) {
                        ForEach(limit.disputeTypes.filter { $0.timeLimitBasis == law }) { type in
                            Text(type.timeLimitName)
                                .font(theme.subheadline)
                                .foregroundStyle(theme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Label(law, systemImage: "book.closed.fill")
                            .labelStyle(.titleAndIcon)
                            .font(theme.footnote)
                            .foregroundStyle(theme.textSecondary)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var laws: [String] {
        var laws: [String] = []
        for law in limit.disputeTypes.compactMap(\.timeLimitBasis) where !laws.contains(law) { laws.append(law) }
        return laws
    }
}

// MARK: - Time Line
/// Assignment, end and end of the extension below each other; the line is solid up to today
@available(iOS 26.0, *)
private struct TimeLine: View {
    @Environment(\.theme) private var theme

    let limit: TimeLimit
    let today: Date

    private var daysPassed: Int { limit.daysPassed(on: today) }

    /// A tone for the days that have passed and a soft one for those to come
    private typealias Tone = (full: Color, soft: Color)
    private var normal: Tone { (theme.timeNormal, theme.timeNormalSoft) }
    private var extra: Tone { (theme.timeExtension, theme.timeExtensionSoft) }

    private let columnWidth: CGFloat = 24

    var body: some View {
        let end = limit.normalWeeks * 7, extendedEnd = limit.extendedWeeks * 7
        VStack(alignment: .leading, spacing: 0) {
            stop(LocalizationKeys.Input.assignmentDate.localized, limit.start, day: 0, color: normal, nextLine: normal)
            todayMark(normal, from: 0, to: end)
            stop(label(LocalizationKeys.TimeCalculation.Result.deadline, limit.normalWeeks), limit.deadline,
                 day: end, color: normal, nextLine: extra)
            todayMark(extra, from: end, to: extendedEnd)
            stop(label(LocalizationKeys.TimeCalculation.Result.extendedDeadline, limit.extendedWeeks), limit.extendedDeadline,
                 day: extendedEnd, color: extra, nextLine: nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// "Süre Sonu (3. hafta)"
    private func label(_ key: String, _ week: Int) -> String {
        "\(key.localized) (\(String(format: LocalizationKeys.TimeCalculation.nthWeek.localized, week)))"
    }

    /// One of the three days, filled once it is reached, and the line that leaves it
    private func stop(_ label: String, _ date: Date, day: Int, color: Tone, nextLine: Tone?) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(theme.footnote)
                .foregroundStyle(theme.textSecondary)

            Text(LocalizationHelper.formatDate(date))
                .font(theme.title3)
                .fontWeight(.bold)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accentText()

            HStack(spacing: theme.spacingS) {
                Text(LocalizationHelper.formatWeekday(date))
                    .font(theme.footnote)
                    .foregroundStyle(theme.textSecondary)

                Spacer(minLength: 0)

                if day > 0, daysPassed <= day {
                    TimeLimitStatusLabel(status: status(day: day), isExtension: daysPassed > limit.normalWeeks * 7)
                }
            }
        }
        .padding(.bottom, nextLine == nil ? 0 : theme.spacingL)
        .padding(.leading, columnWidth + theme.spacingM)
        .overlay(alignment: .topLeading) {
            VStack(spacing: 0) {
                ZStack {
                    Circle().fill(daysPassed >= day ? color.full : color.soft)
                    Circle().strokeBorder(color.full, lineWidth: 3)
                    if daysPassed >= day {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(Color.white)
                    }
                }
                .frame(width: columnWidth, height: columnWidth)

                if let nextLine {
                    (daysPassed > day ? nextLine.full : nextLine.soft).frame(width: 3)
                }
            }
            .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    /// Days that are left until this very day
    private func status(day: Int) -> TimeLimit.Status {
        let left = day - daysPassed
        return left == 0 ? .lastDay : .running(days: left)
    }

    /// Today, if it lies between two of the three days: the line is solid up to it
    @ViewBuilder
    private func todayMark(_ color: Tone, from first: Int, to last: Int) -> some View {
        if daysPassed > first && daysPassed < last {
            Text(String(format: LocalizationKeys.TimeCalculation.todayNthDay.localized, daysPassed))
                .font(theme.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(theme.textPrimary)
                .padding(.leading, columnWidth + theme.spacingM)
                .overlay(alignment: .leading) {
                    ZStack {
                        VStack(spacing: 0) {
                            color.full
                            color.soft
                        }
                        .frame(width: 3)

                        Circle().fill(color.full).frame(width: 13, height: 13)
                    }
                    .frame(width: columnWidth)
                    .accessibilityHidden(true)
                }

            color.soft
                .frame(width: 3, height: theme.spacingL)
                .frame(width: columnWidth)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Time Limit Calendar
/// The weeks from the assignment to the end of the extension: normal time blue, extension orange.
/// All three days fall on the same weekday, so they stand below each other.
@available(iOS 26.0, *)
private struct TimeLimitCalendar: View {
    @Environment(\.theme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    let limit: TimeLimit
    let today: Date

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = LocalizationHelper.currentLocale
        calendar.firstWeekday = LocalizationHelper.currentLocale.firstDayOfWeek == .sunday ? 1 : 2
        return calendar
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(monthTitle)
                .font(theme.headline)
                .fontWeight(.bold)
                .foregroundStyle(theme.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, theme.spacingXS)

            HStack(spacing: 0) {
                ForEach(weekdayNames, id: \.self) { name in
                    Text(name)
                        .font(theme.caption)
                        .foregroundStyle(theme.textSecondary)
                        .frame(maxWidth: .infinity)
                }
            }

            ForEach(weeks, id: \.self) { week in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { column in
                        dayCell(day: week * 7 + column - startColumn, column: column)
                    }
                }
            }

            HStack(spacing: theme.spacingM) {
                legend(LocalizationKeys.TimeCalculation.normalPeriod.localized) { Circle().fill(theme.timeNormal) }
                legend(LocalizationKeys.TimeCalculation.extensionPeriod.localized) { Circle().fill(theme.timeExtension) }
                if isTodayInCalendar {
                    legend(LocalizationKeys.TimeCalculation.today.localized) { Circle().strokeBorder(theme.textPrimary, lineWidth: 1.5) }
                }
                Spacer(minLength: 0)
            }
            .padding(.top, theme.spacingS)
        }
    }

    // MARK: - Weeks

    /// Column of the assignment day, 0 = first day of the week
    private var startColumn: Int {
        (calendar.component(.weekday, from: limit.start) - calendar.firstWeekday + 7) % 7
    }

    private var weeks: Range<Int> { 0..<(limit.extendedWeeks + 1) }

    private var isTodayInCalendar: Bool {
        let day = limit.daysPassed(on: today) + startColumn
        return day >= 0 && day < weeks.count * 7
    }

    private var weekdayNames: [String] {
        let names = calendar.shortStandaloneWeekdaySymbols
        return (0..<7).map { names[(calendar.firstWeekday - 1 + $0) % 7] }
    }

    /// "Aralık 2026 – Ocak 2027"
    private var monthTitle: String {
        let formatter = DateFormatter()
        formatter.locale = LocalizationHelper.currentLocale
        formatter.setLocalizedDateFormatFromTemplate("LLLL yyyy")
        let first = formatter.string(from: limit.start), last = formatter.string(from: limit.extendedDeadline)
        let title = first == last ? first : "\(first) – \(last)"
        // Swedish month names begin with a small letter
        return title.prefix(1).uppercased(with: LocalizationHelper.currentLocale) + title.dropFirst()
    }

    // MARK: - Day

    /// - Parameter day: days since the assignment, negative before it
    private func dayCell(day: Int, column: Int) -> some View {
        let date = calendar.date(byAdding: .day, value: day, to: limit.start) ?? limit.start
        let number = calendar.component(.day, from: date)
        let end = limit.normalWeeks * 7, extendedEnd = limit.extendedWeeks * 7
        let isNormal = (0...end).contains(day), isExtension = day > end && day <= extendedEnd
        let isMarked = [0, end, extendedEnd].contains(day), isToday = limit.daysPassed(on: today) == day

        return ZStack {
            if isNormal || isExtension {
                let startsHere = column == 0 || day == 0 || day == end + 1
                let endsHere = column == 6 || day == end || day == extendedEnd
                UnevenRoundedRectangle(
                    topLeadingRadius: startsHere ? 18 : 0, bottomLeadingRadius: startsHere ? 18 : 0,
                    bottomTrailingRadius: endsHere ? 18 : 0, topTrailingRadius: endsHere ? 18 : 0
                )
                .fill(isExtension ? theme.timeExtensionSoft : theme.timeNormalSoft)
            }

            if isMarked {
                // Smaller for today: the ring keeps a gap to it
                Circle().fill(day == extendedEnd ? theme.timeExtension : theme.primary)
                    .padding(isToday ? 3.5 : 0)
            }

            if isToday {
                Circle().strokeBorder(theme.textPrimary, lineWidth: 1.5)
            }

            VStack(spacing: -2) {
                Text(String(number))
                    .font(.system(size: 17, weight: isMarked ? .bold : .regular))

                // The first of a month says which one
                if number == 1 {
                    Text(monthName(date))
                        .font(.system(size: 9, weight: .semibold))
                }
            }
            .foregroundStyle(textColor(day: day, isMarked: isMarked, isInside: isNormal || isExtension))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 36)
    }

    private func textColor(day: Int, isMarked: Bool, isInside: Bool) -> Color {
        // Orange and the light blue of dark mode are bright: black stands out better on them
        if isMarked { return day == limit.extendedWeeks * 7 || colorScheme == .dark ? .black : .white }
        return isInside ? theme.textPrimary : theme.textSecondary.opacity(0.6)
    }

    private func monthName(_ date: Date) -> String {
        calendar.shortStandaloneMonthSymbols[calendar.component(.month, from: date) - 1]
    }

    private func legend(_ text: String, @ViewBuilder mark: () -> some View) -> some View {
        HStack(spacing: 6) {
            mark().frame(width: 12, height: 12)
            Text(text)
                .font(theme.footnote)
                .foregroundStyle(theme.textSecondary)
        }
    }
}

// MARK: - Preview

@available(iOS 26.0, *)
#Preview {
    TimeLimitSheet(limit: TimeCalculationViewModel().limits[0], today: Date())
        .injectTheme(LightTheme())
}
