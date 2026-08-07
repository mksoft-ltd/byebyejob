# ByeByeJob — brand guide

The source of truth for how this app looks, in the product and in the stores.
The palette is taken from the app's own theme (`lib/core/constants/app_colors.dart`
and `lib/core/theme/app_theme.dart`), not invented alongside it — `AppColors`
and the tables here are the same numbers, and if you change one you change the
other.

Publisher: Froggy Eye Ltd · © 2026 Froggy Eye Ltd · froggyeye.com

---

## What was here before, and what changed

ByeByeJob has been live on Google Play since **19 January 2026** with an icon
and a feature graphic already in the listing. This release replaces both. The
inventory and the reasoning, so nobody has to re-litigate it:

| Asset | Was | Decision |
|---|---|---|
| App icon (`assets/icons/app_icon_source.png`, 773², shipped to Play) | A rendered scene: a blue toolbox with a wrench in it, a clipboard with three green ticks, a £ and a $, two coins, and a green swoosh behind all of it | **Replace** |
| Play feature graphic (`assets/marketing/feature_graphic.html`) | Sky blue → mint gradient, the app name in `#2B7BB9`, matching the icon | **Replace** |
| Launch screens (Android + iOS) | Stock Flutter: white, or `?android:colorBackground`, with a blank 1×1 placeholder image | **Replace** |
| In-app palette (`AppColors`) | Navy `#1E3A5F` + teal `#00897B` on a near-white ground | **Keep**, with six contrast corrections |

**Why the icon goes.** Four reasons, in order of how much they cost:

1. **It does not read at launcher size.** Seven distinct objects — toolbox,
   wrench, clipboard, ticks, two currency glyphs, two coins, swoosh — inside a
   48 px square. At the size a person actually sees it, it is a blue-green
   smudge.
2. **It is off-palette.** Sky blue `#4A9BD9` and lime `#7ED957`, against an app
   built from navy `#1E3A5F` and teal `#00897B`. Nothing inside the product
   looks like its own icon, so the tap-through feels like the wrong app opened.
3. **The metaphor is the old name.** A toolbox is `redundancy_toolkit`, the
   repository. The product is ByeByeJob.
4. **Coins and currency glyphs are the wrong signal.** On a store shelf, money
   iconography on a UK/US employment app sits next to payday loans and
   claims-management apps. This app is statutory guidance and needs to look
   like it.

**Why replacing is free.** The listing has **0 installs**, so there is no
recognition to protect, and Play lets a live listing's icon be updated on any
release. The in-app palette, by contrast, is genuinely good for the domain —
sober, professional, not cheerful at someone who has just lost their job — so
it stays, and the new mark is built *from* it rather than beside it.

---

## Personality

**Steady, plain, on your side.** Someone opens this in the first fortnight of a
consultation period. They have been handed a settlement agreement they do not
understand and a number they cannot check, and they are deciding whether to
sign it. The design's job is to be the calmest thing on their phone: give them
a figure they can trust, show its working, and never once look like it is
selling them something.

Three words: **sober**, **legible**, **checkable**.

- *Sober* — deep navy and a single teal. No celebration, no confetti, no
  upbeat illustration. Nothing in the product should read as pleased about the
  situation.
- *Legible* — this is read by a distracted person on a train. Body text is
  16 px, figures are set large, and every foreground colour clears 4.5:1 on the
  surface it actually sits on (see *Accessibility*).
- *Checkable* — every statutory figure carries a link to the source it came
  from, and that link is part of the visual design, not a footnote. It is the
  single strongest thing the product has and it should always be on screen
  near a number.

**Deliberately avoided:** coins, banknotes, piggy banks, upward stock arrows,
gavels, scales of justice, handshakes, briefcases, boxes of desk plants, and
any illustration of a sad person at a desk. Also: countdown timers, "limited
time", urgency of any kind — the user is already under time pressure from
somebody else.

**Never make a legal claim.** The product produces estimates from published
statutory rates. It is not advice, it does not know the user's contract, and no
surface — in the app, in the store creative, in the icon — may imply otherwise.
See *Tone of voice*.

---

## Colour palette

**Light only, on purpose — and that decision is load-bearing for the launch
screens.** `AppTheme` ships `lightTheme` with no `darkTheme` counterpart. The
reason to keep it that way for now is honest rather than aesthetic: this app is
mostly forms, tables and long statutory prose, and a dark theme done badly on
that content is worse than no dark theme at all. Adding one is a real piece of
work, not a flag — it also means `AppBarTheme.systemOverlayStyle` and
`_configureSystemBars()` in `main.dart` have to follow the theme rather than
being pinned to dark icons on a light bar (see PIPELINE.md, stage 1).

Because there is no dark theme to hand over to, **both launch screens are the
light background colour in light *and* dark device configurations**. The stock
templates are not: they use `?android:colorBackground`, which is white under
`Theme.Light` and black under `Theme.Black`, so a dark-mode phone flashed black
and then loaded a near-white app. All four Android buckets and the iOS
storyboard are now pinned to `#F5F7FA`, which is exactly the colour of the
app's first frame.

### Core

| Role | Hex | `AppColors` | Where it is used |
|---|---|---|---|
| **Navy** | `#1E3A5F` | `primary` | App bar text, buttons, the welcome banner, the icon plate, the adaptive-icon background |
| **Navy Deep** | `#0D2137` | `primaryDark` | The far corner of every plate gradient |
| **Navy Light** | `#4A6B8A` | `primaryLight` | The welcome banner's second gradient stop |
| **Teal** | `#00897B` | `accent` | The shield's foot in the mark; icons, chips, borders and large figures in the app |
| **Teal Dark** | `#00695C` | `accentDark` | Accent-coloured text under 18 px — see the note in `app_colors.dart` |
| **Teal Light** | `#4DB6AC` | `accentLight` | Accents on navy ground: the one highlighted phrase per store headline |
| **Paper** | `#F5F7FA` | `background` | The scaffold, both launch screens, the shield's upper field |
| **Surface** | `#FFFFFF` | `surface` | Cards, app bar, bottom navigation |
| **Field Grey** | `#EEF1F5` | `surfaceVariant` | Filled text fields, dividers, unselected chips |

### Status

Same hues as before, taken down to the Material 800 register so they clear
4.5:1 as text on their own tints. See *Accessibility* for what they were.

| Role | Hex | Meaning |
|---|---|---|
| Success / positive | `#2E7031` | Above the statutory floor; a completed checklist item |
| Warning | `#9E5E00` | A caveat on a figure — Scottish bands, state tax, the WARN 33% test |
| Error / negative | `#C62828` | Below the statutory floor; a validation failure |
| Info | `#1565C0` | Neutral explanation, source notes |
| Neutral | `#6D6D6D` | No difference either way |

Red-flag severity tints — `#FFF8E1`, `#FFE0B2`, `#FFCDD2` — are backgrounds
only, behind `textPrimary`, and stay pale on purpose: the written severity
label is what carries the meaning.

### Store-creative extras

Screenshot frames and the feature graphic are built on a **navy plate**, not on
the app's light background. The product is light; the shelf it sits on is dark,
so the framing gives each capture a border and stops six white screenshots
running into each other in a Play carousel.

| Role | Hex | Notes |
|---|---|---|
| Plate | `#1E3A5F` → `#0D2137` | 165° linear gradient behind every frame |
| Text primary | `#F5F7FA` | Headlines — 10.7:1 on the plate |
| Text secondary | `#A8BDD4` | Subheads — 5.97:1 on the plate |
| Accent phrase | `#4DB6AC` | Exactly one phrase per headline — 4.71:1 on the plate |
| Device bezel | `#2A4A72` | With a `#3C6394` hairline |

---

## Typography

- **Product UI:** the Flutter Material 3 default — SF on iOS, Roboto on
  Android. Keep it. It carries no licensing baggage, it is what a
  government-adjacent form should look like, and it renders long statutory
  prose better than anything we would pick to be distinctive.
- **Weight discipline.** `titleMedium`/`titleSmall` are w600, headlines are
  bold, and body is regular. Nothing between. The one place weight is allowed
  to shout is the result figure.
- **Figures are the hero.** A calculated total is the largest thing on its
  screen and always carries its currency symbol and its label; a bare number is
  never shown.
- **Store creative:** the system UI stack (`-apple-system, BlinkMacSystemFont,
  'Segoe UI', Roboto`) at **700** for headlines, **500** for subheads.
- **Headlines:** 72 px, tracking −1.2 px, `text-wrap: balance`, two lines
  maximum, sentence case. Exactly one phrase per headline set in Teal Light.
- **No currency figures anywhere in the creative copy.** One rendered set ships
  to every storefront, so a price baked into an image is wrong in all but one
  of them. Figures *inside* a captured screenshot are fine and are the point —
  they are the app's own output, and the demo seed keeps them ordinary.

---

## The mark

**The floor.** A shield, paper-white above and teal below, divided by a single
step: flat, then rising. The flat part is the statutory minimum — a fixed
thing, the same for everyone, and the one fact most people facing redundancy
cannot look up. The step is what knowing it does for you.

- **One closed silhouette, two colours, no text.** At 48 px it resolves to a
  white shield with a teal foot, which is enough to be found again on a home
  screen. Nothing may be added inside it.
- **A shield rather than a document, a calculator or a coin.** The category
  signal is protection, not money. The teal foot and the step are what keep it
  from reading as one of the many shield icons that belong to VPNs and
  password managers.
- **The step's riser sits at the centre line**, low on the left at y 590 and
  high on the right at y 500 in a 1024-unit design space, with 26 units of
  rounding on both corners.
- **The 14-unit gap along the step is plate-coloured, not painted.** The two
  fields are separate paths with real space between them, so on the opaque icon
  the plate *gradient* shows through, and on the transparent adaptive
  foreground the launcher's own background layer does. Painting a navy line
  instead would be a flat stripe across a gradient, and it would be the wrong
  navy on the adaptive layer.
- **On light ground the shield inverts:** navy above the step, teal below, gap
  transparent. Paper-on-paper would erase the upper field. This is the launch
  screen variant.

Geometry lives in `branding/make_branding.py` — edit the constants there, never
the emitted SVG. Two sizings are **computed, not chosen**
(`coverage_for_round_mask`), because this mark's farthest-from-centre point is a
**top corner of the shield**, not the tip and not a bounding-box corner. Span
over max radius is 1.48, where a roughly circular mark would give ~2, so the
usual 78% / 60% rules of thumb would have pushed the shoulders outside a round
launcher mask. The script prints both, and `icon_preview_48.png` exists to be
looked at before the arithmetic is believed.

**Do:** keep the gap, keep the step, keep teal at the foot.
**Don't:** add text, a currency glyph, a tick, a person or a document to it;
tilt it; round the step away; or let the two fields touch.

---

## Tone of voice

Write like the friend who happens to know employment law and is not enjoying
being right.

- **Lead with what the user gets.** "See what the law says you're owed" beats
  "statutory redundancy calculation engine".
- **Short sentences. Plain words.** No "empower", "journey", "seamless",
  "revolutionary".
- **Never advise.** The app estimates and explains; it does not tell anyone
  what to do about their own agreement. Say *"what the law says you're owed"*,
  never *"what you should accept"*. Every results surface already carries the
  guidance-not-advice line and the store copy must not undercut it.
- **Never promise alerts.** `/more/reminders` stores dates and lists them.
  Nothing schedules a notification and the notification plugin has been removed
  (PRODUCT_SPEC "Gaps", item 1). No headline, subhead, description or
  screenshot may say *remind*, *alert*, *notify* or *never miss a deadline*.
- **Be plain about money.** "One payment. No subscription." Always say what the
  free version keeps: **the whole calculator**, permanently. That is the most
  persuasive true sentence the product has.
- **Name the privacy claim precisely.** "No ads. No account. Your figures stay
  on your phone." is true and checkable — there is no backend and nothing is
  transmitted. Do not stretch it to "never touches the internet": the release
  binary carries Play Billing / StoreKit, and `url_launcher` opens GOV.UK,
  ACAS, DOL and IRS pages in the user's browser.
- **Second person, present tense.** "Enter your dates. See the breakdown."
- **British English in the UK-facing copy**, matching the app, but nothing that
  reads as an error to an American — the same binary serves both, and half the
  product is US federal. "Redundancy" and "layoff" both appear on purpose;
  neither is a translation of the other.

### Words we use

statutory · owed · breakdown · the floor · source · estimate · free · one
payment · notice pay · severance · consultation

### Words we don't

advice · legal advice · guaranteed · maximise your payout · claim · compensation
you're entitled to · fight · sue · remind · alert · notify · limited time ·
subscribe · trial

---

## Accessibility

**Six palette tokens failed WCAG AA and were corrected on 2026-08-06.** This is
recorded rather than quietly fixed, because the failures were not marginal and
the pattern that produced them will recur if a new status colour is picked the
same way. Measured as text against the surface each token is actually painted
on:

| Token | Was | On white | Now | On white | Worst surface now |
|---|---|---|---|---|---|
| `textTertiary` | `#999999` | **2.85** | `#6D6D6D` | 5.17 | 4.54 |
| `warning` | `#FFA726` | **1.94** | `#9E5E00` | 5.18 | 4.53 |
| `info` | `#64B5F6` | **2.21** | `#1565C0` | 5.75 | 5.00 |
| `success` / `positive` | `#4CAF50` | **2.78** | `#2E7031` | 6.04 | 5.25 |
| `error` / `negative` | `#E57373` | **2.99** | `#C62828` | 5.62 | 4.81 |
| `neutral` | `#9E9E9E` | **2.68** | `#6D6D6D` | 5.17 | 4.54 |

Two things made this worse than the numbers alone suggest:

1. **`textTertiary` is never a fill.** It is only ever a foreground, and it
   carries the bottom navigation's unselected labels on *every* screen, every
   field hint, and the source and disclaimer lines under the results. At
   2.85:1 it was failing on precisely the text this app exists to make
   readable, for precisely the user least able to squint at it.
2. **The status colours are painted on their own 10% tint.** `InfoCard` uses
   each status colour for the icon and the text *and* derives the card's
   background from it at 10% alpha, so the binding surface is darker than
   white — which is why the "worst surface now" column, not the white column,
   is the one that had to clear 4.5. Warning at `#FFA726` measured **1.81:1**
   on its own tint over white, and 1.70:1 over the background grey.

The corrected values are the same hues taken down to the Material 800 register,
so the app looks like itself; nothing was flattened to grey. They aim a little
above 4.5 rather than exactly on it, because compositing rounds to 8 bits
slightly differently in the widget, the test and the rasteriser.

**`accent` `#00897B` is deliberately *not* on that list.** At 4.32:1 on white
it clears the 3:1 floor for icons, borders and large text but not the 4.5:1
floor for small text. Darkening it would have moved the brand teal, including
in the icon. Instead the rule is written down in `app_colors.dart`: `accent`
for icons, chips, borders and figures set large; `accentDark` `#00695C`
(6.61:1) for any accent-coloured word under 18 px.

Beyond colour:

- **Colour is never the only signal.** The offer comparison is the one screen
  where a colour carries the answer, and every row there also states the
  direction in words. Any new comparison output must bring a sentence as well
  as a hue.
- Touch targets ≥ 48×48.
- Text scaling honoured to 1.4×. Rows that must stay on one line let the
  flexing text yield (`Expanded` + `TextOverflow.ellipsis`); a truncated
  document name is acceptable, a truncated figure or its label is not.
- **The status bar and navigation bar carry icon brightness only, never a bar
  colour** (see PIPELINE.md, stage 1). Both sit against `surface`, so both are
  set dark. If a dark theme is ever added, that pinning has to become
  theme-derived or the icons vanish.
- Store creative: every foreground on the navy plate is listed with its measured
  ratio in *Store-creative extras* above; the floor is 4.5:1 for all of them,
  including the subhead.

---

## Asset inventory

Everything is generated from source in `branding/`; see `README.md` in this
folder for the commands.

| Asset | Size | Source |
|---|---|---|
| App icon (iOS, legacy Android mipmaps) | 1024² opaque, no alpha | `branding/icon_master.svg` |
| Adaptive icon foreground | 1024² transparent, computed coverage 0.666 | `branding/icon_foreground.svg` |
| Adaptive icon background | `#1E3A5F` flat | `pubspec.yaml` |
| Adaptive icon monochrome (Android 13 themed) | same art as the foreground | `pubspec.yaml` |
| Launch-screen logo (iOS `LaunchImage`) | 768² transparent, inverted for light ground | `branding/splash_logo.svg` |
| Launch background, both platforms, light *and* dark | `#F5F7FA` | `res/values/window_background.xml`, `LaunchScreen.storyboard` |
| Play feature graphic | 1024 × 500 | `branding/feature_graphic.svg` |
| Play listing icon | 512² | `branding/play_icon_512.png` |
| Legibility check | 48² | `branding/icon_preview_48.png` |
| Store screenshots | see `screenshot_specs.md` | `screenshots/` |
