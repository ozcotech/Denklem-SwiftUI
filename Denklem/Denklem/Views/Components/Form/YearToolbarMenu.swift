//
//  YearToolbarMenu.swift
//  Denklem
//
//  Created by ozkan on 25.12.2026.
//

import SwiftUI

// MARK: - Year Picker Option
/// A year type that can be shown in `YearToolbarMenu`
/// (mediation `TariffYear` or `AttorneyFeeTariffYear`)
protocol YearPickerOption: Hashable, Identifiable {
    var displayName: String { get }
    /// Year value, used to list the newest year first
    var rawValue: Int { get }
    /// Says which year to choose while this year is new; nil when there is nothing to say
    func newYearNote(on date: Date) -> String?
}

extension YearPickerOption {
    func newYearNote(on date: Date) -> String? { nil }
}

extension TariffYear: YearPickerOption {
    /// The app opens with the tariff of the new year from 1 January on, but a mediation follows the tariff in force
    /// on the day it ended (2027: Art. 7/1). In January and February many of them ended in the year before, and in
    /// December some will end in the next year: then the old year is marked as soon as the app has the next tariff.
    func newYearNote(on date: Date) -> String? {
        let today = Calendar.current.dateComponents([.year, .month], from: date)
        guard today.year == rawValue, let month = today.month,
              month <= 2 || (month == 12 && TariffYear(rawValue: rawValue + 1) != nil) else { return nil }
        return LocalizationKeys.Result.newYearNote.localized
    }
}

/// Its tariff changes in November, on the day it is published
extension AttorneyFeeTariffYear: YearPickerOption {}

// MARK: - Year Toolbar Menu
/// Tariff year in the navigation bar: always visible, also while the form is scrolled.
/// The bar gives the button its glass. A new year has a small mark, and its list says which tariff applies.
@available(iOS 26.0, *)
struct YearToolbarMenu<Year: YearPickerOption>: View {
    @Environment(\.theme) private var theme

    let availableYears: [Year]
    let selectedYear: Year
    let onYearSelected: (Year) -> Void

    @State private var isShowingYears = false

    /// Newest year first (e.g. 2027, 2026, 2025)
    private var years: [Year] {
        availableYears.sorted { $0.rawValue > $1.rawValue }
    }

    var body: some View {
        let note = selectedYear.newYearNote(on: Date())

        Group {
            if let note {
                // A menu shows its title only in gray, therefore a popover with the note in the color of a reminder
                Button {
                    isShowingYears = true
                } label: {
                    yearLabel(isMarked: true)
                }
                .popover(isPresented: $isShowingYears) {
                    yearList(note: note)
                        .presentationCompactAdaptation(.popover)
                }
            } else {
                yearMenu
            }
        }
        .accessibilityLabel(LocalizationKeys.Result.tariffYear.localized)
        .accessibilityValue(selectedYear.displayName)
        .accessibilityHint([note, LocalizationKeys.Accessibility.yearPickerHint.localized].compactMap { $0 }.joined(separator: " "))
    }

    // MARK: - Button

    private func yearLabel(isMarked: Bool) -> some View {
        HStack(spacing: theme.spacingXS) {
            if isMarked {
                Image(systemName: "info.circle.fill")
                    .font(theme.caption)
                    .foregroundStyle(theme.reminder)
            }

            Text(selectedYear.displayName)
                .font(theme.callout)
                .fontWeight(.medium)

            Image(systemName: "chevron.down")
                .font(theme.caption)
                .fontWeight(.semibold)
        }
        .foregroundStyle(theme.textPrimary)
    }

    // MARK: - Years

    private var yearMenu: some View {
        Menu {
            ForEach(years) { year in
                Button {
                    onYearSelected(year)
                } label: {
                    HStack {
                        Text(year.displayName)
                        if selectedYear == year {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            yearLabel(isMarked: false)
        }
    }

    /// Looks like the menu, with the note above the years
    private func yearList(note: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ResultNote(text: note)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, theme.spacingS)

            ForEach(years) { year in
                Button {
                    isShowingYears = false
                    onYearSelected(year)
                } label: {
                    HStack(spacing: theme.spacingM) {
                        Image(systemName: "checkmark")
                            .fontWeight(.medium)
                            .foregroundStyle(theme.primaryText)
                            .opacity(selectedYear == year ? 1 : 0)
                            .accessibilityHidden(true)

                        Text(year.displayName)
                            .foregroundStyle(theme.textPrimary)

                        Spacer(minLength: 0)
                    }
                    .font(theme.body)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selectedYear == year ? .isSelected : [])
            }
        }
        .padding(theme.spacingL)
        .frame(width: 260)
    }
}
