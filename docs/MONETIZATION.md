# ByeByeJob — monetization

Stage 5a output (growth-monetization). `release-manager` consumes this file
plus `docs/ASO.md`. The model itself was a founder decision adopted 2026-08-05
and is **not** re-litigated here — this file sanity-checks the price against
live competitors, records the product IDs and gates, and says what changes at
the console.

Read `docs/ASO.md` §0 first. It contains two findings that change what stage 7
is doing.

---

## 1. Strategy overview

**Model: free app, one-time non-consumable Pro unlock. No subscription, no ads,
no consumables.**

| | |
|---|---|
| Free | The entire calculator, both countries, plus every check |
| Pro | `com.froggyeye.byebyejob.pro` — one-time non-consumable, **£4.99** |
| Plugin | Native `in_app_purchase`. No RevenueCat, no wrapper |
| Ads | None, on either platform |
| Subscriptions | None |

**Why not a subscription.** The house default is a one-time unlock and this app
is the clearest case for it in the portfolio. Redundancy is an *episode*: two
to six weeks, then the user is gone and should be. A subscription to an app you
will stop needing next month is a dark pattern with a cancellation flow
attached, and it would be sold to someone who has just lost their income.
Nothing about the product generates ongoing value — the statutory figures
refresh annually, which is a maintenance obligation, not a subscription
proposition.

**Why not ads.** Two reasons, both hard. It would cost the "No data collected"
privacy label that stage 4b verified is supportable on both stores, and an ad
network deciding what to show a person researching redundancy pay is how you
end up with payday loans and claims-management adverts next to a statutory
calculation. `store_assets/BRAND.md` bans that adjacency in the *icon*; letting
it in through an ad slot would be worse. The one direct Play rival, *Severance
Pay Calculator*, is free-with-ads and has ten installs — the ad route is not
even winning.

**Why the calculator stays free, permanently.** It is the acquisition surface
and the only reason anyone trusts the paid half. It is also the ethical floor:
charging someone to find out what they are legally owed, in the fortnight after
they were told they are losing their job, is indefensible. `test/pro_gate_test.dart`
pins that the calculator is not gated — keep that test.

---

## 2. The gates

From `docs/PRODUCT_SPEC.md`, verified against the code. Nothing here is a
proposal; it is what ships.

### Free — permanently

| Feature | Screen |
|---|---|
| UK statutory redundancy calculator, with enhanced-scheme comparison | `/calculator` |
| US severance estimator (weeks-per-year or flat) | `/calculator` |
| Income tax + NI (UK), federal tax + FICA (US) | in the results |
| Notice pay, holiday/PTO accrual, pending bonus | in the results |
| Eligibility check (UK statutory / US WARN Act) | `/more/eligibility` |
| Red-flag detector | `/more/red-flags` |
| Guided checklist | `/more/checklist` |
| Meeting preparation | `/more/meeting-prep` |
| Key dates | `/more/reminders` |
| Document storage | `/documents` |
| Official source links wherever a figure appears | everywhere |

### Pro — `com.froggyeye.byebyejob.pro`, £4.99 one-time

| Feature | Screen | Locked state |
|---|---|---|
| PDF export of a calculation | under the results | Card describing the document, route to `/pro` |
| Letter and email templates | `/more/templates` → `/template-editor/:id` | List browsable with badges; editor shows the real letter faded |
| Offer comparison | `/offer-comparison` | Worked sample comparison, faded |
| Plain-English clause explainer | `/document-explainer` | One real clause explanation, faded |

---

## 3. £4.99 against the live competition

Pulled 2026-08-06; full table and method in `docs/ASO.md` §1.

| App | Store | Price | Free tier? |
|---|---|---|---|
| **UK Redundancy Calculator** | App Store GB / Play GB | **£8.99 / £8.49** | **None — paid upfront** |
| **LayoffReset** | App Store | £4.99 / $4.99 | None — paid upfront |
| **UK Redundancy Pay Pro** | App Store | Free + "Premium" IAP | Yes |
| **Settle** | App Store | Free | Yes |
| **Severance Pay Calculator** | Play | Free, **with ads** | Yes |
| **ByeByeJob today** | both | **£3.99 / £3.59, paid upfront** | **None** |

**Verdict: £4.99 holds. Do not change it.**

- It sits **44% below the only paid rival that does the same job**, and that
  rival charges its £8.99 before you know whether it works.
- Our £4.99 buys strictly more than any rival's premium tier: *UK Redundancy Pay
  Pro*'s Premium is scenario comparison and a share summary; ours is PDF export,
  the letter library, offer comparison and the clause explainer.
- £4.99 is a recognised UK price point and, per `docs/ASO.md` §1, this is a
  category where **no app has ever had a rating**, so there is no established
  price expectation to violate in either direction.

**The one thing worth noticing:** for a converting user the ask *rises* from
today's £3.99 paid app to a £4.99 unlock. That is the right trade at zero
installs — the barrier to trying it drops to nothing, which is the actual
constraint — and the Pro bundle is genuinely larger than what £3.99 bought,
since **PDF export did not exist** in the live 1.0 build (the `pdf` package was
declared and unused; stage 1 built the feature).

---

## 4. US price: set $4.99 explicitly, do not auto-convert

**Recommendation: set the IAP at £4.99 for GB and $4.99 for US as explicit
per-territory prices on both stores, and let auto-conversion handle everything
else.**

This is a **deliberate departure from the sleepy_clock precedent**, where the
founder kept the honest auto-converted $3.39, and the departure needs its
reason stated:

1. **Sleepy Clock has one primary market. This app has two.** The US is not a
   spillover territory here — half the product exists for it. An odd
   auto-converted price is acceptable in a market you are not really selling
   to; it is not acceptable in a co-primary one.
2. **Auto-conversion from £4.99 overshoots.** £4.99 is VAT-inclusive; stripping
   20% and converting lands the US somewhere between $5.49 and $6.49 depending
   on the store's current matrix. That puts the US above its single most
   recognised digital price point.
3. **It would charge Americans more for the thinner half of the product.** The
   UK user gets a statutory floor computed from a formula. The US user gets a
   tax estimate and a WARN check, because there *is* no federal floor. Pricing
   the weaker proposition higher is backwards.
4. Per-territory price overrides on a non-consumable are free on both stores.

Note that the app's existing paid price is already **$3.99 US against £3.59
GB**, which is the shape of a USD-anchored price, so explicit US pricing is
also consistent with what the founder did the first time.

**Both stores display `ProductDetails.price` and nothing else** — no figure is
hardcoded anywhere in `lib/`, and when the store has not answered the button
reads "Unlock Pro" with no number (`paywall_screen.dart:313`). So a price
change needs no build.

---

## 5. Console work — what actually changes

Stage 7 owns the execution; this is the list.

| # | Action | Store | Notes |
|---|---|---|---|
| 1 | Create `com.froggyeye.byebyejob.pro`, non-consumable, £4.99 GB / $4.99 US | **Both** | Does not exist in either console yet |
| 2 | Upload the 1.1.0+5 AAB **before** creating the Play IAP | Play | Play needs a build carrying `com.android.vending.BILLING` before the product can be created |
| 3 | **Convert the app from paid to free** | **Both** | **Play: irreversible** — see below |
| 4 | IAP review screenshot | Both | Produced by the `SCREENSHOT_LOCKED=true` run; it is shot 06 of the existing set |
| 5 | Change category to Finance | Both | `docs/ASO.md` §3 |

### The paid-to-free conversion is a one-way door on Play

> *"You can change your app from paid to free. Once your app has been offered
> for free, the app can't be changed to paid."*
> — [Play Console Help, Set up your app's prices](https://support.google.com/googleplay/android-developer/answer/6334373)

Charging for the app again would mean a new package name — i.e. a new app.

It is still clearly the right move: the app has **0 installs** after seven
months on Play and eight on the App Store at £3.59–£3.99, so the paid model has
already been tested and returned zero. Nobody has bought it, so no existing
purchaser is disadvantaged. But stage 7 should click it knowing it is permanent,
and the founder should see this line before it happens.

Apple has no equivalent restriction — price is an ordinary editable field.

---

## 6. Conversion levers already built

These are in the code and worth protecting; none of them needs new work.

**No locked feature is a dead end.** Every gate shows genuine output of the
feature behind a fade, then routes to `/pro` (`lib/core/widgets/pro_gate.dart`).
The templates list is fully browsable with Pro badges; the editor shows the real
letter faded; the clause explainer shows one real clause explanation. This is
the single most important conversion decision in the app and it is already
right — a locked screen that shows nothing converts far worse than one that
shows you exactly what you are not getting. `test/pro_gate_test.dart` pins both
states of all four gates; **keep that test green.**

**Restore is reachable without hitting a lock first** — at `/pro` and at
More → Legal & About. Required by Apple, and it also removes a support burden.

**The paywall states the model in words**: "one payment, no subscription", with
the free-vs-Pro table and the privacy-policy link in the footer (Apple
5.1.1(i)).

**No urgency mechanics anywhere** — no countdown, no limited-time, no upsell
interstitial. `store_assets/BRAND.md` bans them explicitly, and the reason is
worth repeating: the user is already under a deadline imposed by somebody else.

**The exported PDF is the organic vector.** Redundancies happen to groups at
once, so the person who buys Pro is usually in a WhatsApp group with dozens of
colleagues asking the same question, and the PDF is the object that travels
between them. It should carry the app name and remain a document, not an advert.

---

## 7. Revenue expectations — realistic, and low

There is no analytics in this app by design, so these are modelled from store
units only and should be treated as a shape, not a forecast.

Assumptions: fees at the **15% small-business rate** (both stores, and the
portfolio qualifies); conversion at **3%** of installs, which is the low end of
the 3–8% niche band because in this app the free tier answers the user's main
question — the calculator *is* the value, and Pro is paperwork.

| Combined installs/day | Installs/month | Pro units/month @3% | Net/month @ £4.99 |
|---|---|---|---|
| 2 | ~60 | ~2 | **~£8** |
| 5 | ~150 | ~5 | **~£19** |
| 15 | ~450 | ~14 | **~£57** |
| 30 | ~900 | ~27 | **~£114** |

**Short term (0–6 months)** is realistically the first two rows. Play re-indexes
a title change in days; Apple takes two to four weeks. Coming off 0 installs
with no ratings, single-digit daily installs is the honest expectation.

**Medium term (6–18 months)** depends almost entirely on whether the
event-driven demand described in `docs/ASO.md` §5.1 materialises. A single large
UK redundancy announcement, with ByeByeJob ranked first on an empty shelf, is
worth more than months of baseline. That is the actual bet.

**The number this app should be judged on for now is not revenue, it is
ratings.** Ten genuine ratings would make it the most-reviewed app in its
category on both stores, and every rival is at zero. Rank follows, revenue
follows rank, and at these volumes the revenue difference between a good and a
bad quarter is smaller than the difference between having a ratings profile and
not.

---

## 8. What a v1.2 could add

Ordered by revenue impact per unit of work. Nothing here is scheduled.

| Idea | Product work | Complexity | Impact | Priority |
|---|---|---|---|---|
| **Fix the two-in-the-box problem: nothing currently converts a *free* user who only wanted the number.** Add one genuinely useful Pro artefact aimed at the person whose offer looks *wrong* — a one-page "questions to put to HR about this calculation" sheet generated from their own figures | New PDF template, reuses the export pipeline | Low | **HIGH** — targets the moment of maximum willingness to pay | **HIGH** |
| Scottish income tax bands | New band table + a country/region selector | Low–Medium | Removes a stated limitation for ~8% of the UK market and unlocks `scotland`/`scottish` as honest keywords | **HIGH** |
| Northern Ireland statutory rates | Separate rate table | Low | Small market, but the direct rival explicitly excludes NI — a cheap, defensible differentiator | MEDIUM |
| State mini-WARN laws | Per-state rules, real research burden | **High** | Would make the US half genuinely authoritative rather than federal-only | MEDIUM |
| Wire up local notifications for key dates | `flutter_local_notifications` back in, `POST_NOTIFICATIONS` justified | Medium | Would let store copy finally say "reminders", which it currently cannot (`docs/ASO.md` §7) | MEDIUM |
| Widen the clause library | Content only | Low | Directly strengthens the weakest Pro gate | MEDIUM |
| Dark theme | Real work; the launch screens depend on light-only | Medium | Zero revenue impact. Listed to be explicit that it is not a monetization lever | EXPERIMENTAL |

**Deliberately not proposed:** an LLM-backed document analyser. It would break
the "No data collected" label, add per-use cost to a one-time-purchase product,
require a backend the house style avoids, and turn a keyword-matched clause
library — whose limits the app currently states honestly — into something that
would confidently misread a real settlement agreement. The honest version is the
better product here.

---

## 9. Risks

**Charging at all in this moment.** The buyer has just lost their income. This
is why the calculator is free and permanently free, why the price is one
payment rather than a subscription, and why there is no urgency mechanic. The
risk is not that £4.99 is too much; it is that any perceived squeeze in this
context produces a review that says so, and in a category where nobody has any
ratings, one such review is loud.

**The category may simply not have app-store demand.** Six apps, zero ratings
between them. §7 sizes the downside honestly. The mitigation is that the ASO
work is cheap and the shelf is unclaimed, so the cost of finding out is low.

**Statutory staleness is a revenue and trust risk, not just a correctness one.**
`test/statutory_rates_test.dart` fails on 2027-04-06 (UK uprating), 2027-01-01
(US tax year) and 2027-01-01 (Employment Rights Act 2025 s25). A calculator
showing last year's cap in a category whose entire pitch is provenance is worse
than no calculator. Treat those test failures as release blockers.

**The paid-to-free conversion cannot be undone on Play.** §5.

**Store copy that overpromises.** The live listings on both stores currently
break four of this pipeline's copy rules; `docs/ASO.md` §7 enumerates them. The
refund and one-star risk from "know exactly what you're owed" is concentrated in
exactly the US users for whom it is untrue.

---

*Written 2026-08-06 · growth-monetization · price checks pulled live from the
iTunes Search API and Google Play listing pages on 2026-08-06.*
