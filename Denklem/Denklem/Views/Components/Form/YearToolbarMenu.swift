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
}

extension TariffYear: YearPickerOption {}
extension AttorneyFeeTariffYear: YearPickerOption {}

// MARK: - Year Toolbar Menu
/// Tariff year in the navigation bar: always visible, also while the form is scrolled.
/// The bar gives the button its glass.
@available(iOS 26.0, *)
struct YearToolbarMenu<Year: YearPickerOption>: View {
    @Environment(\.theme) private var theme

    let availableYears: [Year]
    let selectedYear: Year
    let onYearSelected: (Year) -> Void

    var body: some View {
        Menu {
            // Newest year first (e.g. 2027, 2026, 2025)
            ForEach(availableYears.sorted { $0.rawValue > $1.rawValue }) { year in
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
            HStack(spacing: theme.spacingXS) {
                Text(selectedYear.displayName)
                    .font(theme.callout)
                    .fontWeight(.medium)

                Image(systemName: "chevron.down")
                    .font(theme.caption)
                    .fontWeight(.semibold)
            }
            .foregroundStyle(theme.textPrimary)
        }
        .accessibilityLabel(LocalizationKeys.Result.tariffYear.localized)
        .accessibilityValue(selectedYear.displayName)
        .accessibilityHint(LocalizationKeys.Accessibility.yearPickerHint.localized)
    }
}
