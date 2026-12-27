# DENKLEM – Mediation Fee Calculator

**DENKLEM** is a free iPhone app that calculates mediation fees according to the official Turkish tariffs, in a few taps.
It works offline, collects no data, and speaks Turkish, English and Swedish.

*Denklem* is Turkish for "equation": the balance that mediation looks for between the parties.

**[Download on the App Store](https://apps.apple.com/us/app/denklem/id6746580824)** · [denklem.org](https://denklem.org)

<p align="center">
  <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/readme/home-screen.png" width="200" alt="Home screen">
  <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/readme/mediation-fee-screen.png" width="200" alt="Mediation fee">
  <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/readme/receipt-screen.png" width="200" alt="Details with receipt, dark mode">
  <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/readme/time-screen.png" width="200" alt="Time calculation">
</p>

## What It Calculates

| Calculation | What you get |
|---|---|
| **Mediation Fee** | The fee for 10 dispute types, with or without an agreement |
| **Tenancy** | Eviction and determination of the rent: mediation and attorney fee |
| **Consumer Dispute** | The fee, and who pays which part of it |
| **Reinstatement** | The fee from the compensation, the idle period wage and other rights |
| **Serial Disputes** | The fee for many similar files |
| **Freelance Receipt (SMM)** | VAT, withholding tax and net fee, as a receipt |
| **Attorney Fee** | The minimum attorney fee in mediation |
| **Time** | The end dates of a mediation, with extension |

Tariffs in the app: mediation 2025 and 2026, attorney fee 2025, 2026 and 2027.

## How It Works

1. **Choose** a calculation on the home screen.
2. **Answer** the questions on one card.
3. **Tap Calculate.** The fee appears below the button.
4. **Tap the fee** for the details, and share them as a text file.

### How the Mediation Fee Is Calculated

```mermaid
flowchart LR
    A{"Agreement?"}
    A -->|"Yes, on an amount"| B["Rates of the tariff,<br/>at least the minimum fee"]
    A -->|"Yes, not about money"| C["Minimum fee<br/>of the dispute type"]
    A -->|"No"| D["Hourly fee for the<br/>number of parties × 2 hours"]
```

The law behind every calculation: [Calculation Rules](Documentation/CALCULATION_RULES.md).

## In the App

- **Home**: all fee calculations
- **Time**: end dates of a mediation
- **Legislation**: tariffs, laws and regulations, with search
- **Settings**: language, light or dark mode, animated sky

## For Developers

Native SwiftUI with Liquid Glass, MVVM, no third-party packages. You need a Mac with Xcode 26 or later and iOS 26 or later.

```bash
git clone https://github.com/ozcotech/Denklem-SwiftUI.git
cd Denklem-SwiftUI
open Denklem/Denklem.xcodeproj
```

Run the app with Command + R and the tests with Command + U. The tests compare every calculation with the official tariffs.

More: [Folder Structure](Documentation/FOLDER_STRUCTURE.md) · [Screen Flow](Documentation/SCREEN_FLOW.md) ·
[Ideas for Later](Documentation/FUTURE_IDEAS.md)

## Version History

**v2.6.6**
- New design of all screens, with fewer taps to the result
- Time Calculation in its own tab, with a time line and a calendar
- Tenancy: two results for eviction and rent determination together, one for each view on the calculation

**Next: v2.7.0**
- The 2027 mediation tariff, as soon as it is published in the Official Gazette

All versions: [CHANGELOG.md](CHANGELOG.md)

## License

The source code is licensed under the [MIT License](LICENSE).

The license covers the source code only. The name "Denklem", the app icon and all other icons, images and illustrations in this
repository are not covered by it: all rights reserved. Please replace them if you publish your own version of the app.

Documents by others keep their own licenses, see [Resources/Legal](Denklem/Denklem/Resources/Legal/README.md).

## Author

**Özkan Cömert** · [denklem.org](https://denklem.org)

Built with the support of [Claude](https://claude.ai) by Anthropic. The app is for information and does not replace legal advice.
