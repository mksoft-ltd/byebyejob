# ByeByeJob — store screenshot specification

Six screenshots, one set, rendered to three canvases. This is the prose twin of
`screenshots/screens.js`; **change both together** — the JS is what actually
renders, this is what gets read.

Owner: ui-designer (what is in the shot, and how it is framed).
Captures: store-publisher at stage 7 (the raws).

---

## 1. Capture runs

Two runs produce all six raws. Both defines fold to a compile-time `false` in
release builds (`AppInfo.screenshotMode` is `!kReleaseMode && ...`), so a
release build made with them set cannot give Pro away —
`test/screenshot_mode_release_guard_test.dart` pins that.

| Run | Command | Produces |
|---|---|---|
| `pro` | `--dart-define=SCREENSHOT_MODE=true` | 01, 02, 03, 04, 05 |
| `locked` | `--dart-define=SCREENSHOT_MODE=true --dart-define=SCREENSHOT_LOCKED=true` | 06 |

`SCREENSHOT_MODE` skips onboarding, seeds the UK calculator with a worked case
and unlocks Pro. `SCREENSHOT_LOCKED` puts the entitlement back to locked
*within* screenshot mode, which is the only way to shoot the paywall as a buyer
sees it. That capture is also the IAP review screenshot both consoles ask for
against `com.froggyeye.byebyejob.pro`.

**The demo seed is deliberately ordinary**: 11 years' service, age 47, £46,800
salary, £900 a week (`lib/core/utils/screenshot_seed.dart`). It produces
£10,890 tax-free redundancy — a real, unremarkable number. Do not "improve" the
seed to make a bigger figure. A screenshot promising a payout the app cannot
produce for a typical user is the fastest way to earn one-star reviews from
people who are already having the worst month of their year.

---

## 2. Canvases

| Platform | Size | Where it goes |
|---|---|---|
| `ios69` | 1320 × 2868 | App Store, iPhone 6.9" — **required** |
| `ios67` | 1290 × 2796 | App Store, iPhone 6.7" |
| `android` | 1080 × 1920 | Play phone screenshots |

The stores auto-scale down from these, so one size per device class is enough.
**No iPad set.** iPad support has not been confirmed for this app and nothing
has been laid out or tested at that width; stage 6 decides, and if the answer
is yes this file needs a 2064 × 2752 block and the screens re-shot.

Google Play also needs a **1024 × 500 feature graphic** — that is
`branding/feature_graphic.png`, not part of this set.

---

## 3. Copy rules

These are not style preferences. Each one is a rejection or a refund waiting to
happen.

1. **Never advise.** The app estimates from published statutory rates, and says
   so on every results surface. No headline may read as "what you should
   accept". "What the law says you're owed" is a statement about the law;
   "What you should be paid" is advice.
2. **Never promise alerts.** `/more/reminders` stores dates and lists them.
   Nothing schedules a notification and the notification plugin has been
   removed (`docs/PRODUCT_SPEC.md`, Gaps 1). No headline, subhead, description
   or captured screen may say *remind*, *alert*, *notify* or *never miss a
   deadline*.
3. **No currency figures in headline or subhead copy.** One rendered set ships
   to every storefront, so a price baked into an image is wrong in all but one
   of them. This is why shot 06's button must read "Unlock Pro" with no figure.
   Figures *inside* a capture are fine and are the point — they are the app's
   own output.
4. **No absolutes about the network.** The binary carries Play Billing /
   StoreKit, and `url_launcher` opens GOV.UK, ACAS, DOL and IRS pages in the
   user's browser. "No ads. No account. Your figures stay on your phone." is
   the strongest wording that is actually true.
5. **British and American English both appear, on purpose.** "Redundancy" and
   "layoff" are not translations of each other; the app models two different
   legal regimes and the copy should not pretend otherwise.

### A note on storefront ordering

Shot 01 is UK-framed — there is no US statutory severance for "the law" to say
you are owed. The single global set leads with it because the UK is the primary
market. **If stage 5 or 7 produces a US-specific set**, reorder to `05, 01, 02,
03, 04, 06` and change shot 01's headline to "Know what you're actually owed".
Do not change the shared set to suit one storefront; the first two cards are
where almost everyone stops.

---

## 4. The set

Ordered by marketing priority. Most users never swipe past the second card, so
01 and 02 carry the hooks: the number, and the reason to believe it.

### 01 · `01_result` — Calculator, UK result

- **Run:** `pro`
- **Headline:** What the law says you're owed  *(accent: "the law says")*
- **Subhead:** Statutory redundancy pay, worked out line by line.
- **State:** The UK calculator with the seeded case already run, scrolled so
  **Net Total** sits 24 px from the top. In frame, and asserted by the harness:
  Net Total, Gross Total, the Breakdown heading, the Statutory Redundancy Pay
  row and the Notice Pay row.
- **Not in this frame:** the guidance-not-advice line. It is 1,177 px below the
  total and cannot share a screen with it — see §4a. It is carried by card 02.
- **Why first:** it is the one thing every visitor came for. The formula is
  unintuitive — age bands, a weekly-pay cap, a service cap — and most people
  cannot tell whether the offer they have been handed is above or below the
  legal floor. This card says: here is the number.

### 02 · `02_breakdown` — Calculator, official sources and the guidance line

- **Run:** `pro`
- **Headline:** Not our numbers. The law's.  *(accent: "The law's.")*
- **Subhead:** Every figure links to GOV.UK or ACAS. Check it yourself.
- **State:** The same result, scrolled to the **very bottom**. In frame, and
  asserted by the harness: the "Official Sources" heading, the GOV.UK link, the
  ACAS link, and the guidance-not-advice line.
- **Not in this frame:** the band-by-band tax rows. They sit roughly 1,200 px
  above the sources — see §4a. Card 01 already shows Gross Total and Net Total
  together, which is what carries the tax story for the set.
- **The slug is historical.** This card framed the tax breakdown until the page
  was measured on a real device. Renaming it would mean changing
  `integration_test/screenshots_test.dart` and `render.sh` in lockstep, and a
  mismatch silently renders a "capture missing" card, so `02_breakdown` stays.
- **Why second:** the objection to card 01 is "why should I believe this
  number, from an app I have never heard of, about money I am about to sign
  away". This is the answer, and it is the strongest thing the product has: the
  figures are current to UK 2026/27 and US tax year 2026, with provenance
  recorded per figure in `assets/data/SOURCES.md`, and the app links out to the
  source rather than asking to be trusted.

### 03 · `03_comparison` — Offer comparison, results  *(Pro)*

- **Run:** `pro`
- **Headline:** Check the offer against the floor  *(accent: "against the floor")*
- **Subhead:** Your employer's offer next to the statutory minimum, item by
  item. Part of Pro.
- **State:** Comparison results with an offer entered that lands **below**
  statutory on at least one line, so both the positive and the negative colour
  appear and the total-difference row has something to say. Each row states its
  direction in words as well as in colour — that is a deliberate accessibility
  property (`BRAND.md`) and the capture must not be cropped to the swatches.
- **Why third:** this is the buy reason. It is the question the user actually
  has — *is this offer fair?* — and it is the first Pro feature they meet.

### 04 · `04_checklist` — Guided checklist

- **Run:** `pro`
- **Headline:** Know what to do next  *(accent: "what to do next")*
- **Subhead:** A stage-by-stage checklist for the weeks ahead.
- **State:** The checklist with the first stage partly ticked, so the completed
  and outstanding states are both visible along with the progress indicator.
- **Do not** use `/more/reminders` for this slot, and do not let reminder
  wording reach the frame. A dated list next to the words "what to do next"
  reads as a promise of alerts, and nothing in this app schedules one. See copy
  rule 2.

### 4a · One results page will not give you two things at once

Stage 3 measured the UK results page on a real 393 × 852 surface: it is **2,058
logical pixels of scroll**, the net total sits at y=1429 and the
guidance-not-advice line at y=2555. The first draft of this file asked shot 01
for the total *and* the guidance line — a 1,177 px span into an 852 px screen —
and shot 02 for the band-by-band tax rows *and* a source link, which are about
1,200 px apart. Neither is capturable on any phone the app ships to.

**Resolved 2026-08-06 by splitting the content, not by moving it.** The
alternative was to reorder the results page so the disclaimer sat above the
export card. That was rejected: the disclaimer belongs at the *end* of a result
as a closing caveat, and hoisting it above the export call-to-action would be
designing the product around its own store listing. It would also be a `lib/`
change made while the code review and security audits were reading the file.

What the split costs, and why it is acceptable:

- **Card 01 keeps the number.** That is what a first card is for, and the
  guidance line moving one card to the right does not make the set dishonest —
  it is still in the set, and it is now *pinned by an assertion* rather than by
  a sentence in a spec, which is stronger.
- **Card 02 loses the tax rows and gains the sources and the disclaimer.** Its
  copy was rewritten to match: it had promised "Every figure shows its working"
  and named income tax and National Insurance, neither of which would have been
  in the frame. Accepting the split without rewriting the headline would have
  shipped a card that promises working and shows links.
- **The tax story survives on card 01**, which shows Gross Total and Net Total
  in the same frame. The band-by-band rows are a nice-to-have; "here is what
  you actually take home" is the part that matters, and it is still there.

**The general rule this leaves behind:** on any results shot, name **one**
required element. If a card needs two, measure the distance between them first
— `scrollSoThat` in the harness will happily frame either one and silently drop
the other.

### 05 · `05_us` — US severance / WARN Act

- **Run:** `pro`
- **Headline:** US layoffs too, including WARN  *(accent: "including WARN")*
- **Subhead:** Federal tax and FICA on severance, plus a WARN Act check.
- **State:** Country toggle switched to US, the severance form filled and run,
  scrolled so the estimated-liability note sits 120 px from the top.
- **The one required element** is that note: the figure is an estimated annual
  **liability**, and employers withhold severance at the flat 22% supplemental
  rate, so it will not match a payslip. The federal bracket rows and the FICA
  line are wanted in the same frame and normally fit, but the note is what this
  card must not lose. Per §4a, do not promote a second element to required
  without measuring the gap first.
- **Why here:** half the addressable market is US, and nothing in cards 01–04
  tells a US visitor the app is for them.

### 06 · `06_pro` — ByeByeJob Pro (paywall)

- **Run:** `locked`
- **Headline:** One payment. No subscription.  *(accent: "No subscription.")*
- **Subhead:** The calculator is free and stays free. No ads, no account.
- **State:** The paywall in its **pre-purchase** state: the free-vs-Pro table
  with the calculator, tax breakdown, eligibility and red-flag checks and the
  checklist already ticked in the free column; the "One payment. No
  subscription." card; the buy button; the privacy-policy link in the footer
  (Apple 5.1.1(i)). The button **must** read "Unlock Pro" with no figure.
- **Why last, and why included at all:** the strongest true sentence this
  product has is that the calculator is free permanently. Putting the paywall
  last, with the free column visible, makes that a promise rather than a
  surprise — and this capture doubles as the IAP review screenshot.

---

## 5. Framing

Every frame is one design on a 1080-unit artboard, scaled to whichever canvas
is being rendered. Sources in `screenshots/`; colours from `BRAND.md`.

- **Background:** the navy plate, a 165° gradient `#1E3A5F → #16304F →
  `#0D2137`, with a low-contrast field of the mark's own step shape as texture
  and a teal bloom behind the device. **The plate is dark while the app is
  near-white on purpose** — six light screenshots in a row bleed into each
  other in a Play carousel, and the dark frame is what gives each capture an
  edge.
- **Headline:** 72 px / 700 / −1.2 px tracking, `#F5F7FA`, two lines maximum,
  sentence case, with exactly one phrase in `#4DB6AC`. Play's 16:9 canvas is
  shorter, so it drops to 66 px automatically (`.art.short`).
- **Subhead:** 32 px / 500, `#A8BDD4`.
- **Device frame:** yes — a 15 px `#2A4A72` bezel with a `#3C6394` hairline,
  bleeding off the bottom of the canvas. The capture is scaled to the frame's
  **width**, never its height: `object-fit: cover` against a fixed height crops
  the width instead, which on these screens eats the right-hand column of every
  breakdown table.
- **Contrast:** paper on plate 10.7:1, subhead 5.97:1, accent 4.71:1. All three
  clear 4.5:1, including the subhead.

---

## 6. Producing the set

```bash
# 1. capture — one run per entitlement state, into raw/<ios|android>/
flutter run --dart-define=SCREENSHOT_MODE=true                                     # 01–05
flutter run --dart-define=SCREENSHOT_MODE=true --dart-define=SCREENSHOT_LOCKED=true # 06

# 2. frame
cd store_assets/screenshots && ./render.sh
#    -> out/{ios69,ios67,android}/<slug>.png at exact store sizes
```

The frames render **before any captures exist**: a missing raw draws a branded
"CAPTURE MISSING" card naming the screen, the state it needs and the exact
defines that produce it. Open `index.html` to review the whole set and sign the
copy off first. That is the intended order — copy approved, then shot.

Current state: **all 18 frames rendered, all 6 captures missing.** Stage 7 drops
raws into `raw/ios/` and `raw/android/` and re-runs `render.sh`; nothing else
changes.
