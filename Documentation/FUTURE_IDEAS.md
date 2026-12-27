# DENKLEM - Ideas for Later

Calculations the app does not have yet, found by comparing it with the mediation tariff, the attorney tariff and the laws
(December 2026). Nothing here is decided. The amounts are examples of the 2026 tariffs, unless another year is named.
What the app calculates today is in [CALCULATION_RULES.md](CALCULATION_RULES.md).

**One rule for all of them:** the Mediation Fee screen stays as short as it is. Most users have one mediator and a meeting of
less than two hours; they should not have to read or tap anything more. These ideas belong on a screen of their own.

## 1. Length of the meeting

The First Part of the mediation tariff is a fee **per hour**. The app never asks for the hours: without an agreement it always
calculates two. That is right for most meetings, but not for these:

| Case | App today | By the hour |
|---|---|---|
| Mandatory mediation, no agreement, worker–employer, 2 parties, 3 hours | 4.520 TL (2 hours) | 6.780 TL: the Ministry pays 4.520, the parties 2.260 |
| Voluntary mediation, no agreement, commercial, 2 parties, 3 hours | 6.000 TL (2 hours) | 9.000 TL, all paid by the parties |
| Non-monetary dispute, **agreement**, neighbours, 2 parties, 5 hours | 9.000 TL (minimum) | 11.700 TL |

- **Legal basis:** Mediation Tariff Art. 7/1, 7/3 and First Part ("Bir saati; …"); Law 6325 Art. 18/A-13 and Law 7036
  Art. 3/14 for the time above two hours.
- **Third case:** Art. 7/7 (and 7/6) is a lower limit, so the hourly fee applies as soon as it is higher. Depending on the
  dispute type and the number of parties this happens after about 3,3 to 5,6 hours.
- **Open point:** the third case is our reading of the tariff. No official opinion was found that says it in so many words, and
  Law 6325 Art. 18/A-12 names only the Second Part for an agreement. Such cases are rare in practice. Check again before
  building it.
- **Questions on the screen:** mandatory or voluntary, dispute type, number of parties, hours. The result shows who pays what.
- **Name:** something that says what it does, for example "Süreyi Aşan Görüşme".

## 2. More than one mediator

The Second Part of the tariff has its own rates for more than one mediator (first bracket 9 % instead of 6 %). The app shows
them in the tariff text but does not calculate with them.

- **Legal basis:** Mediation Tariff Art. 3/2 (First Part: each mediator gets the full fee) and 3/3 (Second Part: the higher rate,
  divided equally among the mediators).
- **Example:** agreement on 500.000 TL: 30.000 TL with one mediator, 45.000 TL with two, 22.500 TL for each.
- **Why it is not on the Mediation Fee screen:** it is rare, and a question more would disturb everybody else. If it is ever
  built, then together with idea 1 on one screen.

## 3. Time limits of a reinstatement case

Fits on the Time Calculation screen, next to the end dates of the mediation.

- **Rule:** one month from the notice of termination to apply to a mediator, two weeks from the final report to file a lawsuit
  (Law 4857 Art. 20/1).
- **Example:** final report on 25 January 2027, last day for the lawsuit 8 February 2027.
- **Open point:** what happens when the last day is a weekend or a public holiday has to be clear first, because a missed limit
  can cost the right itself.

## 4. Setting off the attorney fee (low priority)

No agreement, and the same attorney files the lawsuit: the fee paid for the mediation is deducted from the fee of the lawsuit.

- **Legal basis:** Attorney Tariff Art. 16/2-ç.
- **Example, 2027:** Civil Court of Peace 40.000 − 10.000 = 30.000 TL.

## Considered and not recommended

- **Severance and notice pay:** not a subject of this app, and the ceiling changes twice a year.
- **Court fees and stamp duty of the agreement:** other laws, with new amounts every year.
