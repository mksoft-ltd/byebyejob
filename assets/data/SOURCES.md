# Statutory rate provenance — ByeByeJob

Every figure in `lib/core/constants/statutory_rates.dart` is listed here with
the primary source it was verified against and the date it took effect.

**Last verified: 2026-08-06** against the sources below.

Two things make this file load-bearing rather than decorative:

1. The app gives people numbers they may act on during a redundancy. A stale
   cap understates what someone is owed, and they have no way to tell.
2. `test/statutory_rates_test.dart` pins the headline figures and fails once
   the next uprating is due, so the suite — not a reviewer — is what notices.

## Review schedule

| Block | Uprated | Next review |
|---|---|---|
| UK statutory limits | Employment Rights (Increase of Limits) Order, each 6 April | **2027-04-06** |
| UK income tax / NI | Budget; currently frozen to April 2031 | 2027-04-06 |
| US federal tax | IRS revenue procedure, each autumn for the following year | **2027-01-01** |
| US Social Security wage base | SSA COLA announcement, each October | 2027-01-01 |
| Federal WARN Act | Statutory (29 U.S.C. §2101), unchanged since 1989 | Only on legislation |

---

## UK — statutory redundancy pay (2026/27)

Applies where the effective date of termination falls on or after **6 April 2026**.

| Figure | Value | Source |
|---|---|---|
| Week's pay cap | £751 | [SI 2026/310 Schedule](https://www.legislation.gov.uk/uksi/2026/310/schedule/made) — amends ERA 1996 s227(1) from £719. Corroborated by [GOV.UK](https://www.gov.uk/redundancy-your-rights/redundancy-pay) |
| Maximum statutory redundancy payment | £22,530 | [GOV.UK](https://www.gov.uk/redundancy-your-rights/redundancy-pay), [ACAS](https://www.acas.org.uk/your-rights-during-redundancy/redundancy-pay). Equals 20 × 1.5 × £751 |
| Maximum years of service counted | 20 | [GOV.UK](https://www.gov.uk/redundancy-your-rights/redundancy-pay) |
| Minimum qualifying service | 2 years | [ERA 1996 s155](https://www.legislation.gov.uk/ukpga/1996/18/section/155) — unamended |
| Age band multipliers | 0.5 / 1.0 / 1.5 weeks per year (under 22 / 22–40 / 41+) | [GOV.UK](https://www.gov.uk/redundancy-your-rights/redundancy-pay) |

Prior values for reference: £700 cap and £21,000 maximum (2024/25); £719 and
£21,570 (2025/26). The app shipped the 2024/25 pair until 2026-08-06.

## UK — statutory notice

| Figure | Value | Source |
|---|---|---|
| Employer's minimum notice | 1 week if employed 1 month–2 years, then 1 week per complete year, capped at 12 weeks | [ERA 1996 s86](https://www.gov.uk/redundancy-your-rights/notice-periods) — unchanged |

## UK — unfair dismissal awards (2026/27)

| Figure | Value | Source |
|---|---|---|
| Maximum basic award | £22,530 | [SI 2026/310](https://www.legislation.gov.uk/uksi/2026/310/schedule/made) |
| Maximum compensatory award | £123,543 (or 52 weeks' actual pay, whichever is lower) | [SI 2026/310](https://www.legislation.gov.uk/uksi/2026/310/schedule/made); 52-week alternative cap in [ERA 1996 s124(1ZA)](https://www.legislation.gov.uk/ukpga/1996/18/section/124) |
| Qualifying service for ordinary unfair dismissal | 2 years — **still**, as at 2026-08-06 | [ERA 2025 s25](https://www.legislation.gov.uk/ukpga/2025/36/section/25) |

### Known time bomb: 1 January 2027

Employment Rights Act 2025 s25 cuts the unfair-dismissal qualifying period from
two years to **six months** (the Lords amended it down from the day-one right
originally proposed) and removes the compensatory cap entirely. It commences
**1 January 2027**, and only where the effective date of termination falls on or
after that date — [SI 2026/559 reg 3](https://www.legislation.gov.uk/uksi/2026/559/regulation/3/made),
[reg 4](https://www.legislation.gov.uk/uksi/2026/559/regulation/4/made),
[ACAS](https://www.acas.org.uk/employment-rights-act-2025).

Only s25(5), a consequential-amendments power, came into force on 1 July 2026.
Some secondary commentary reports the whole section as commencing then; that is
wrong, and the SI text above is what was relied on.

`StatutoryRates.ukUnfairDismissalChangeDate` holds this date and the rates test
fails once it passes, so the change cannot arrive unnoticed.

**Note:** this does not touch redundancy pay. Its 2-year qualifying period
(ERA 1996 s155) is separate and unamended.

## UK — income tax, rest of UK (2026/27)

Scottish bands differ; the app models rUK only and says so.

| Figure | Value | Source |
|---|---|---|
| Personal allowance | £12,570 | [GOV.UK](https://www.gov.uk/income-tax-rates) |
| Basic rate | 20% to £50,270 | [GOV.UK](https://www.gov.uk/income-tax-rates) |
| Higher rate | 40% to £125,140 | [GOV.UK](https://www.gov.uk/income-tax-rates) |
| Additional rate | 45% above £125,140 | [GOV.UK](https://www.gov.uk/income-tax-rates) |
| Personal allowance taper | £1 per £2 above £100,000 | [GOV.UK](https://www.gov.uk/income-tax-rates) |

The threshold freeze was extended a further three years to **April 2031** at
Autumn Budget 2025, so these are unchanged from 2024/25 — the app's old values
were already correct here.

## UK — Class 1 employee National Insurance (2026/27)

| Figure | Value | Source |
|---|---|---|
| Primary threshold | £12,570/yr (£242/wk) | [GOV.UK employer rates 2026 to 2027](https://www.gov.uk/guidance/rates-and-thresholds-for-employers-2026-to-2027) |
| Upper earnings limit | £50,270/yr (£967/wk) | same |
| Main rate | 8% | same |
| Rate above UEL | 2% | same |

The GOV.UK NI landing page shows £129/week in a position that reads like the
primary threshold; that is the Lower Earnings Limit. The employer guidance page
above is the figure used.

## UK — tax on termination payments

| Figure | Value | Source |
|---|---|---|
| Tax-free threshold | £30,000 | [GOV.UK](https://www.gov.uk/redundancy-your-rights/tax-and-national-insurance) |

Not uprated since 1988 and not indexed. Notice pay (PENP/PILON) and holiday pay
are taxed in full and do not shelter under it — which is how the calculator
treats them.

---

## US — federal income tax (tax year 2026)

Source for all bracket and deduction figures:
[Rev. Proc. 2025-32](https://www.irs.gov/pub/irs-drop/rp-25-32.pdf), corroborated by the
[IRS newsroom release](https://www.irs.gov/newsroom/irs-releases-tax-inflation-adjustments-for-tax-year-2026-including-amendments-from-the-one-big-beautiful-bill).
Where the two overlap, the revenue procedure governs — the newsroom summary
omits the head-of-household schedule entirely.

Rates remain 10 / 12 / 22 / 24 / 32 / 35 / 37%. The One Big Beautiful Bill Act
§70101 made the TCJA rate tables permanent, so only the boundaries move.

| Filing status | Band tops (taxable income) |
|---|---|
| Single | $12,400 / $50,400 / $105,700 / $201,775 / $256,225 / $640,600 |
| Married filing jointly | $24,800 / $100,800 / $211,400 / $403,550 / $512,450 / $768,700 |
| Head of household | $17,700 / $67,450 / $105,700 / $201,750 / $256,200 / $640,600 |

Head of household previously reused the single schedule, which overstated tax
for every HOH filer — the 12% band runs to $67,450, not $50,400. Note the 32%
and 35% boundaries differ from single by $25; that is what the source says, not
a transcription slip.

| Standard deduction | Value |
|---|---|
| Single | $16,100 |
| Married filing jointly | $32,200 |
| Head of household | $24,150 |

## US — FICA (2026)

| Figure | Value | Source |
|---|---|---|
| Social Security wage base | $184,500 | [SSA 2026 COLA fact sheet](https://www.ssa.gov/news/en/cola/factsheets/2026.html), [IRS Topic 751](https://www.irs.gov/taxtopics/tc751) |
| Employee OASDI rate | 6.2% | [IRS Topic 751](https://www.irs.gov/taxtopics/tc751) |
| Medicare rate | 1.45%, no cap | [IRS Topic 751](https://www.irs.gov/taxtopics/tc751) |
| Additional Medicare Tax | 0.9% above $200,000 (single) | [IRS Q&A](https://www.irs.gov/businesses/small-businesses-self-employed/questions-and-answers-for-the-additional-medicare-tax) |

ssa.gov returns HTTP 403 to automated fetches; the wage base was confirmed via
IRS Topic 751, which was fetched directly and states $184,500 for 2026.

The $200,000 Additional Medicare threshold is statutory (IRC §3101(b)(2)) and
not indexed — unchanged since 2013.

## US — severance withholding

| Figure | Value | Source |
|---|---|---|
| Supplemental wage withholding rate | 22% flat (37% above $1m cumulative) | [Publication 15 (2026) §7](https://www.irs.gov/publications/p15) |

The calculator reports an estimated annual tax *liability*, computed with
bracket maths. Payroll withholds severance at the flat supplemental rate
instead, so the two will not agree. The US result notes say this rather than
letting the user find out from their payslip.

## US — federal WARN Act

Statutory since the Act took effect 4 February 1989; the counts and the notice
period are in 29 U.S.C. §2101 and have never been amended.

| Figure | Value | Source |
|---|---|---|
| Covered employer | 100+ employees | [DOL elaws](https://webapps.dol.gov/elaws/elg/layoffs.htm) |
| Plant closing | 50+ employment losses at a single site in 30 days | [DOL elaws](https://webapps.dol.gov/elaws/elg/layoffs.htm) |
| Mass layoff | 50–499 **and** at least 33% of the site's active workforce, **or** 500+ regardless of share | [DOL WARN glossary](https://webapps.dol.gov/elaws/eta/warn/glossaryall.asp) |
| Notice period | 60 calendar days | [DOL](https://www.dol.gov/agencies/eta/layoffs/warn) |

The 33% workforce-share test was missing from the app's check, which treated
any 50+ layoff at a 100+ employer as covered. Sixty people out of a thousand is
not a federal mass layoff.

Many states run a mini-WARN with lower thresholds and longer notice (New York:
90 days / 25 employees; California: 75 employees). A federal-only check
under-reports, and the app's WARN screens say so.

## US — severance is not federally mandated

> "There is no requirement in the Fair Labor Standards Act (FLSA) for severance
> pay. Severance pay is a matter of agreement between an employer and an
> employee (or the employee's representative)."

[dol.gov](https://www.dol.gov/general/topic/wages/severancepay)

---

## How to refresh

1. Re-verify each figure against the source column above.
2. Update `lib/core/constants/statutory_rates.dart`.
3. Update this file: the values, the **Last verified** date, and the prior-value
   notes.
4. Move `ukRatesReviewDue` / `usRatesReviewDue` forward one cycle.
5. Update the pinned expectations in `test/statutory_rates_test.dart`.
6. `flutter test` — the suite fails on any figure that moved but was not pinned.
