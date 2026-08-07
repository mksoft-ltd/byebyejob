# ByeByeJob — test plan

Owner: mobile-qa-architect (stage 3). Last full run **2026-08-06**:
`flutter analyze` **0 issues** · `flutter test` **294 passing, 0 failing**
(13s wall clock).

Stage 3 finished at 249. Stage 4a's fixes took it to 261, and the stage-4 fix
round added `test/documents_test.dart` (33) for CR-5 + SEC-3 — documents
surviving a restart, Delete removing the file as well as the entry, and the
picker's cache copy being gone after an attach.

Stage 1 left the suite at 61 tests. It had never actually run before that —
every file imported `package:redundancy_toolkit/` while the pubspec package is
`byebyejob`, so `flutter test` failed at load and nobody noticed. Treat any
coverage claim older than stage 1 as unverified.

---

## 1. How to run each suite

```bash
flutter analyze                 # gate: must be 0 issues
flutter test                    # gate: must be green — 294 tests, ~13s
flutter test test/calculation_service_uk_test.dart   # one file
flutter test --plain-name "the 41st birthday"        # one test
```

The screenshot harness is **not** part of `flutter test` and must not be run by
it — see §5.

One test really waits: `purchase_service_test.dart` → "a silent store
eventually says there was nothing to restore" sits out the shipped 12-second
restore timeout. That is deliberate, and the reason is in the test.

---

## 2. Coverage map

| Area | File | Tests | What it holds |
|---|---|---|---|
| UK redundancy engine | `calculation_service_uk_test.dart` | 35 | Age bands and their boundaries, 20-year service cap, £751 week's-pay cap either side, the £22,530 ceiling, the 2-year qualifying rule one day either way, statutory vs contractual notice, holiday, enhanced schemes, the £30,000 tax-free threshold, income tax across all three bands, the personal-allowance taper, Class 1 NI |
| US severance engine | `calculation_service_us_test.dart` | 33 | Bracket stacking for single / MFJ / **HOH**, standard deductions counted once, income-to-date positioning, Social Security wage base at and either side of $184,500, the additional Medicare surtax at and either side of $200,000, state tax, the 22% supplemental-withholding note |
| WARN Act | `warn_act_test.dart` | 20 | 100-employee employer floor, 50-loss floor, the **33%-of-site rule both sides of the boundary**, the 500-loss route, violation vs compliance, zero-employee inputs |
| Statutory rates | `statutory_rates_test.dart` | 25 | Stage-1 file: pins every headline figure and fails on the next uprating date |
| Purchase plumbing | `purchase_service_test.dart` | 28 | Mocked `in_app_purchase`: every `PurchaseStatus` translated and completed, unknown products completed but not honoured, store unavailable / throwing / product-not-found, buy start vs outcome, restore success / error / pending / 12s timeout |
| Entitlement state | `entitlement_provider_test.dart` | 12 | Stage-1 file: grant, cancel, decline, restore, Hive persistence, double-tap guards |
| Pro gating | `pro_gate_test.dart` | 6 | Stage-1 file: each gated screen locked and unlocked |
| Pro navigation | `pro_navigation_test.dart` | 8 | Export button locked/unlocked, teaser → `/pro` under a real GoRouter, close returns to the screen behind |
| Paywall | `paywall_screen_test.dart` | 24 | **Price comes only from `ProductDetails`** and no static copy quotes a figure, one-time-purchase wording, free column, restore, grant, decline, already-owned, privacy link |
| PDF export | `pdf_export_service_test.dart` | 13 | Renders well-formed PDFs for UK, US ×3 filing statuses, zero results, no-tax-section results; every string survives the Latin-1 font |
| Reminders | `reminders_test.dart` | 18 | **Persistence across restart**, damaged data, ordering, the screen |
| Calculator flow | `calculator_flow_test.dart` | 10 | Country default and persistence, form swap, salary → weekly pay, nothing on the calculator asks for money |
| Release guards | `screenshot_mode_release_guard_test.dart`, `app_info_test.dart` | 7 | Stage-1 files: `SCREENSHOT_MODE` cannot reach release, version matches pubspec |

`test/support/memory_box.dart` is a `Box<String>` backed by a map — see §6 for
why widget tests must not touch a real Hive box.

`test/widget_test.dart` was deleted. It held four assertions of the
`expect(total, greaterThan(0))` kind that the engine files now cover properly.

---

## 3. Risk assessment

**What would hurt most, and what now stops it.**

| Risk | Severity | Covered by |
|---|---|---|
| A wrong redundancy figure sends someone into a consultation meeting with a number their employer can disprove | Critical | UK engine, 35 tests, every boundary hand-computed from ERA 1996 |
| A company scheme worse than statutory is paid out as if it were the entitlement | Critical | "a mean company scheme does not reduce the statutory floor" |
| HOH filers over-taxed (the stage-1 bug) | Critical | US engine: HOH pinned at $9,588 on $100k, and asserted lower than single |
| A WARN "you have a claim" answer that federal law does not support | Critical | 33%-of-site rule pinned at 98 vs 99 out of 300 |
| A purchase not completed → both stores auto-refund it days later | Critical | Every `PurchaseStatus` verified to reach `completePurchase` |
| A hardcoded price shown to a non-UK buyer | High | Paywall regex sweep over every rendered string |
| Reminders silently lost on restart | High | **Was live. Fixed this stage** — see §4 |
| PDF export throwing after the user has paid | High | Renders across nine representative results incl. degenerate ones |
| The calculator drifting behind the paywall | High | Asserted from both the paywall table and the calculator screen |

**Thin by design.** Onboarding, checklist, red flags, meeting prep, templates
content and the document explainer are static data rendered into lists. They
carry no arithmetic and no money, and the manual checklist in §7 covers them.

---

## 4. Defects found this stage

### D-1 · Reminders were lost on every restart — **fixed**

`RemindersNotifier` held its list in memory with a comment saying Hive would be
used "in production". What users put in it is deadlines with legal weight: the
end of a consultation period, the date a settlement agreement has to be signed
by, when notice runs out. Every one was gone the next time the app opened, and
the user would not find out until the date had passed.

Fixed minimally in `lib/features/reminders/screens/reminders_screen.dart`:
JSON in the existing `settings` box, matching `SettingsNotifier` and
`CountryNotifier`. Unreadable data starts the session empty and is **left on
disk** rather than deleted. `toggleComplete` now uses `copyWith` instead of
rebuilding the object field by field, which would have dropped any field added
later. No notification is scheduled and none should be.

Covered by `reminders_test.dart` (18 tests).

### D-2 · Non-Latin-1 characters are silently dropped from the exported PDF

The PDF renders in built-in Helvetica. dart_pdf does not fail on a character it
cannot draw — it logs to stdout and emits **nothing**. Verified: `—` (U+2014)
and `…` (U+2026) vanish and the document still saves.

No string currently reaching the PDF contains one, so nothing is broken today.
But the app's copy uses em dashes freely and `AppStrings.calculatorDisclaimer`
is shared between the UI and the document, so today's clean state is luck.
Guarded by "every string the document carries survives the built-in font".
**Stage 4a should decide** whether to embed a Unicode font; until then that test
is the only thing standing between a copy edit and a corrupted paid export.

### D-3 · `SourceLink` / `AppStrings.viewSources` — dead constant, minor

`AppStrings.viewSources` ("View official sources") is referenced nowhere. The
sources *are* rendered, under the heading "Official Sources" via
`SourcesSection`. Harmless, but it cost a screenshot-harness iteration. Stage 4a
can delete the constant.

### D-4 · iOS simulator screenshot capture does not work — **stage 7 blocker**

`binding.takeScreenshot` on the iPhone 15 Pro simulator returns the **launch
screen** every time. Evidence, 2026-08-06, Flutter 3.44.4: four captures taken
at four different screens all came back byte-identical, md5
`656a3845c227878910f6c9e53c53cf53`, 72,684 bytes, and the image is the splash
logo. The widget assertions in the harness all passed at the same time, so the
app genuinely was on the right screens — the grab returns the launch storyboard
layer. `convertFlutterSurfaceToImage`, which fixes this on Android, is
Android-only.

The driver now supports capturing host-side through `xcrun simctl` instead
(`SCREENSHOT_SIMULATOR_UDID`, see §5). That produces real 1179 × 2556 frames —
but on this machine the simulator's own screen was occupied by an **"Apple ID
Verification" system alert**, so those captures photographed the alert. Clear
that alert before an iOS run and re-verify.

**Recommended for stage 7: capture the set on the Android emulator**, where
`convertFlutterSurfaceToImage()` is called and is the known-good path.

### D-5 · Two screenshot specs cannot be satisfied on a phone screen

Measured on the 393 × 852 logical iPhone 15 Pro surface; the UK results page is
2,058 logical pixels of scroll.

- **Shot 01** (`screenshot_specs.md` §4) asks for the total, the breakdown rows
  *and* the guidance-not-advice line in one frame. Net total sits at y=1429 and
  the guidance line at y=2555 — a **1,177px span into an 852px screen**.
- **Shot 02** asks for the band-by-band tax rows *and* a source link. Those are
  roughly 1,200px apart on the same page.

The harness takes the best achievable framing and asserts exactly what is in
frame: 01 carries the totals plus the breakdown rows, 02 carries the official
sources plus the guidance line. **This is a stage-2 decision, not a stage-3
one** — the alternatives are to reorder the results page so the disclaimer sits
above the export card, or to accept the split above. Do not "fix" it by
deleting the assertions.

---

## 5. The screenshot harness

`integration_test/screenshots_test.dart` drives the six states in
`store_assets/screenshot_specs.md`. Slugs are filenames hard-coded in
`store_assets/screenshots/screens.js`; renaming one here renders a "capture
missing" card there.

**Run it with `flutter drive`, never `flutter test`.** `takeScreenshot` hands
its bytes to a driver; without one the run passes and writes nothing, silently.

```bash
D=--driver=test_driver/integration_test.dart
T=--target=integration_test/screenshots_test.dart

# 01_result, 02_breakdown, 03_comparison, 04_checklist, 05_us
SCREENSHOT_DIR=store_assets/screenshots/raw/android \
  flutter drive $D $T --dart-define=SCREENSHOT_MODE=true -d <emulator>

# 06_pro — pre-purchase paywall, also the IAP review screenshot
SCREENSHOT_DIR=store_assets/screenshots/raw/android \
  flutter drive $D $T --dart-define=SCREENSHOT_MODE=true \
  --dart-define=SCREENSHOT_LOCKED=true -d <emulator>
```

On iOS add `SCREENSHOT_SIMULATOR_UDID=<udid>` to capture through `xcrun simctl`
rather than through the device bytes — see D-4 for why, and clear any system
alert off the simulator first.

**Verified on device (iPhone 15 Pro simulator, 2026-08-06):** the app launches
seeded, skips onboarding, and the harness reaches and asserts `01_result`,
`02_breakdown`, `03_comparison` and `04_checklist` — including driving both
date pickers on the comparison form and ticking checklist rows. `05_us` did
**not** produce a result: the US severance form is not covered by
`ScreenshotSeed` (only the UK form is) and the harness fills it by hand. A
date-landed assertion has been added inside `_pickDate` so the next run fails at
the real cause instead of forty lines downstream. `06_pro` has not been run.

**After every capture run, check the md5s differ.** Identical files mean the
capture is stale, not that the screens are similar:

```bash
md5 store_assets/screenshots/raw/*/*.png | sort -k4 | uniq -c -f3
```

---

## 6. Two traps that cost real time here

**Hive writes started under a widget test's fake clock never finalise.** The
symptom is not a failing assertion — it is the whole test *file* hanging on
isolate shutdown with `Bad state: Cannot close sink while adding stream`, after
every test has already reported as passed. Any tap that grants Pro, chooses a
country or ticks a reminder does this. Widget tests use
`test/support/memory_box.dart` instead and never touch the disk. Tests that are
specifically about persistence keep a real temp-directory box, drive the
notifier directly, and stay out of `testWidgets`.

**A `ListView` does not build what is below the fold**, so `find.text` cannot
see it and the assertion fails for a reason that has nothing to do with the
screen. The paywall, comparison and calculator tests set a tall surface
(`tester.view.physicalSize`) rather than scrolling. It is also set *wide*:
`flutter_test` renders every glyph one em across, so text measures roughly twice
its real width and a phone-width surface reports overflows no real device has.
**Never report a layout overflow seen only in a widget test as a defect.**

---

## 7. Manual pre-release checklist

Automated tests do not cover the platform edges. Run these on a real device —
one Android phone and one iPhone — before submitting.

### Purchase (needs a sandbox tester account on each store)

1. Fresh install. Open More → ByeByeJob Pro. **The button reads "Unlock Pro"
   with the storefront's own price** — check it is the local currency.
2. Buy it. Confirm PDF export, letter templates, offer comparison and the clause
   explainer all unlock without restarting.
3. Force-quit and reopen: Pro is still on, with the device in airplane mode.
4. Delete and reinstall. Restore purchase from More → ByeByeJob Pro. Pro
   returns, and the confirmation says so.
5. Start a purchase and cancel at the sheet. No error, buttons come back.
6. Airplane mode, then tap Unlock Pro. The message names the right store — Play
   on Android, App Store on iOS — and never the other one.
7. **Android only:** the live 1.0.0+4 binary has no billing permission and
   1.1.0+5 does. Confirm the Play install flow shows no unexpected permission
   prompt.

### Export and share

8. Run a UK calculation, export the PDF, open it in a real reader. Check the
   figures match the screen and that **no character is missing** from the notes
   or the disclaimer (D-2).
9. Share it to Mail and to Files. **On iPad**, confirm the share sheet is
   anchored to the button and does not crash.
10. Export a US calculation with head-of-household selected. The tax figure
    should be lower than the same case as single.

### Data that must survive

11. Add three reminders with different types and dates. Force-quit, reopen:
    all three are there, in date order, with the completed one still ticked
    (D-1).
12. Tick several checklist items, switch country, switch back. The ticks stay.
13. Switch to US, force-quit, reopen: it opens on the US form.

### Links and the outside world

14. Tap every source link on a result. Each opens GOV.UK / ACAS / IRS / DOL in
    the browser and returns cleanly.
15. Tap Privacy Policy on the paywall and in More → Legal & About. Both must
    return **200** at `AppInfo.privacyPolicyUrl` — stage 7 still has to confirm
    the repo is pushed.

### Interruption and resume

16. Background the app mid-calculation, wait a minute, resume. The result is
    still on screen.
17. Rotate the device on the calculator and on the paywall.
18. Turn Dynamic Type / font size up two steps on both platforms and walk the
    calculator, the results page and the paywall. This is where real overflow
    lives — the widget tests cannot tell you about it (§6).

### Copy

19. Nothing anywhere in the app or the store listing promises a reminder, an
    alert or a notification. **Nothing schedules one.**
20. No screen quotes a price except the paywall button, and that price comes
    from the store.
