# DENKLEM - Screen Flow

## Application Flow Overview
DENKLEM uses a tab-based navigation structure with calculation flows branching from the Home tab. Each feature uses NavigationStack with `.navigationDestination` for push navigation and `.sheet` for modal presentations.

## Tab Bar Navigation
```
[Home]  [Time]  [Legislation]  [Settings]
```
- **Home (DisputeCategoryView)**: Six small buttons and, right above the tab bar, the mediation fee as the main button; the app always opens here
- **Time (TimeCalculationView)**: End dates of a mediation. The screen stays alive in its tab: a start date that was "today" moves along to the new day
- **Legislation**: Legal documents viewer
- **Settings**: Language (TR/EN/SV), appearance, animated background, introduction, about

---

## Calculation Flows

Every calculation screen works the same way:
```
Home (DisputeCategoryView)
  └─ [Calculation] ──push──→ Form
                              ├─ Year menu in the navigation bar (where a tariff applies)
                              ├─ One card with all questions; missing answers are marked in orange
                              ├─ [Calculate]
                              └─ Fee card below ──tap──→ Details (.sheet; can be shared, except SMM and Time)
```
Once a fee is on the screen, a tapped answer updates it at once; typing hides it until Calculate is tapped again.

| Button on the home screen | Form | Details |
|---|---|---|
| Mediation Fee | `MediationFeeView` | `MediationFeeResultSheet` (receipt) |
| Tenancy | `TenancySelectionView` | `TenancyAttorneyFeeResultSheet`, `TenancyMediationFeeResultSheet` |
| Attorney Fee | `AttorneyFeeView` | `AttorneyFeeResultSheet` |
| Reinstatement | `ReinstatementView` | `ReinstatementResultSheet` |
| Serial Disputes | `SerialDisputesView` | `SerialDisputesResultSheet` |
| Consumer Dispute | `ConsumerDisputeView` | `ConsumerDisputeResultSheet` → `ConsumerDisputeOpinionSheet` |
| SMM Calculation | `SMMCalculationView` | `SMMResultSheet` (receipts) |

Time Calculation works without a Calculate button: `TimeCalculationView` shows the end dates at once, a tap on a card opens `TimeLimitSheet`.

The files are in `Views/Screens/<screen>/`, the shared parts of the forms in `Views/Components/Form/`.

---

## Introduction
```
First launch, or Settings → "Watch the introduction again"
  └─ OnboardingView (.fullScreenCover, three steps)
      └─ [Skip] or [Start] ──→ Home, with MediationFeeView opened
```

---

**Screen Flow Version:** 3.1
**Last Updated:** December 2026
**Navigation Pattern:** NavigationStack with .navigationDestination + .sheet modals
