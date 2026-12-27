//
//  FormDateField.swift
//  Denklem
//
//  Created by ozkan on 26.12.2026.
//

import SwiftUI

// MARK: - Form Date Field
/// A day inside a FormCard: arrows for the day before and after (hold for more), the date between them.
/// A tap on the date opens the calendar below it, a day chosen there closes it again.
@available(iOS 26.0, *)
struct FormDateField: View {
    @Environment(\.theme) private var theme

    @Binding var date: Date
    let range: ClosedRange<Date>
    let label: String

    @State private var isCalendarOpen = false

    var body: some View {
        VStack(spacing: theme.spacingS) {
            HStack(spacing: 0) {
                stepButton("chevron.left", label: LocalizationKeys.Accessibility.previousDay.localized, offset: -1)

                dateButton

                stepButton("chevron.right", label: LocalizationKeys.Accessibility.nextDay.localized, offset: 1)
            }
            .padding(3)
            .frame(height: 50)
            .formFieldBackground()

            if isCalendarOpen {
                DatePicker(label, selection: calendarSelection, in: range, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(theme.primary)
                    .glassAppear()
            }
        }
        // The calendar shows as far as the card has grown and never lies over the cards below
        .clipped()
    }

    // MARK: - Date

    private var dateButton: some View {
        Button {
            withAnimation(.glassExpand) { isCalendarOpen.toggle() }
        } label: {
            VStack(spacing: 0) {
                Text(LocalizationHelper.formatDate(date))
                    .font(theme.headline)
                    .foregroundStyle(theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(LocalizationHelper.formatWeekday(date))
                    .font(theme.caption)
                    .foregroundStyle(theme.textSecondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue("\(LocalizationHelper.formatDate(date)), \(LocalizationHelper.formatWeekday(date))")
        .accessibilityHint(LocalizationKeys.Accessibility.calendarHint.localized)
    }

    /// A day tapped in the calendar closes it. The month and year wheels change the date as well,
    /// but there the day itself is still to be chosen.
    private var calendarSelection: Binding<Date> {
        Binding {
            date
        } set: { newDate in
            guard !Calendar.current.isDate(newDate, inSameDayAs: date) else { return }
            let isWheel = Self.isMonthChange(from: date, to: newDate)
            date = newDate
            if !isWheel {
                withAnimation(.glassExpand) { isCalendarOpen = false }
            }
        }
    }

    /// Same day of another month or year, or its last day if the month is shorter (31 January, 28 February)
    static func isMonthChange(from old: Date, to new: Date) -> Bool {
        let calendar = Calendar.current
        guard !calendar.isDate(old, equalTo: new, toGranularity: .month),
              let daysInMonth = calendar.range(of: .day, in: .month, for: new)?.count else { return false }
        return calendar.component(.day, from: new) == min(calendar.component(.day, from: old), daysInMonth)
    }

    // MARK: - Arrows

    /// Another day, nil outside the range
    private func day(_ offset: Int) -> Date? {
        guard let day = Calendar.current.date(byAdding: .day, value: offset, to: date), range.contains(day) else { return nil }
        return day
    }

    private func stepButton(_ symbol: String, label: String, offset: Int) -> some View {
        let isEnabled = day(offset) != nil
        return Button {
            // Worked out here and not before: while the button is held, every step starts from the last one
            if let day = day(offset) { date = day }
        } label: {
            Image(systemName: symbol)
                .font(theme.headline)
                .foregroundStyle(theme.textPrimary)
                .opacity(isEnabled ? 1 : 0.3)
                .frame(width: 56)
                .frame(maxHeight: .infinity)
                .background(theme.segment, in: Capsule())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
        .accessibilityValue(LocalizationHelper.formatDate(date))
    }
}
