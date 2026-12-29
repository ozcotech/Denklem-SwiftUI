# DENKLEM - Calculation Rules

What each calculation does, which law or tariff article it follows, and which decisions were made where the law leaves
room. The code is the reference: `Denklem/Denklem/Models/Calculation/` (engines) and `Models/Data/` (values of each year).
The amounts and article numbers below are those of 2026; what is different from 2027 on has [its own section](#mediation-tariff-2027).
The tariff texts are in this folder (`20xx_ARABULUCULUK_…`, `20xx_AVUKATLIK_…`).

The app is for information. It does not replace legal advice.

## Which year applies

- **Mediation fee:** the tariff in force on the day the mediation **ended** (Mediation Tariff Art. 10, in 2027 Art. 7/1). A mediation tariff
  is valid for a calendar year (`TariffYear`).
- **Attorney fee:** its own list of years (`AttorneyFeeTariffYear`), because a new attorney tariff is in force from the day it
  is published: 2025 from 3 Oct 2024, 2026 from 4 Nov 2025, 2027 from 3 Nov 2026. The Tenancy screen uses this list for the
  attorney fee and the mediation years for the mediation fee.

## Mediation fee

`TariffCalculator`, values in `Tariff20xx.swift`

| Case | Rule | Article (Mediation Tariff) |
|---|---|---|
| Monetary, agreement | Progressive rates of the Second Part on the agreed amount, but at least the minimum fee | 7/2, 7/6, 7/7 |
| Non-monetary, agreement | The minimum fee of the dispute type | 7/6, 7/7 |
| No agreement (both) | Hourly fee of the First Part for the number of parties × 2 hours | 7/1, 7/3 |

- **Minimum fee:** commercial disputes and partition of co-ownership 13.000 TL (Art. 7/6), all others 9.000 TL (Art. 7/7).
- **Parties:** with an agreement their number does not change the fee. Without one it does: 2, 3–5, 6–10, 11 or more. For two
  parties the hourly fee of the tariff is per party, from three parties on it is one amount for all.
- **Two hours:** without an agreement the app always calculates two hours. In mandatory mediation the Ministry of Justice pays
  them; the time above two hours is paid by the parties (Law 6325 Art. 18/A-13, Law 7036 Art. 3/14). The app says so in the details.

- **When the Ministry pays:** it withholds the stamp duty, 9.48 per thousand of the amount to be collected (Stamp Duty Law No. 488,
  table (1), IV/1-a). The details show it below the receipt, in the same way for all years.
  Example 2026, worker–employer, 2 parties: fee 4.520, to be collected 3.766,67, stamp duty 35,71, paid into the account 3.730,96 TL.

## Reinstatement

`ReinstatementCalculator` · Law 7036 Art. 3/13, Law 4857 Art. 20 and 21/7

- **Agreement:** the agreed amount is the sum of the compensation for not reinstating, the wage for the idle period and other
  rights. On this sum the fee is calculated like a monetary agreement.
  Example: 100.000 + 50.000 + 10.000 = 160.000 TL → 9.600 TL.
- **No agreement:** like the mediation fee of a worker–employer dispute.

## Tenancy (eviction, determination of the rent)

`TenancyCalculator`

| | Eviction | Determination of the rent | Minimum | Article |
|---|---|---|---|---|
| Mediation fee | on **half** of one year's rent | on the full yearly difference | 9.000 TL | Mediation Tariff 7/5, 7/7 |
| Attorney fee | on the full rent of one year | on the full yearly difference | fee of the Civil Court of Peace, for **each** claim | Attorney Tariff 9/1 |

**Both claims, attorney fee:** each claim is calculated separately. The app shows the two fees.

**Both claims, mediation fee:** there are two views, therefore the app shows both results when they differ. The mediator chooses,
the app does not say which one is right.

- **Amounts added up:** both claims arise from the same tenancy, so the amounts are added first. The rates and the minimum fee
  apply once. Source: Abdülhamit Yılmaz, "2024 Yılı Arabuluculuk Asgari Ücret Tarifesinin Beraberinde Getirdiği Yeniliklerin
  Değerlendirilmesi", İnönü Üniversitesi Hukuk Fakültesi Dergisi 15(1), 2024, p. 112
  ([doi.org/10.21492/inuhfd.1432170](https://doi.org/10.21492/inuhfd.1432170)), included in the app.
- **Each claim separately:** two claims are two disputes. The rates and the minimum fee apply to each one, then the fees are
  added. Basis: Mediation Tariff Art. 6/1, "her bir uyuşmazlık için ayrı ücrete hak kazanılır".

Examples, 2026:

| Yearly rent | Yearly difference | Added up | Each claim separately |
|---|---|---|---|
| 500.000 | 50.000 | 6 % of 300.000 = 18.000 | 15.000 + 9.000 (minimum) = 24.000 |
| 600.000 | 600.000 | 51.000 | 18.000 + 36.000 = 54.000 |
| 600.000 | 200.000 | 30.000 | 18.000 + 12.000 = 30.000, only one result is shown |

Until version 2.6.5 the app applied the rates to each claim and the minimum fee to the total.

## Serial disputes

`SerialDisputesCalculator` · Mediation Tariff Art. 7/4

Number of files × fee per file: commercial 7.500 TL, others 6.000 TL. The article applies with an agreement, when one party is
the same and at least ten disputes were filed within one month.

## Consumer disputes

`ConsumerDisputeViewModel.compute` · Law 6502 Art. 73/A-3, Law 6325 Art. 18/A-12

First the mediation fee of a monetary agreement, then the question who pays it. The law says:

> (3) Arabuluculuk faaliyeti sonunda taraflara ulaşılamaması, taraflar katılmadığı için görüşme yapılamaması veya tarafların
> anlaşmaları ya da anlaşamamaları hâlinde tüketicinin ödemesi gereken arabuluculuk ücreti, Adalet Bakanlığı bütçesinden
> karşılanır. Ancak belirtilen hâllerde arabuluculuk ücreti, Arabuluculuk Asgari Ücret Tarifesinin eki Arabuluculuk Ücret
> Tarifesinin Birinci Kısmına göre iki saatlik ücret tutarını geçemez.

**The part of the Ministry** is the consumer's part of the fee of two hours: the hourly fee per party × 2 hours (2026: 2.000 TL). It does not grow with the number of
consumers: the article protects the consumer side, not each person.

**Two readings** of the article are in use, therefore the app shows both when the consumer pays:

- **Full fee, narrow reading** (interpretation B): the two-hour limit only caps what the Ministry pays. The consumer owes the
  rest, the mediator gets the full fee. Source: opinion of the Ministry of 22.09.2023, included in the app: the consumer may
  freely agree to pay the fee (Law 6325 Art. 7/2).
- **Partial fee, broad reading** (interpretation A): the consumer's own share is covered completely. The consumer pays at most the
  share of the seller, the mediator may get less than the full fee.

Example: agreement 14.000 TL, fee 9.000 TL (minimum), Ministry 2.000 TL:

| Who pays | Reading | Consumer | Seller | Ministry | Mediator gets |
|---|---|---|---|---|---|
| Consumer | narrow | 7.000 | 0 | 2.000 | 9.000 |
| Consumer | broad | 4.500 | 0 | 2.000 | 6.500 |
| Equal shares | broad | 0 | 4.500 | 2.000 | 6.500 |
| Seller | both | 0 | 9.000 | 0 | 9.000 |

**Decisions:**
- Equal shares: the app shows the broad reading only.
- The seller pays everything: the Ministry pays nothing, because there is no "fee the consumer has to pay".
- No agreement: not on this screen, the mediation fee screen already answers it.

**Number of parties:** the fee of an agreement does not depend on it, and the part of the Ministry is the one for two parties.
The app asks for the number in every year (not when the seller pays everything) and changes no amount with it. From the third party
on a note says what may be added to the part of the Ministry according to the tariff, and sends the reader to the authority:

| Parties | 2025: half of two hours | may be added | 2026: half of two hours | may be added | 2027: may be added |
|---|---|---|---|---|---|
| 2 | 1.570 | - | 2.000 | - | - |
| 3-5 | 1.650 | 80 | 2.200 | 200 | 300 for each party beyond two |
| 6-10 | 1.750 | 180 | 2.300 | 300 | 300 for each party beyond two |
| 11 or more | 1.850 | 280 | 2.400 | 400 | 300 for each party beyond two, at most 3.000 |

## Mediation tariff 2027

`Tariff2027.swift` · Official Gazette of 29 December 2026, No. 33475, in force from 1 January 2027

The calculations above stay the same, with these differences. The years 2025 and 2026 are not affected.

| | 2026 | 2027 | Article (2027) |
|---|---|---|---|
| Dispute type | changes the fee | does not change the fee, the app does not ask for it | |
| First two hours | hourly fee for the number of parties × 2 | 6.000 TL in total | First Part, 1 |
| More than two parties, no agreement | one of four steps | 300 TL for each additional party that was reached, at most ten | 5/5 |
| Minimum fee with an agreement | 9.000 or 13.000 TL | 12.000 TL: twice the first two hours | 6/1 |
| Agreed amount below the minimum fee | the minimum fee | 9.000 TL: the first two hours plus fifty percent | 6/3 |
| Serial disputes, per file | 6.000 or 7.500 TL | 9.000 TL | 6/2 |
| Tenancy, basis of the fee | half of one year's rent, yearly difference | the same | 5/4 |
| Separate fee for each dispute | 6/1 | the same | 4/4 |

Examples:

| Case | Fee |
|---|---|
| Agreement 5.000 TL | 9.000 (Art. 6/3) |
| Agreement 12.000 TL | 12.000 (minimum) |
| Agreement 500.000 TL | 7 % = 35.000 |
| Agreement 1.000.000 TL | 56.000 + 13.000 = 69.000 |
| No agreement, 2 parties | 6.000 |
| No agreement, 5 parties | 6.000 + 3 × 300 = 6.900 |
| No agreement, 12 parties or more | 6.000 + 10 × 300 = 9.000 |

**Tenancy, Art. 6/3:** the amount compared with the minimum fee is the basis of the calculation, for example half of one year's
rent.

**Further hours:** the tariff has 2.000 TL for each hour after the first two. The app calculates two hours, as in the other years,
and names this amount in the details.

**Consumer disputes (Law 6502 Art. 73/A-3):** for the share of the consumer the Ministry pays 3.000 TL. The amount follows the
method used in practice in 2026, half of the fee of two hours (6.000 / 2). The app says so in the details, and that it will be
updated once the practice for 2027 is known. When the seller pays everything the Ministry pays nothing.

The part of the Ministry is the same for every number of parties, as in the other years. From the third party on a note names
the amount of the tariff for the additional parties (300 TL each, at most ten), see "Number of parties" under "Consumer disputes".

**One reached party:** the tariff counts the parties that were reached, so the app accepts 1 without an agreement. The fee is the
one for two parties, 6.000 TL.

| Agreement | Fee | Who pays | Reading | Consumer | Seller | Ministry | Mediator gets |
|---|---|---|---|---|---|---|---|
| 5.000 | 9.000 | Equal shares | broad | 0 | 4.500 | 3.000 | 7.500 |
| 500.000 | 35.000 | Equal shares | broad | 0 | 17.500 | 3.000 | 20.500 |
| 500.000 | 35.000 | Consumer | narrow | 32.000 | 0 | 3.000 | 35.000 |
| 500.000 | 35.000 | Consumer | broad | 17.500 | 0 | 3.000 | 20.500 |

## Attorney fee

`AttorneyFeeCalculator`, values in `AttorneyFeeConstants.swift` · Attorney Tariff Art. 16/2 (mandatory mediation)

| Case | Rule | Article |
|---|---|---|
| Monetary, agreement | Rates of the Third Part × 1,25 | 16/2-a |
| … below the threshold (2026: 50.000 TL) | Fixed fee × 1,25 (10.000 TL) | 16/2-a |
| Non-monetary, agreement | Fixed fee of the competent court × 1,25 | 16/2-b |
| No agreement | Fixed fee (8.000 TL) | 16/2-c |

In monetary disputes the fee can never be higher than the claim. Setting off the fixed fee against a later lawsuit
(Art. 16/2-ç) is not part of the app.

## Freelance receipt (SMM)

`SMMCalculator` · VAT 20 %, withholding tax 20 % (`TariffConstants`)

Always two receipts: for a **real person** there is no withholding tax, a **legal person** withholds it. The user says whether
the amount already contains VAT and withholding tax. In the details of the mediation fee without an agreement the receipt is for
the Ministry, a legal person, and the fee of the tariff contains both.

## End dates

`TimeCalculator` · weeks from the day the mediator was appointed

| Dispute | Weeks + extension | Law |
|---|---|---|
| Worker–employer | 3 + 1 | 7036 Art. 3/10 |
| Commercial | 6 + 2 | 6102 Art. 5/A-2 |
| Consumer, tenancy, partition of co-ownership, condominium, neighbours | 3 + 1 | 6325 Art. 18/A-9 |
| Agricultural production contracts | 2 + 1 | 5488 Art. 13/2-e |

## How it is protected

`DenklemTests/CalculationLockTests.swift` holds the values of the official tariffs, not values copied from the code. The
`*FormLockTests.swift` files lock what each screen shows. A change in the design must never change one of these numbers.
