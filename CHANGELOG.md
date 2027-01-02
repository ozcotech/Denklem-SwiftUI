# Version History

### v2.7.2 (in preparation) - Introduction
- 👋 **Introduction**: One short film instead of three pages: a paper plane flies over the phone and shows the way from the home screen to the details of the fee

### v2.7.1 (January 2027) - Time Calculation and Consumer Disputes
- 🏠 **Home Screen**: The Mediation Fee button is a larger card with its own icon
- ⏱️ **Time Calculation**: Each card starts with its dispute types and both end dates; the last day is orange, and the details list the dispute types
- 🛒 **Consumer Disputes**: The form asks for the number of parties, and the details name the amount that may be added for more than two; the calculated amounts stay the same
- 👥 **Parties**: Without an agreement the 2027 fee can be calculated for a single reached party
- 📚 **Legislation**: The mediation tariff comes first in each year
- 🔶 **New Year Mark**: Also in December, once the next tariff is in the app
- 📝 **Reminders**: Shorter texts for the fee without an agreement, the attorney fee of tenancy cases, additional parties and the two-week period for a lawsuit
- ⚙️ **Settings**: Languages as TR, EN, SV and the supported years as 2025 → 2027
- 🔤 **Titles**: On the left on every screen, only the home screen has its name in the center; Time Calculation has a large title like Legislation and Settings

### v2.7.0 (December 2026) - 2027 Mediation Tariff
- 📅 **2027 Mediation Tariff**: All mediation fee calculations support 2027 (Official Gazette of 29 December 2026, in force from 1 January 2027); 2025 and 2026 stay as they are
- 👆 **One Question Less**: The 2027 fee is the same for all dispute types, so the app does not ask for the type
- 👥 **Parties**: Without an agreement the details show the fee of the first two hours and the amount for additional parties
- 🏦 **When the Ministry Pays**: Without an agreement the details show the stamp duty and the amount paid into the account, for all three years
- 📚 **Legislation**: Full text of the 2027 tariff
- 🔶 **New Year Mark**: In January and February the year button reminds that the tariff of the year in which the mediation was concluded applies

### v2.6.6 (December 2026) - New Design
- 🎨 **New Design**: Home screen, calculation screens, results, legislation and settings
- ⏱️ **Time Calculation**: Its own tab, with a time line and a calendar of the end dates
- 👆 **Fewer Taps**: Once a fee is on the screen, another answer updates it at once; missing answers are marked in orange
- 🧾 **Receipts**: The freelance receipt (SMM) looks like a receipt
- 🏠 **Tenancy Mediation Fee**: Eviction and rent determination together show two results, one for each view on the calculation, with the source article in the app
- 🛒 **Consumer Result**: Each result explains how it is calculated and what it is based on
- 👋 **Introduction**: Redrawn, shown once after the update, ends on the home screen
- 📚 **Legislation**: Full text of the Mediation Law
- 🛠️ **Fixes**: Typed amounts when the app language changes, legal references of the reinstatement fee
- 🔒 **Privacy Policy**: Rewritten, and opens in the language of the app

### v2.6.5 (December 2026) - Introduction
- 👋 **Introduction**: A short, animated three-step introduction to the mediation fee calculation; shown once, and again from Settings on request
- ⌨️ **Input Fields**: Tapping anywhere in an input field opens the keyboard (shared input component for all screens)
- 📱 **iPhone Duo**: The start screen image fills the whole screen
- 🧾 **SMM Calculation**: "Fee to Calculate" field and the withholding reminder in an orange capsule

### v2.6.4 (December 2026) - Non-Monetary Agreement
- ⚖️ **Non-Monetary Disputes**: Agreement / No Agreement selection; with an agreement, the minimum fee of the tariff applies (Art. 7/6 and 7/7)
- 🔄 **Mediation Fee Screen**: The old result is cleared when the year, dispute type or agreement status changes
- 🌍 **Warnings**: Input limit warnings follow the language selected in the app

### v2.6.3 (November 2026) - 2027 Attorney Fee Tariff, Legislation Search & Sharing
- ⚖️ **2027 Minimum Attorney Fee Tariff**: Attorney fee calculation supports the 2025, 2026 and 2027 tariffs; the tariff in force today is selected by default (attorney fee tariffs change in November, independently of the mediation tariff year)
- 📚 **Legislation Viewer**: 2025 and 2027 attorney fee tariffs added; select and copy any part of an article or copy a whole article; find-in-document with highlighted matches and previous/next navigation (Turkish-aware search: "icra" finds "İcra")
- 📤 **Share Every Result**: Attorney fee, tenancy, serial dispute and reinstatement results can now be shared as a text file, like mediation fee and consumer dispute results
- 📅 **Year Pickers**: Tariff years listed newest first; the start screen always opens with the active tariff year
- 🧪 **Calculation Tests**: 26 unit tests lock every calculation against the official 2025/2026 tariff tables
- 🧹 **Code Cleanup**: About 2,000 lines of unused code removed; mediation tariff years come from a single source, ready for the 2027 mediation tariff

### v2.6.1 (September 2026) - Open Source Link
- 🔗 **Open Source Code Link**: Added open source repository link to the app

### v2.6.0 (May 2026) - Consumer Dispute Calculation
- 🛒 **Consumer Dispute Special Calculation Method**: Added special calculation method for consumer disputes

### v2.5.6 (March 2026) - Toggle Buttons, Cable Connectors & Accessibility
- 🔘 **Toggle Button Design**: New toggle button pairs for mediation and attorney fee screens (replaces segmented pickers)
- 🔌 **Cable Connector System**: Visual circuit-board cables showing calculation flow paths
- 📊 **Inline Results**: Calculation results now displayed directly on screen with tap-to-expand detail view
- ♿ **VoiceOver Accessibility**: Full VoiceOver support across all screens and shared components
- 🇸🇪 **Swedish Localization**: Added Swedish language support
- 📤 **Text Export**: Share calculation results with detailed mediation fee breakdown as text file

### v2.4.3 (February 2026) - Tenancy & Unified Mediation Fee Screen
- 🏠 **Tenancy Disputes (Kira Tahliye/Tespit)**: Special calculation module for eviction and rent determination disputes
  - Attorney fee calculation with Sulh Hukuk minimum enforcement
  - Mediation fee calculation with Art. 7/7 minimum enforcement
  - Unified screen with segmented picker (Attorney | Mediation)
- 🔄 **Unified Mediation Fee Screen**: Merged DisputeTypeView + InputView into single MediationFeeView
  - Dropdown menu for dispute type selection (replaces 10-button grid)
  - Year picker, agreement selector, and input fields in one screen
  - Streamlined 2-step flow (DisputeCategoryView → MediationFeeView)
- 📊 **Survey Feature**: 2-question legal mini quiz with thank you card
- ⚡ **Performance**: Cached Bundle.localizedBundle, removed dead code, shared theme defaults

### v2.3.0 (February 2026) - Special Calculators & Navigation Update
- 🏢 **Attorney Fee Calculation**: New power of attorney fee calculator added for mediation process
- 📋 **Serial Dispute Calculation**: New serial dispute calculator module added
- 👨‍⚖️ **Reinstatement Disputes**: New calculation module for reinstatement cases
- 📱 **Tab Bar Navigation Overhaul**:
  - Previous tabs: Home, Legislation, About, Language button
  - New tabs: Home, Calculations, Legislation, Settings
  - Direct entry button on home screen for faster calculations
  - Language and theme preferences moved to Settings
  - About section integrated into Settings
- 🧮 **Calculations Screen Enhancement**:
  - General mediation fee calculations
  - Special calculations category (Attorney Fee, Serial Disputes, Reinstatement)
  - Other calculations category (Time Calculator, SMM Calculator)
- ⚡ **Improved User Experience**: Direct access from home screen to dispute type selection for faster workflow

### v2.0.0 (January 2026) - SwiftUI Native Rewrite
- ✨ Completely rewritten with SwiftUI
- 🎯 iOS 26.0+ minimum requirement
- 📅 2025 and 2026 tariff support
- 🎨 Liquid Glass modern design system
- 🌍 Turkish and English language support
- ⚡ Native performance optimizations
- 🌓 Light/Dark mode automatic theme
- 📱 Tab bar navigation system
- 🧮 Enhanced calculation engines

### v1.x (2025) - React Native Version
- 📱 First version with React Native
- 📅 2025 tariff support
- 🇹🇷 Turkish only
- 📊 Basic calculation features
