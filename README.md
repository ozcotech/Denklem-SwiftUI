# 🧮 DENKLEM – Mediation Fee Calculator

**DENKLEM** (from Latin "aequare" = "to equalize") is a comprehensive **native iOS application** for calculating mediation fees according to Turkish law. Written from scratch with SwiftUI, the app performs calculations based on the 2025 and 2026 mediation fee tariffs.

The name "DENKLEM" reflects the concept of creating equality and balance between parties, which aligns perfectly with the essence of mediation: establishing balance and fair resolution between disputing parties.

> 🚀 **First Version Available on the App Store!**
> Download now: [DENKLEM on App Store](https://apps.apple.com/us/app/denklem/id6746580824)

> [![Built with Claude](https://img.shields.io/badge/Built%20with-Claude%20by%20Anthropic-D97757?style=for-the-badge&logo=anthropic&logoColor=white)](https://claude.ai)
>
> This entire project was developed with the support of [Claude](https://claude.ai) by Anthropic — from architecture decisions to code implementation, testing strategies, and accessibility improvements.

---

## 🔀 Calculation Flow

```mermaid
flowchart LR
    START["Select Year"] --> M{"Monetary?"}

    M -->|Yes| AGR{"Agreement?"}
    M -->|No| NM{"Agreement?"}

    AGR -->|Yes| PATH_A["Agreement"]
    AGR -->|No| PATH_B["NoAgreement"]

    PATH_A --> DT_A["Dispute Type"]
    DT_A --> AMT["Enter Amount"]
    AMT --> CALC_A["Bracket Calc<br/>vs MinFee"]
    CALC_A --> RES_A["Result +<br/>Breakdown"]

    PATH_B --> DT_B["Dispute Type"]
    DT_B --> PC_B["Party Count"]
    PC_B --> CALC_B["FixedFee × Hours"]
    CALC_B --> RES_B["Result +<br/>SMM"]

    NM -->|Yes| DT_C["Dispute Type"]
    NM -->|No| PATH_B
    DT_C --> CALC_C["MinFee"]
    CALC_C --> RES_C["Result"]

    style START fill:#1a73e8,color:#fff
    style M fill:#ff6d00,color:#fff
    style AGR fill:#ff6d00,color:#fff
    style PATH_A fill:#2e7d32,color:#fff
    style PATH_B fill:#c62828,color:#fff
    style NM fill:#ff6d00,color:#fff
    style CALC_A fill:#7b1fa2,color:#fff
    style CALC_B fill:#7b1fa2,color:#fff
    style CALC_C fill:#7b1fa2,color:#fff
    style RES_A fill:#e8710a,color:#fff
    style RES_B fill:#e8710a,color:#fff
    style RES_C fill:#e8710a,color:#fff
```

> 📖 For more details, see the full [Mediation Fee Calculation System documentation](Documentation/MediationFeeCalculationSystem.md).

---

## 🎯 How It Works

### **Monetary Dispute - With Agreement:**
1. Calculations → Mediation Fee → Select year → "Monetary" → "Agreement" → Select dispute type
2. Follow cable connector guides → Enter agreement amount
3. View inline result card → Tap for detailed breakdown

### **Monetary Dispute - No Agreement:**
1. Calculations → Mediation Fee → Select year → "Monetary" → "No Agreement" → Select dispute type
2. Follow cable connector guides → Enter number of parties
3. View inline result card → Tap for detailed breakdown with SMM

### **Non-Monetary Dispute - With Agreement:**
1. Calculations → Mediation Fee → Select year → "Non-Monetary" → "Agreement" → Select dispute type
2. View inline result card (minimum fee of the dispute type) → Tap for details

### **Non-Monetary Dispute - No Agreement:**
1. Calculations → Mediation Fee → Select year → "Non-Monetary" → "No Agreement" → Select dispute type
2. Follow cable connector guides → Enter number of parties
3. View inline result card → Tap for detailed breakdown with SMM

### **Additional Features:**
- **Introduction**: A short three-step introduction to the mediation fee calculation on first launch; Skip or Start opens the mediation fee screen, and it can be watched again from Settings
- **Tab Bar Navigation**: Always accessible home, calculations, legislation, and settings
- **Cable Connector Guides**: Visual flow indicators on calculation screens
- **Native iOS Controls**: Natural iOS transitions and gestures

---

## 🧪 Development Setup

### **Requirements**
- macOS 26.0+ (a Mac with Apple M1 chip or later)
- Xcode 26.0+
- iPhone with iOS 26.0+
- Git

### **Installation Steps**

```bash
# Clone the repository
git clone https://github.com/ozcotech/Denklem-SwiftUI.git
cd Denklem-SwiftUI

# Open with Xcode
open Denklem/Denklem.xcodeproj

# Or from Xcode:
# File → Open → Select Denklem/Denklem.xcodeproj
```

### **Running**

1. Open project in Xcode
2. Select `Denklem` as target
3. Choose simulator or physical device (iOS 26.0+)
4. Run with Command + R

### **Build & Test**

```bash
# Run test suite
Command + U (in Xcode)

# Or from terminal (iOS 26+ simulator):
xcodebuild test -scheme Denklem -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -only-testing:DenklemTests
```

---

## 📸 Screenshots

Below are screenshots hosted in the separate screenshots repository: [Denklem Screenshots Repository](https://github.com/ozcotech/Denklem-SwiftUI-screenshots)

### Main Flow Screenshots

<table>
  <tr>
    <td align="center" width="25%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/start-screen.png" width="200" alt="Start Screen">
      <br><strong>Start Screen</strong>
    </td>
    <td align="center" width="25%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/calculations-screen.png" width="200" alt="Calculations Screen">
      <br><strong>Calculations Screen</strong>
    </td>
    <td align="center" width="25%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/dispute-type-screen-1.png" width="200" alt="Dispute Type 1">
      <br><strong>Dispute Type 1</strong>
    </td>
    <td align="center" width="25%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/dispute-type-screen-2.png" width="200" alt="Dispute Type 2">
      <br><strong>Dispute Type 2</strong>
    </td>
  </tr>
</table>

### Input & Results Screenshots

<table>
  <tr>
    <td align="center" width="50%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/result-screen.png" width="200" alt="Result Screen">
      <br><strong>Result Screen</strong>
    </td>
    <td align="center" width="50%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/result-screen-light.png" width="200" alt="Result Screen Light">
      <br><strong>Result Screen Light</strong>
    </td>
  </tr>
</table>

### Additional Calculators Screenshots

<table>
  <tr>
    <td align="center" width="33%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/attorney-fee-screen.png" width="200" alt="Attorney Fee">
      <br><strong>Attorney Fee</strong>
    </td>
    <td align="center" width="33%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/legislation-screen.png" width="200" alt="Legislation">
      <br><strong>Legislation</strong>
    </td>
    <td align="center" width="33%">
      <img src="https://raw.githubusercontent.com/ozcotech/Denklem-SwiftUI-screenshots/master/mix-theme/settings-screen.png" width="200" alt="Settings">
      <br><strong>Settings</strong>
    </td>
  </tr>
</table>

> Images hosted in the `Denklem-SwiftUI-screenshots` repository. Links point to raw images on GitHub.

---

## 📱 User Journey & Screens

### **1. StartScreen (Welcome Screen)**
Application entry point:
- **Introduction**: Opens once on first launch (and once after an update that brings a new introduction)
- **Mini Quiz**: Quick legal knowledge survey
- **Entry Button**: Direct navigation to calculations screen
- **Logo**: App branding

### **2. CalculationsScreen (Calculations)**
Central hub for all calculation types with categorized buttons:
- **General Calculation**:
  - 🧮 **Mediation Fee**: General mediation fee calculation
- **Special Calculations**:
  - 🏠 **Tenancy Disputes**: Eviction and rent determination
  - 👨‍⚖️ **Reinstatement**: Reinstatement dispute cases
  - 🏢 **Attorney Fee**: Power of attorney fee in mediation
  - 📋 **Serial Disputes**: Serial dispute cases
- **Other Calculations**:
  - 📝 **SMM Calculation**: Freelance receipt calculator
  - ⏰ **Time Calculation**: Mediation process durations

### **3. MediationFeeScreen (Unified Calculation)**
Single-screen mediation fee calculation with cable connector visual guides:
- **Year Selection**: Dropdown picker for the 2025/2026 tariffs (the active tariff year is selected by default)
- **Agreement Status**: Toggle buttons
- **Dispute Type**: Dropdown menu with 10 dispute types
- **Cable Connectors**: Visual circuit-board cables guiding users through the calculation flow
- **Input Fields**: Agreement amount (monetary agreement) or party count (no agreement); a non-monetary agreement needs only the dispute type
- **Inline Result Card**: Calculation results displayed directly on screen
- **Detailed View**: Tap result card to open full result sheet

### **4. ResultScreen (Result Screen)**
Comprehensive result display (as Sheet):
- **Main Fee**: Calculated mediation fee
- **Tax Information**: Withholding tax calculations when applicable
- **SMM Details**: Complete SMM breakdown for professional invoicing

### **5. Additional Screens**
- **TimeCalculationScreen**: Calculate mediation process durations
- **SmmCalculationScreen**: Detailed freelance receipt calculations
- **LegislationScreen**: Access current mediation legislation
- **SettingsScreen**: Language, theme, animated background, watch the introduction again, and about information

### **6. Tab Bar Navigation**
Tab bar accessible from any screen:
- 🏠 **Home**: Return to start screen
- 🧮 **Calculations**: Access all calculation types (general, special, and other calculators)
- 📚 **Legislation**: View legal legislation
- ⚙️ **Settings**: Language selection (Turkish ↔ English ↔ Swedish), theme preferences (Light/Dark), animated background toggle, introduction replay, and about information

---

## ✨ Why SwiftUI Version?

### 🎯 **Native Performance**
- **Faster**: 60% faster calculations compared to the React Native version
- **Low Memory Usage**: Average memory consumption below 50MB
- **Smooth Animations**: Consistent 60fps performance
- **Instant Launch**: App startup time under 2 seconds

### 🌟 **Modern iOS Features**
- **Liquid Glass Design**: Modern glass effects for iOS 26.0+
- **Native Components**: Fully SwiftUI and native iOS APIs
- **Future-Ready**: Optimized for iOS 26.0+
- **Offline-First**: Works completely offline

### 🎨 **Enhanced User Experience**
- **Trilingual Support**: Turkish, English, and Swedish (instant language switching)
- **Light/Dark Mode**: Automatic theme support
- **Liquid Glass UI**: Optional modern visual effects
- **Animated Background**: Optional animated sky background
- **Accessibility**: Full VoiceOver support

---

## 🚀 Key Features

### 💰 **Core Functionality - Fee Calculation**
- **Official Tariffs**: 2025 & 2026 mediation fee tariffs, 2025–2027 minimum attorney fee tariffs
- **Smart Calculation Engine**: Handles both monetary and non-monetary disputes
- **Dual Scenario Support**: Different calculations for agreement vs. non-agreement cases
- **Per-Screen Tariff Selection**: Each calculation screen has its own year picker (the tariff in force is selected by default, newest year first)
- **Tested Calculations**: Unit tests lock every calculation against the official tariff tables

### 📱 **User Experience**
- **Intuitive Step-by-Step Flow**: Guided process from start to finish
- **Cable Connector System**: Visual cable guides showing calculation flow paths
- **Native iOS Navigation**: Swipe gestures and native transitions
- **Persistent Tab Bar**: Quick access to home, calculations, legislation, and settings
- **Trilingual**: Complete Turkish, English, and Swedish localization
- **Modern Native Design**: Professional and user-friendly interface

### 🧮 **Additional Calculators**
- **Time Calculation**: Calculate mediation process durations
- **Freelance Receipt (SMM)**: Receipt calculations with tax deductions
- **Attorney Fee Calculation**: Power of attorney fee calculations in mediation process (2025, 2026 and 2027 attorney fee tariffs)
- **Reinstatement Disputes**: Calculations for reinstatement cases
- **Serial Disputes**: Special calculations for serial dispute cases
- **Tenancy Disputes**: Special calculations for eviction and rent determination disputes (attorney + mediation fees)
- **Comprehensive Results**: Detailed explanations with tax implications, shareable as a text file from every result screen

### 🔧 **Technical Features**
- **iOS 26.0+ Minimum**: Optimized for latest iOS features
- **Native SwiftUI**: Fully developed with Swift and SwiftUI
- **Offline Capability**: No internet required for calculations
- **Real-Time Updates**: Instant calculation results
- **Responsive Design**: Optimized for all iPhone screen sizes

### 🎨 **Design System**
- **Liquid Glass Theme**: Modern glass effect styles for iOS 26.0+
- **Theme Support**: Automatic Light and Dark mode switching
- **Consistent Components**: Standard UI components throughout the app
- **Customizable Colors**: Theme-based color system

---

## 🛠️ Tech Stack

### **Core Framework**
- **SwiftUI**: Modern declarative UI framework
- **Combine**: Reactive programming
- **iOS 26.0+**: Minimum supported version

### **Architecture**
- **MVVM Pattern**: Model-View-ViewModel architecture
- **Clean Architecture**: Layered architecture structure
- **Protocol-Oriented**: Protocol-based design

### **UI & Design**
- **Liquid Glass Theme**: Modern glass effect design (iOS 26+)
- **Custom Components**: Custom UI components
- **Theme Manager**: Dynamic theme management
- **Localization Manager**: Multi-language support

### **Data & Calculation**
- **Local Storage**: Lightweight data storage with UserDefaults
- **Pure Swift Calculations**: Calculation engines without dependencies
- **Validation Engine**: Input validation system

---

## 📅 Version Information

- **Current Version**: 2.6.6
- **Supported Years**: 2025 and 2026 mediation tariffs; 2025, 2026 and 2027 attorney fee tariffs
- **Platform**: iPhone, iOS 26.0+
- **Languages**: Turkish (TR), English (EN), and Swedish (SV)
- **Last Update**: December 2026
- **Based on**: Official mediation fee tariffs (2025, 2026) and minimum attorney fee tariffs (2025, 2026, 2027)

---

## 📂 Project Structure

```
Denklem/
├── DenklemApp.swift              # Application entry point
│
├── Models/
│   ├── Domain/                   # Business logic models (TariffYear, AttorneyFeeTariffYear, results)
│   ├── Data/                     # Tariff data (Tariff20xx, AttorneyFeeTariff20xx) and in-app legislation texts
│   └── Calculation/              # Calculation engines
│
├── Views/
│   ├── Screens/                  # Screen views and ViewModels
│   │   ├── StartScreen/
│   │   ├── Onboarding/           # Introduction (first launch, Settings)
│   │   ├── DisputeCategory/      # Calculations hub
│   │   ├── MediationFee/         # Unified mediation fee calculation
│   │   ├── ConsumerDispute/
│   │   ├── AttorneyFee/
│   │   ├── Reinstatement/
│   │   ├── SerialDisputes/
│   │   ├── TenancySpecial/
│   │   ├── TimeCalculation/
│   │   ├── SMMCalculation/
│   │   ├── Survey/
│   │   ├── About/                # Settings & about
│   │   └── Legislation/
│   └── Components/               # Reusable components (Common, Navigation)
│
├── Theme/                        # Theme system
│   ├── ThemeProtocol.swift
│   ├── LightTheme.swift
│   └── DarkTheme.swift
│
├── Localization/                 # Multi-language support
│   ├── LocalizationKeys.swift
│   └── LocalizationHelper.swift
│
├── Localizable.xcstrings          # String catalog (project root)
│
├── Constants/                    # Constants
│   ├── AppConstants.swift
│   ├── AttorneyFeeConstants.swift
│   ├── DisputeConstants.swift
│   ├── ReinstatementConstants.swift
│   ├── SerialDisputesConstants.swift
│   ├── TariffConstants.swift
│   ├── TenancyCalculationConstants.swift
│   └── ValidationConstants.swift
│
├── Managers/                     # Managers
│   ├── ThemeManager.swift
│   └── LocaleManager.swift
│
├── Extensions/                   # Extensions
│   ├── Foundation/               # Bundle localization
│   └── SwiftUI/                  # Theme environment & view modifiers
│
├── Utils/                        # AmountFormatter, ShareTextFile
├── Resources/Legal/              # Bundled legal documents
└── Assets.xcassets/

DenklemTests/                     # Unit tests
├── CalculationLockTests.swift    # Locks all calculations against the official tariff tables
├── DenklemTests.swift            # SMM math, when the introduction opens
└── ShareTextTests.swift          # Shared result texts and file names
```

---

## 🎨 Design Features

### **Liquid Glass Effect (iOS 26.0+)**
```swift
// Cards: native Liquid Glass, clear variant over the animated background
VStack { /* Content */ }
    .glassEffect(isAnimatedBackground ? .clear : .regular,
                 in: RoundedRectangle(cornerRadius: theme.cornerRadiusL))

// Buttons
Button("Calculate") { /* … */ }
    .buttonStyle(.glass(isAnimatedBackground ? .clear : .regular))
```

### **Theme System**
```swift
// Using theme
@Environment(\.theme) var theme

Text("Title")
    .font(theme.title)
    .foregroundStyle(theme.textPrimary)
    .padding(theme.spacingM)
```

### **Localization**
```swift
// Multi-language support
Text(LocalizationKeys.Home.welcome.localized)

// Dynamic language switching
LocaleManager.shared.setLanguage(.english)
```

---

## 🤝 Contributing

This project is currently managed by a single developer. Please contact for suggestions and feedback.

---

## 👤 Author

**Özkan Cömert**

- 🌐 Denklem: [https://denklem.org](https://denklem.org)

---

## 📄 License

The source code of this project is licensed under the [MIT License](LICENSE).

The MIT License covers the source code only. The name "Denklem", the app icon and all other icons, images and illustrations in this repository are not covered by it: all rights reserved. Please replace them if you publish your own version of the app.

---

## 🙏 Acknowledgments

- Apple - For SwiftUI framework and development tools
- iOS development community - For open source contributions
- GitHub - For hosting and collaboration platform

---

## 🔄 Version History

### v2.6.6 (December 2026) - New Calculations Screen
- 🧮 **Calculations Screen**: Mediation Fee as a large photo card with a glass button; the other calculations as buttons with colored icons in two groups; sizes adapt to every iPhone, from SE to Air, without scrolling
- ✨ **Mediation Fee Button**: Reacts to touch like the other Liquid Glass buttons
- ➡️ **Calculate Button**: A plain arrow instead of the tailed one
- 🌫️ **Navigation Bar**: Soft fade under the title on every screen when the content scrolls
- 👋 **Introduction**: Pictures updated for the new Calculations screen; faster second step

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

---

<div align="center">

**Made with ❤️ in Türkiye**

Developed to simplify mediation processes
</div>
