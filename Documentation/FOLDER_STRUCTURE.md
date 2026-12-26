# DENKLEM - Folder Structure

```
Denklem-SwiftUI/
├── README.md
├── Documentation/              # Tariff texts, calculation rules, screen flow, this file
└── Denklem/
    ├── Denklem.xcodeproj
    ├── Localizable.xcstrings   # All texts of the app: Turkish, English, Swedish
    ├── InfoPlist.xcstrings
    ├── Launch Screen.storyboard
    ├── Denklem/                # The app
    ├── DenklemTests/           # Unit tests
    └── DenklemUITests/         # Launch test
```

## The app

```
Denklem/Denklem/
├── DenklemApp.swift            # Entry point
├── Models/
│   ├── Calculation/            # Calculation engines
│   ├── Data/                   # Values of each tariff year, texts of the tariffs, laws and the regulation
│   └── Domain/                 # Dispute types, tariff years, inputs and results
├── Constants/                  # Limits, attorney fee values, time limits
├── Views/
│   ├── Screens/                # One folder per screen: view, view model, details sheet
│   │   ├── DisputeCategory/    # Home screen: all calculations, header photo, mediation fee card
│   │   ├── MediationFee/
│   │   ├── AttorneyFee/
│   │   ├── Reinstatement/
│   │   ├── TenancySpecial/
│   │   ├── SerialDisputes/
│   │   ├── ConsumerDispute/    # Also shows the opinion of the Ministry (PDF)
│   │   ├── SMMCalculation/     # Freelance receipt
│   │   ├── TimeCalculation/    # End dates
│   │   ├── Legislation/        # Tariffs, laws and the regulation with search
│   │   ├── Onboarding/         # Introduction
│   │   └── About/              # Settings
│   └── Components/
│       ├── Form/               # Parts of every calculation form: card, rows, fields, Calculate button, result, year menu
│       ├── Common/             # Details cards, rows, notes, icons, animated sky
│       └── Navigation/         # Tab bar
├── Theme/                      # Colors, fonts and spacing for light and dark
├── Localization/               # Keys of the texts, short names, notes, number and date formats
├── Managers/                   # Language, theme
├── Extensions/
├── Utils/                      # Amount typing, shared text files
├── Resources/Legal/            # Opinion of the Ministry (PDF)
├── Assets.xcassets             # Colors, photos, app icon
├── DenklemCardIcons.xcassets   # Icons of the home screen and the legislation
└── DenklemTabIcons.xcassets    # Icons of the tab bar
```

## Where to find what

| Question | Place |
|---|---|
| How is a fee calculated? | `Models/Calculation/`, explained in [Calculation Rules](CALCULATION_RULES.md) |
| Which calculations could come later? | [Ideas for Later](FUTURE_IDEAS.md) |
| Where are the amounts of a year? | `Models/Data/Tariff20xx.swift` (mediation), `Constants/AttorneyFeeConstants.swift` (attorney) |
| Which screen opens which? | [Screen Flow](SCREEN_FLOW.md) |
| What must never change? | `DenklemTests/CalculationLockTests.swift` |
