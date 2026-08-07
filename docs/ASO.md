# ByeByeJob — ASO & growth plan

Stage 5a output (growth-monetization). `release-manager` consumes this file plus
`docs/MONETIZATION.md` and writes the result into `ios/fastlane/metadata/` and
`android/fastlane/metadata/android/`.

Everything here obeys the copy rules already fixed by
`store_assets/screenshot_specs.md` §3 and `store_assets/BRAND.md`. They are
restated as a checklist in §7 because **the metadata currently live on both
stores breaks four of them**, and the update has to replace it rather than
extend it.

---

## 0. Read this first — the pipeline's model of the store records is wrong

Two facts turned up in the live pulls for this stage that contradict
`PIPELINE.md` stage 0 and change what stages 5, 6 and 7 are doing. Neither is a
judgement call; both are from the stores' own APIs on 2026-08-06.

### ByeByeJob is already live on the **App Store**, not just Play

`PIPELINE.md` stage 0 says *"Apple has no app record yet (blocked on founder
2FA), so iOS is a genuine first release."* That is not the case.

| Field | Live value |
|---|---|
| App Store ID | **6757801661** |
| Bundle ID | `com.froggyeye.byebyejob` |
| Seller | Froggy Eye Ltd |
| Released | **2026-01-15**, version **1.0**, never updated |
| Price | **£3.99 / $3.99 — a paid app** |
| Primary category | **Utilities** (secondary: Business) |
| Age rating | 4+ |
| Minimum iOS | 13.0 |
| Screenshots on file | 9 iPhone, **6 iPad** |
| Ratings | 0, both storefronts |
| Localizations | EN only |

Source: `https://itunes.apple.com/lookup?id=6757801661`, and
`https://apps.apple.com/gb/app/byebyejob/id6757801661`.

Consequences:

1. **iOS is an update, not a first release.** There is nothing to create. The
   ASC record exists, the bundle is attached to it, and the founder-2FA blocker
   applies to *signing in*, not to the record's existence.
2. **The app-name availability question is closed.** "ByeByeJob" on the App
   Store is ours. The fallback names `PIPELINE.md` asked stage 5 to record are
   not needed — recorded in §2.4 anyway, for the single case where Apple
   rejects a *changed* name.
3. **iPad is already in the live device family** — six iPad screenshots are on
   file, and `supportedDevices` lists iPad hardware.
   `store_assets/screenshot_specs.md` §2 says "No iPad set … stage 6 decides".
   Stage 6 is now deciding whether to **remove** a device family the live app
   already advertises, not whether to add one. See §7.

### Both stores currently sell the app **paid**, not free

| Store | Live price | Verified |
|---|---|---|
| App Store (GB / US) | **£3.99 / $3.99** | iTunes lookup, `formattedPrice` |
| Google Play (GB / US) | **£3.59 / $3.99** | JSON-LD `offers.price` on the listing page, and a **"Buy"** button in the rendered page |

Play also reports **no in-app products and no ads** on the live listing, which
matches stage 0's finding that the live binary has no billing permission.

The model this pipeline is shipping — free app, £4.99 Pro unlock — is therefore
a **paid-to-free conversion on both stores**, and the two stores treat that
asymmetrically:

- **Apple:** price is a freely editable field. Paid → free → paid is fine.
- **Google Play:** *"You can change your app from paid to free. Once your app
  has been offered for free, the app can't be changed to paid."*
  ([Play Console Help — Set up your app's prices](https://support.google.com/googleplay/android-developer/answer/6334373))
  **This is a one-way door.** It is the right door to walk through (§ and
  `docs/MONETIZATION.md` §3), but stage 7 should know it is irreversible before
  clicking it, and there are **0 installs**, so no existing purchaser is
  harmed.

---

## 1. The competitive picture (live data, 2026-08-06)

Pulled from the iTunes Search API on the `gb` and `us` storefronts and from
Play search on `gl=GB` and `gl=US`. Not from listicles.

### The App Store shelf is close to empty, and that is the headline

Query the `gb` storefront for the bare term **`redundancy`** and Apple returns:

1. UK Redundancy Pay Pro
2. UK Redundancy Calculator
3. *Identitree Starter Kit*
4. *TSEmpLaw*
5. ***Supra Cleaner: CleanUp Storage***
6. ***My Idle City*** (a game)

Apple exhausts the relevant inventory at position two and starts serving
storage cleaners — "redundancy" in the computing sense — and then an idle game.
The same query on `us` gets to junk by position two. `warn act` returns **two
apps on GB and two on US**, neither about the WARN Act on GB.

That is not a competitive category. That is an unclaimed one.

### Every app in this niche, both stores

| App | Store | Category | Price | Traction |
|---|---|---|---|---|
| **UK Redundancy Calculator** (matthew weightman / GoodTimesApp) | App Store GB + Play | Finance (both) | **£8.99 iOS / £8.49 Play, paid upfront** | 0 ratings iOS, **1+ installs** Play |
| **UK Redundancy Pay Pro** (Ivan Boban) | App Store GB + US | Finance | Free + "Premium" IAP | **0 ratings** |
| **Settle** (yassine hammouti) | App Store GB + US | Business | Free | **0 ratings** |
| **Severance Pay Calculator** (Anvix Labs) | Play GB + US | Finance | **Free, contains ads** | **10+ installs** |
| **LayoffReset** (John Dykheng) | App Store GB + US | Productivity | £4.99 / $4.99 paid upfront | 0 ratings |
| **ByeByeJob** (us) | App Store + Play, both | Utilities (iOS) / Business (Play) | £3.99 paid / £3.59 paid | **0 ratings, 0+ installs** |

**Nobody in this niche has a single rating on either store.** The most
successful app in the category has ten Play installs. Compare the sibling apps:
Passport Photo Studio launched against incumbents with 12,000+ ratings; Sleepy
Clock against a leader with 87. Here the leader has **none**.

Two readings of that, and both are true:

- **The shelf is free.** Ranking #1 for "redundancy calculator" on either store
  requires beating an app with one install. This is the cheapest #1 in the
  portfolio.
- **Nobody has proven the demand.** Zero traction across six apps is also
  consistent with "people facing redundancy google it, they do not go to an app
  store." That is the honest risk and §5 treats it as the central one.

The evidence that the demand is real sits one shelf over: **UK Salary
Calculator 2026/27** (Rhys Lewis) has **1,606 ratings at 4.8** and *UK Salary
Calculator 2024-2025* (James Still) has **3,116 at 4.8** — both free, both
Finance. UK consumers demonstrably do install personal-tax calculators from the
App Store in numbers. Redundancy is a lower-frequency, far higher-intent
instance of the same behaviour.

### Why our own listing gets nothing today

Ours does not appear in the top 14 Play results for *any* of `redundancy
calculator`, `redundancy pay`, `severance calculator`, `severance pay` or
`settlement agreement`, on either `gl=GB` or `gl=US`. Three reasons, all
fixable this release, in order of size:

1. **The Play title is the single word "ByeByeJob".** Nine of thirty characters
   used, and not one of them is a term anybody types. Play weights the title
   heavily; ours carries no query. This is the largest ASO defect in the
   portfolio right now and §2 is mostly about fixing it.
2. **The iOS primary category is Utilities.** Utilities is where the generic
   calculators live — it is one of the most crowded shelves on the store, and
   it is not where a person looking for redundancy pay browses. Every real
   rival and both adjacent successes are in **Finance**.
3. **It is a paid app.** No free tier means no discovery surface at all, in a
   category where the buyer has just lost their income and is being asked to
   spend before they know whether the app helps.

### The rival that sells the claim BRAND.md forbids

**Settle** (App Store, both storefronts), verbatim from its own listing:

> *"In 30 seconds, you'll know exactly what the law guarantees you — before
> anyone tells you what they* want *to give you. Because there's a difference.
> And it's usually thousands."* … *"Covers 190 countries with precise,
> legally-referenced formulas"*

That is the Passport Photo Studio and Sleepy Clock pattern for a third time: the
category's most confident listing sells exactly the promise the house brand has
banned itself from making. Here it is worse than usual, because in the **US
version of that same listing** the claim is not merely bold, it is false —
there is no federal statutory severance for a formula to compute, which our own
app says out loud at `lib/features/offer_comparison/screens/comparison_screen.dart:286`
("The US has no statutory severance minimum").

The answer is the same as it was twice before: **do not compete on the claim,
compete on being the one that doesn't make it.** Our hook is provenance — every
figure carries the GOV.UK, ACAS, DOL or IRS page it came from and the date it
took effect (`assets/data/SOURCES.md`). Stage 2 already wrote the line for it:
**"Not our numbers. The law's."** Against a rival claiming 190 countries from a
19 MB binary, "two countries, sourced, and we tell you where Scotland isn't
modelled" is the more credible product and the honest one.

### The one rival that is genuinely well positioned

**UK Redundancy Calculator** (GoodTimesApp) shipped on **2026-07-29 — eight
days ago** — into Finance on both stores, with a title that is exactly the
query. Its listing promises statutory pay, notice including PILON, holiday pay,
the weekly cap, the £30,000 threshold and **branded PDF summaries**. That is
close to our free tier plus one of our Pro gates.

It is also **£8.99 upfront with no free tier**, and it is the reason the
free-calculator decision in `docs/PRODUCT_SPEC.md` is worth defending rather
than revisiting: against a paid-upfront rival at nearly double our unlock
price, a free full calculator wins install volume by a wide margin, because
the purchase anxiety in this category is "I have just lost my income and I do
not know if this app works". **Never gate the calculator.**

### Brand and third-party terms: what must stay out of indexed fields

| Term | What it is | Where it may appear |
|---|---|---|
| **GOV.UK**, **ACAS**, **IRS**, **DOL** | UK/US government and statutory bodies | Description body only, as sourcing. **Never** in app name, subtitle or keyword field |
| **Settle**, **Hatch**-style rival names | Competitors' marks | Nowhere in store metadata |
| **Employment Rights Act**, **WARN Act** | Statute names, not marks | Fine anywhere — a statute name cannot be trademarked and we genuinely model both |

The government-body rule is the one that is easy to get wrong, because
"Every figure links to GOV.UK" is a lovely subtitle. A government mark in an
*indexed* field reads as an affiliation claim and is a review risk that costs a
full cycle; the same sentence in the description body is plainly a sourcing
statement. `acas` as a keyword is worthless anyway — the query returns card
games and a HomeKit controller on both storefronts.

---

## 2. Titles, subtitles and keywords

### 2.0 The en-GB / en-US split is real here, and there is live precedent

Stage 5's sibling apps split en-GB and en-US metadata for spelling and idiom.
For ByeByeJob the two locales are **different products described by different
words**, because they are different legal regimes:

| | UK | US |
|---|---|---|
| Is there a statutory floor? | **Yes** — a formula (age bands, £751 week cap, 20-year service cap) | **No.** None, federally |
| So the headline promise is… | "here is the legal minimum, check your offer against it" | "here is what the offer is worth after tax, and whether WARN applied" |
| The word people type | **redundancy** | **severance**, **layoff** |
| What "redundancy" means to them | the thing that happened to them | duplication, as in disk redundancy |

That last row is not a joke — it is why Play returns *Supra Cleaner: CleanUp
Storage* for `redundancy` on `gl=US`. Shipping one set of metadata to both
markets means either wasting the US fields on a word Americans read as a
computing term, or wasting the UK fields on a word that describes something UK
law does not provide.

**Live precedent that per-locale App Store names render correctly:** the rival
*Settle* ships as **"Settle: Employee Benefit"** on the GB storefront and
**"Settle: Severance Calculator"** on US — same `trackId` 6759852296, same
build, two names. Play supports the same thing as two store listings (en-GB and
en-US) under one release.

### 2.1 Google Play titles (30 characters)

| Locale | Title | Len |
|---|---|---|
| **en-GB** | `ByeByeJob: Redundancy Pay UK` | 28 |
| **en-US** | `ByeByeJob: Severance Pay & Tax` | 30 |

Reasoning:

- The brand keeps ten characters and the query gets the other eighteen. With
  **0 installs there is no recognition to protect**, so the only thing
  "ByeByeJob" buys is Play-policy safety — Google's metadata policy penalises
  titles that read as keyword strings, and a real brand token in front of a
  descriptive clause is the standard, uncontroversial shape.
- **`UK` earns its two characters** on en-GB. It disambiguates "redundancy"
  from the computing sense, and it matches how both rivals title themselves
  ("UK Redundancy Calculator", "UK Redundancy Pay Pro") — that is the shape
  Play has learned to associate with the query.
- **`Tax` is the en-US differentiator and it is honest.** No rival computes US
  federal tax and FICA on a severance offer; we do, including the note that
  employers withhold at the flat 22% supplemental rate so the estimate will not
  match a payslip. Leading the US title with a *tax* promise rather than an
  *entitlement* promise is the honest framing and the defensible one.
- `calculator` is deliberately **not** in either title — it does not fit, and
  Play indexes the short and long descriptions too, so it is recoverable at
  lower weight from there (§4). `redundancy pay` and `severance pay` are the
  phrases worth title weight.
- **en-US is exactly 30.** If Play's counter disagrees, the fallback is
  `ByeByeJob: Severance Pay Tax` (28), which loses only the ampersand.

**The more aggressive option, rejected but recorded:** dropping the brand for
`Redundancy Pay Calculator UK` (28) would put *calculator* at title weight and
is very likely to rank better. It is rejected because Play's own guidance
disfavours purely descriptive titles with no brand, the developer name field
already carries "Froggy Eye Ltd" so there is no second brand surface, and the
gain is not worth a metadata rejection on a listing that already has a
zero-install history to escape. **If the founder wants maximum rank and does
not mind losing the brand from the title, this is the swap** — it needs no code
change, only a listing edit.

### 2.2 App Store name and subtitle (30 + 30)

| Locale | App name | Len | Subtitle | Len |
|---|---|---|---|---|
| **en-GB** | `ByeByeJob: Redundancy Pay UK` | 28 | `Statutory pay calculator` | 24 |
| **en-US** | `ByeByeJob: Severance & Layoff` | 29 | `Pay, tax and offer calculator` | 29 |

Reasoning:

- Apple forms search phrases by combining indexed words across the name,
  subtitle and keyword field. It does **not** index the description. So the
  question for these two fields is only "which words", not "which sentences" —
  but the subtitle is also the second-most-read line of conversion copy, so it
  still has to read as English.
- **en-GB indexed words:** byebyejob, redundancy, pay, uk, statutory,
  calculator. Apple can build `redundancy calculator`, `redundancy pay`,
  `redundancy pay calculator`, `uk redundancy calculator`, `statutory
  redundancy pay`, `statutory pay calculator` — the entire high-intent UK query
  set, from 52 characters, without any of those phrases being spelled out.
- **en-US indexed words:** byebyejob, severance, layoff, pay, tax, offer,
  calculator → `severance pay`, `severance calculator`, `severance tax`,
  `severance pay calculator`, `layoff calculator`, `tax calculator`. `layoff`
  is in the name rather than the keyword field because it is a whole-market
  term with, per §1, essentially no competing app that is actually about being
  laid off.
- **Rejected for en-GB: `Every figure links to GOV.UK` as the subtitle.** It is
  the best conversion sentence the product has and it is the stage-2 screenshot
  line. It loses on two counts: a government mark in an indexed field is a
  review risk (§1), and at zero ratings on an empty shelf **discovery is the
  bottleneck, not conversion** — nobody is failing to convert, because nobody
  is arriving. The line goes to the description and the screenshots, where it
  is already doing that job.
- **Rejected for en-US: `Severance tax calculator` as the subtitle.** It
  repeats `severance` from the name, and a repeat is wasted characters — Apple
  already indexes the name.
- **`offer` in the en-US subtitle is checked against the code.** Offer
  comparison for the US shows the offer and its tax, and states plainly that
  there is no statutory minimum to compare against (`comparison_screen.dart:286`).
  So "offer calculator" is honest; **"compare your offer against the legal
  minimum" would not be, in US copy.** §7.

### 2.3 App Store keyword fields (100 characters)

**en-GB** — 100 characters exactly:

```
settlement,agreement,severance,notice,dismissal,employment,redundant,consultation,holiday,pilon,exit
```

**en-US** — 98 characters:

```
warn,act,agreement,settlement,package,termination,notice,rif,checklist,letter,template,federal,pto
```

Rules applied to both: no word repeats the name or subtitle (Apple already
indexes those, so a repeat is dead characters), no spaces after commas, no
category name (Apple appends it), no app name, no government body, no
competitor mark.

Every token was checked against what the app actually contains, because a
keyword that wins an install the product cannot serve is worse than no keyword
at all in a category where the first ten ratings decide everything:

| Token | Justification |
|---|---|
| `settlement` + `agreement` | The clause explainer's whole subject; `settlement agreement` is the #2 UK query in this space |
| `consultation` | 16 files reference it — meeting prep, checklist, eligibility all sit inside the consultation period |
| `pilon` | Genuinely computed. Zero competition on the term, five characters |
| `holiday` | Holiday/PTO accrual is a line item in the UK result |
| `dismissal` | The eligibility screener covers unfair-dismissal qualifying periods |
| `warn` + `act` | `checkWarnAct` is real, including the 33%-of-site test the eligibility screener flags it cannot see |
| `rif`, `package`, `termination` | The US vocabulary for the same event |
| `federal` | Honest hedging as well as a keyword — the US model *is* federal-only, and state mini-WARN and state income tax are not modelled |
| `checklist`, `letter`, `template` | Real screens: `/more/checklist`, `/more/templates` |
| `pto` | 11 files; a US result line item |

**Deliberately excluded, and why** — this list matters more than the included
one:

- **`tribunal`** — zero occurrences anywhere in `lib/` or `assets/`. The app
  does not help anyone bring a tribunal claim. High-volume UK query, guaranteed
  disappointment.
- **`unemployment`** — very large US query. The app does not calculate
  unemployment benefits, does not know state UI rules, and cannot file a claim.
  Excluding it costs real traffic and is the correct call.
- **`cobra`**, **`401k`** — not modelled. Same reasoning.
- **`wrongful`** — "wrongful termination" is a legal claim we take no position
  on.
- **`gov`, `acas`, `irs`, `dol`** — §1, affiliation risk in indexed fields.
- **`scotland`, `scottish`** — Scottish income tax bands are explicitly not
  modelled and the app says so.

### 2.4 Name fallbacks

Not needed — "ByeByeJob" is already ours on both stores (§0). Recorded only for
the case where Apple objects to the *changed* name string, which would be about
the descriptive clause rather than the brand:

1. `ByeByeJob: Redundancy Pay` (25) / `ByeByeJob: Severance Pay` (24) — drop the
   trailing token
2. `ByeByeJob Redundancy Pay UK` (27) — drop the colon, if Apple reads the
   clause as a subtitle duplicate
3. `ByeByeJob` (9) — unchanged, as a last resort; the subtitle and keyword field
   still carry the query set

### 2.5 A tone concern the founder should see, not a recommendation

**"ByeByeJob" is the one asset that argues with `store_assets/BRAND.md`.** The
brand guide says the product must be *"the calmest thing on their phone"*,
*"sober"*, and *"nothing in the product should read as pleased about the
situation"* — and it bans coins, confetti and cheerfulness. A name that waves
goodbye to your job is a jaunty framing of an involuntary event, and it is the
first thing a person in the second week of a consultation period reads.

I am **not** recommending a rename: it is a founder decision under
`house-facts.md`, the name is established on two live store records and the
bundle ID, and the honest counter-argument is that gallows humour is exactly how
a lot of people cope with redundancy. But it is the kind of thing that only
shows up in the first twenty reviews, by which point it is expensive. Flagging
it once, here, so the choice is deliberate.

---

## 3. Categories

| Store | Live today | **Recommended** |
|---|---|---|
| App Store primary | Utilities | **Finance** |
| App Store secondary | Business | **Business** (keep) |
| Google Play | Business | **Finance** |

**Why Finance on both:**

- It is where the category actually lives. Both real rivals are Finance on both
  stores. Both adjacent successes (UK Salary Calculator, 1,606 and 3,116
  ratings) are Finance. Business on the App Store is enterprise HR SaaS — Deel,
  Employment Hero, RotaCloud, HCMToGo — and a person facing redundancy is not
  browsing that shelf.
- Apple appends the category name to the app's indexed terms, so Finance is a
  free keyword and Utilities is a wasted one.
- Utilities is among the most crowded App Store categories; Finance's UK
  personal-tax corner is small and winnable.

**Two things to check before flipping, not blockers:**

1. **Play's Finance category may surface a "Financial features" declaration**
   in App content. ByeByeJob offers no financial product, gives no financial
   advice and takes no payments other than its own IAP, so the answers are all
   "no" — but stage 6 should expect the form rather than be surprised by it.
2. **Apple sometimes applies extra scrutiny to Finance apps** around financial
   services. The mitigation is already in the product: the estimates-not-advice
   line is on every results surface and in the exported PDF. Point review notes
   at it.

Keeping **Business as the App Store secondary** preserves the
employment-law adjacency for browse traffic without spending the primary slot
on it.

---

## 4. Description direction for `release-manager`

`release-manager` writes the final fastlane files. This section is the
skeleton, the ordering and the constraints — not finished copy.

### 4.1 What leads

The first two lines are all most visitors read, and on Play the **short
description (80 chars)** is indexed as well as read.

**en-GB** leads with the number and immediately with where it came from. The
provenance is the differentiator; it is also the thing that makes a stressed,
sceptical reader believe the number.

- Play short description (en-GB), 79 chars:
  `Work out statutory redundancy, notice and holiday pay. Every figure is sourced.`
- Description opening beat: *you have been handed an offer and you cannot tell
  whether it clears the legal minimum. This works out the minimum, line by line,
  and shows you the rule behind each line.*

**en-US** must not lead with entitlement, because there is none. It leads with
the two things the app genuinely gives an American: what the offer is worth
after tax, and whether the WARN Act applied.

- Play short description (en-US), 78 chars:
  `Severance tax estimate, WARN Act check, and plain-English clause explanations.`
- Description opening beat: *there is no federal severance minimum. What there
  is: an offer, a tax bill most people underestimate, and an agreement nobody
  reads. This handles all three.*

### 4.2 Feature order, free before Pro

Both locales, same structure. The free tier is listed first and at length,
because it is the acquisition surface and because listing paid features first in
a category this distrustful reads as a bait-and-switch.

1. **The calculator — free, and it stays free.** UK statutory redundancy with
   the age bands, the week's-pay cap and the service cap; US severance from
   weeks-per-year or a flat amount. Income tax and NI (UK) or federal tax and
   FICA (US). Notice pay, holiday/PTO accrual, pending bonus. Gross and net.
2. **The checks — free.** Eligibility (UK statutory / US WARN Act), the
   red-flag detector, the guided checklist, meeting preparation, key dates,
   document storage.
3. **Where the numbers come from — free, and this is the section that sells the
   app.** Every statutory figure links to the GOV.UK, ACAS, DOL or IRS page it
   came from, with the date it took effect. Current to UK 2026/27 and US tax
   year 2026.
4. **ByeByeJob Pro — one payment, no subscription.** PDF export of a
   calculation; letter and email templates; offer comparison; the plain-English
   clause explainer.
5. **What it does not do** — the limitations block, §4.3. This is a selling
   section in this category, not a disclaimer dump.
6. **Privacy.** `No ads. No account. Your figures stay on your phone.`
7. Publisher, support, privacy policy, EULA.

### 4.3 The limitations block is a feature, not fine print

Against a rival claiming *"190 countries with precise, legally-referenced
formulas"*, stating our boundaries plainly is the strongest credibility move
available, and it is what the sibling apps' honesty hooks did. Include, in the
description body:

- Estimates for guidance. Not legal or financial advice.
- UK figures are rest-of-UK; **Scottish income tax bands are not modelled**.
- US results are **federal only** — state income tax is a rate you enter, and
  state mini-WARN laws are not modelled, so a federal-only WARN result
  under-reports.
- The US figure is an estimated annual **liability**; employers withhold
  severance at the flat 22% supplemental rate, so it will not match a payslip.
- The clause explainer matches a **curated clause library**. It is not a
  language model and it does not read the whole document.

### 4.4 Release notes for 1.1.0

The update is substantial and the notes should say so plainly — statutory
figures refreshed to UK 2026/27 and US 2026, a corrected head-of-household tax
table, a corrected WARN Act mass-layoff test, PDF export added, and **the app is
now free with an optional one-time Pro unlock**. That last clause matters most:
anyone who saw the £3.99 listing and did not buy is the audience for it.

---

## 5. Growth

### 5.1 The honest shape of this opportunity

This app will not be a steady earner and the plan should not pretend otherwise.
Two structural facts:

**Demand is event-driven, not steady.** Redundancy search volume spikes when a
large employer announces cuts, and has a real UK seasonality around January and
the post-financial-year restructuring window. The app's job is to be already
ranked when a spike arrives. On a shelf where the leading app has one install,
**holding rank between spikes is nearly free** — which turns the ASO work in §2
into something like a cheap option on news events rather than a growth engine.

**Retention is not the goal, and pursuing it would be wrong.** A person uses
this for two to six weeks and then, ideally, never again. There is no habit loop
to build here, and the house playbook's streaks-and-notifications machinery is
actively inappropriate for a redundancy app — it would also require notification
permissions the app deliberately does not hold. The two things that matter
instead:

- **Within-episode return**, which the checklist and key-dates screens already
  serve.
- **The sharing unit is the redundancy round, not the person.** Redundancies
  happen to groups simultaneously. A person in a 200-person consultation is in a
  WhatsApp group with 199 others asking the same question. That is the strongest
  organic vector this app has, and the **Pro PDF export is the object that
  travels** — it should carry the app name and nothing that looks like an advert.

### 5.2 ASO, in priority order

1. **Fix the Play title.** Single largest available gain; §2.1. Play re-indexes
   a title change within days.
2. **Move both stores to Finance.** §3.
3. **Ship the free tier.** Discovery does not begin until the Buy button
   becomes Install.
4. **Split en-GB / en-US metadata.** §2.
5. **Get the first ten ratings.** With every rival at zero, ten genuine ratings
   would make ByeByeJob the most-reviewed app in the category on both stores.
   The in-app prompt should fire *after a completed calculation*, never on the
   paywall and never on first launch.

### 5.3 Where this audience actually is

Named concretely, with the caveat that leads §5.4.

**UK**
- **MoneySavingExpert forums** — the Redundancy board is the single largest UK
  consumer discussion of this exact problem.
- **r/UKPersonalFinance** — redundancy threads weekly, high quality answers.
- **r/LegalAdviceUK**, **r/UKJobs**, **r/AskUK**.
- **Union reps and TUC-affiliated branches.** A free, sourced statutory
  calculator is genuinely useful to a rep supporting members through a
  consultation, and reps talk to dozens of affected people at once. This is the
  highest-leverage partnership available and it costs nothing but an email.
- Per-employer Facebook and WhatsApp groups that appear during a specific
  redundancy round. Unreachable by marketing; reachable by the PDF (§5.1).

**US**
- **r/layoffs** — large and extremely active.
- **r/personalfinance**, **r/AskHR**, **r/cscareerquestions**.
- **Blind (teamblind.com)** — US tech layoffs, very high intent.
- **LinkedIn**, where laid-off people post publicly and where severance-tax
  content performs.

### 5.4 The rule that keeps this from backfiring

**r/UKPersonalFinance, r/LegalAdviceUK, r/personalfinance and MoneySavingExpert
all ban self-promotion, and enforce it.** A drive-by "I made an app" post gets
the domain blacklisted, permanently, across the exact communities that matter
most. That is a worse outcome than never posting.

The only version of community-led growth that works here is: **be useful in
public without linking**, and let the content and the app's page on
froggyeye.com carry the discovery. Answer the statutory-calculation question
properly, with the GOV.UK citation, and let people find the app themselves.

### 5.5 Content, and the SEO page

The app's page on **froggyeye.com** is the one place brand comparisons and
detailed method are safe to publish, and it is the only channel here with
compounding returns. Topics, chosen because each one is a query with weak
existing answers and each one maps to a screen:

**UK**
1. How statutory redundancy pay is actually calculated — the age bands, the
   £751 week cap and the 20-year service cap, worked through.
2. Your enhanced offer versus the statutory minimum: how to tell whether it is
   good.
3. What the £30,000 tax-free termination threshold does and does not cover.
4. PILON, garden leave and worked notice — three different tax outcomes.
5. Settlement agreement clauses in plain English.

**US**
1. Why there is no federal severance minimum, and what that means for your
   offer.
2. How severance is taxed, and why the 22% withholding is not your final bill.
3. Does the WARN Act apply to your layoff? The 33%-of-site test nobody
   mentions.

Each of these can end with the honest, non-promotional line that the app does
the arithmetic — which is a different act from posting a link into a forum that
bans it.

### 5.6 Featuring

Realistically low probability, but the pitch exists and costs one form: a
sober, sourced, ad-free UK employment tool with a visible provenance trail is a
plausible App Store editorial story in a UK layoff news cycle, and Play's
"Hidden gems"/utility editorial has taken similar. What would make it
featurable is craft plus the provenance angle — not features. The screenshot set
from stage 2 is already the right pitch.

---

## 6. Experiments worth running

| # | Experiment | Store surface | Read after | Priority |
|---|---|---|---|---|
| 1 | Branded vs descriptive Play title (`ByeByeJob: Redundancy Pay UK` vs `Redundancy Pay Calculator UK`) | Play store listing experiment, en-GB | 4 weeks | **HIGH** |
| 2 | Finance vs Business on Play | Category swap, measure organic installs | 6 weeks | **HIGH** |
| 3 | Screenshot 01 headline: the number vs the provenance line | Play listing experiment | 4 weeks | MEDIUM |
| 4 | US price $4.99 vs auto-converted (§`MONETIZATION.md`) | Play/ASC price change | 8 weeks | MEDIUM |
| 5 | Whether the free calculator converts at all — i.e. is Pro's value proposition the templates or the PDF? | Nothing to instrument; the app has no analytics by design | — | EXPERIMENTAL |

Experiment 5 is listed to be explicit about a real constraint: **the house
no-analytics rule means there is no funnel data.** Every read above is store-
console installs and units, not in-app behaviour, and that is the correct
trade — but it means conversion questions can only be answered by changing one
thing at a time and watching the units column.

---

## 7. What `release-manager` must not get wrong

Ordered by cost of getting it wrong.

1. **iOS is an update to App Store ID 6757801661, not a new app.** §0.
2. **Both live listings are paid apps and both descriptions predate every copy
   rule in this pipeline.** They must be replaced, not edited. Four specific
   violations currently live:
   - *"Know exactly what you're owed"* (iOS, first line) — advice framing, and
     for the US it is false.
   - *"KNOW YOUR RIGHTS"* (iOS, section heading) — the exact framing the brief
     bans.
   - *"Key dates and deadline reminders"* (iOS) — **nothing schedules a
     notification**; the plugin was removed at stage 1. No store text may say
     *remind*, *alert*, *notify* or *deadline reminders*.
   - *"Analyze settlement agreements and severance letters"* (iOS) — the
     explainer is keyword matching against a curated clause library, not
     document analysis.
   - Also: *"No accounts, no cloud, no tracking"* (iOS) — replace with the
     stage-4b-approved line, `No ads. No account. Your figures stay on your
     phone.` Stage 4b made the Play "No data collected" label **conditional on
     no store text claiming the app never uses the internet**, and the binary
     carries Play Billing / StoreKit plus `url_launcher`.
3. **No currency figure anywhere in store copy**, except the stores' own price
   fields. One screenshot set ships to every storefront.
4. **US copy must never promise a legal entitlement or a comparison against a
   legal minimum.** "Compare your offer against the statutory minimum" is true
   for en-GB and false for en-US; the app itself says so at
   `comparison_screen.dart:286`.
5. **No government body in the app name, subtitle or keyword field.** §1.
6. **iPad.** The live iOS listing carries six iPad screenshots and the live app
   declares iPad support. `screenshot_specs.md` §2 assumes there is no iPad set
   to produce. Either the update keeps iPad (and stage 7 must shoot a
   2064 × 2752 set) or it drops a device family the listing currently
   advertises. **This needs a decision before the build is submitted, not
   after.**
7. **Play's paid-to-free switch is irreversible.** §0. Right call, one-way
   door, 0 installs so nobody is harmed.
8. **Privacy policy URL mismatch.** The live Apple listing files
   `https://raw.githubusercontent.com/mksoft-ltd/byebyejob/refs/heads/main/privacy_policy.md`;
   `AppInfo.privacyPolicyUrl` is
   `https://mksoft-ltd.github.io/byebyejob/privacy_policy.html`. They must be
   byte-identical to what is filed, and the repo is not pushed yet.
9. **Support URL.** Both live listings point at
   `https://froggyeye-ltd.github.io/`. House convention is the app's page on
   `https://froggyeye.com`.
10. **Territories.** §8 — a founder decision, flagged not taken.

---

## 8. Countries — a decision for the founder, with the trade-off stated

**Current state:** Play is live in **172 countries**; the App Store listing is
EN-only and, on the evidence of the GB and US storefronts both serving it,
broadly available.

**The tension.** The app models exactly two legal regimes: UK (rest-of-UK) and
US federal. It serves nobody in Ireland, Australia, Canada, New Zealand or
South Africa — all English-speaking markets with their own statutory redundancy
rules that this app would get *wrong*, and all of which currently see the
listing.

There is a second, sharper edge on Apple: **the en-GB localization is what
several non-UK English storefronts fall back to**, so `ByeByeJob: Redundancy Pay
UK` with a "statutory pay calculator" subtitle would display to Australian and
Irish users against an app that does not model their law.

**Case for pruning to GB + US only**
- The first ten ratings decide this app's fate, and every rival is at zero. A
  one-star "doesn't cover Ireland" is disproportionately expensive right now.
- Territory availability is **cheap and fully reversible on both stores** —
  unlike the price change, this door swings both ways. Starting narrow and
  widening later costs nothing.
- The metadata can then be unambiguously UK-first and US-first rather than
  hedged.

**Case for keeping 172**
- Zero marginal cost, and it captures UK and US expatriates whose store account
  is in another country but whose employment is not.
- Some genuine cross-border use: someone reading a UK contract from abroad.
- Narrowing and re-widening on Play means re-checking country availability
  against each future release.

**My recommendation, for the founder to accept or reject:** prune to **GB + US
only** for this release, on the reversibility argument — the downside is
recoverable in a console click and the upside (a clean early ratings profile in
a category where nobody has any) is not. If the founder prefers breadth, the
mitigation is to make the two-country limitation the **first sentence** of the
short description in both locales, so the filter happens before the install
rather than after.

**Not deciding this here.** It is a founder call under `house-facts.md`, and
`release-manager` should carry it forward as an open item rather than assume
either answer.

---

*Written 2026-08-06 · growth-monetization · competitor data pulled live from
the iTunes Search API (`gb`, `us`) and Google Play search and listing pages
(`gl=GB`, `gl=US`) on 2026-08-06.*
