# Code review — ByeByeJob (redundancy_toolkit) 1.1.0+5

Stage 4a of the ship-app pipeline. mobile-code-reviewer, 2026-08-06.

Scope: all of `lib/` — the UK and US calculation engines, the WARN Act test,
`purchase_service` / `entitlement_provider` / `pro_gate`, `pdf_export_service`,
the paywall, reminders (including stage 3's persistence fix), routing and
onboarding, and the screenshot seed and harness hooks. Extra weight on the money
paths, per the stage brief.

**Gate after the fixes below:** `flutter analyze` **0 issues** · `flutter test`
**261 passing, 0 failing** (was 249). Both from a real run.

Note on method: the arithmetic in both engines was already pinned by stage 3
against hand-worked figures and I did not re-derive it. What that suite does not
cover — and where three of the four Major findings live — is the widget layer
sitting on top of it: which figure gets *displayed*, and when a displayed figure
stops matching the form that produced it.

---

## Summary

| Severity | Found | Fixed here | Handed on |
|---|---|---|---|
| Critical | 0 | — | — |
| Major | 5 | 5 | 0 |
| Minor | 8 | 3 | 5 |

**CR-5 was fixed in the stage-4 fix round (flutter-architect, 2026-08-06) and
re-verified by this reviewer** — see the resolution and re-verification notes
under it — which clears the last open Major. Gate on re-verification:
`flutter analyze` **0 issues** · `flutter test` **295 passing** (261 at first
review, 294 after the fix round, plus one test added during re-verification).
This gate is now a PASS.

---

## Critical

None.

The money path holds up on the questions the brief asked about. There is no
double-grant (`_grant()` is idempotent and writes a single boolean), no path
that treats `buy()` returning as a purchase — `PurchaseStart` is a deliberately
narrower type than `PurchaseOutcome` precisely so a caller cannot make that
mistake, and `test/entitlement_provider_test.dart` pins it — and the entitlement
cache is a cache, with the store as the source of truth. `SCREENSHOT_LOCKED`
correctly only ever narrows the screenshot grant, and both flags fold to a
compile-time `false` in release.

---

## Major

### CR-1 — a pending purchase is never acknowledged, so Play refunds it *(fixed)*

**Location:** `lib/providers/entitlement_provider.dart:200` (provider
declaration), fixed in `lib/app.dart:11`.

`entitlementProvider` is lazy, and nothing on the launch path read it. Home,
`MainScaffold`, the calculator and the router never touch it — only the four
gated screens and the export button do. So on a cold launch to Home, the
notifier was never constructed, `init()` never ran, and
`PurchaseService._onPurchases` — the only place `completePurchase()` is ever
called — never had a subscriber.

**Failure scenario.** A user buys Pro with a slow payment method (cash at a
kiosk, some carrier billing — both live in the 172 countries this listing ships
to). Play parks the purchase in `PENDING` and the user closes the app. Two days
later it clears. They open ByeByeJob, look at the calculator, and close it
without visiting a Pro screen. Nothing subscribes to the purchase stream, so the
purchase is never acknowledged. **Google auto-voids and refunds an
unacknowledged purchase after three days.** The user paid, has no Pro, and gets
a refund they did not ask for.

**Fix.** `RedundancyToolkitApp.build` now watches the provider through a
constant selector, so the notifier is constructed and subscribed on every launch
without the app rebuilding whenever the store answers.

### CR-2 — a pending purchase leaves the paywall on a spinner with no way out *(fixed)*

**Location:** `lib/providers/entitlement_provider.dart:107` (`_onStoreResult`),
`lib/features/paywall/screens/paywall_screen.dart:69`.

`PurchaseOutcome.pending` had an empty case with the comment "stay busy until it
resolves". `isBusy` disables the buy button (replacing it with a bare spinner)
*and* the restore button, and `EntitlementNotifier.restore()` returns
immediately when `isBusy`.

**Failure scenario.** Same slow payment method. The store answers `pending`
within a second or two, and the paywall then shows an indefinite spinner with
every control dead and no text anywhere on the screen explaining why. Play can
hold the purchase for days. The only reading available to the user is that the
app has hung after taking their money — and the support email is two taps away
on a screen they cannot reach without backing out.

**Fix.** `EntitlementState.isPending`, set on `pending` and cleared by every
terminal outcome, plus a `_PendingNotice` card under the buy button naming the
store and saying Pro will unlock by itself. Three tests added covering pending →
granted, pending → cancelled, and that pending does **not** grant Pro.

### CR-3 — the results section goes stale, and the Pro PDF exports the stale figures *(fixed)*

**Location:** `lib/features/calculator/widgets/uk_calculator_form.dart` and
`us_calculator_form.dart`, throughout the form inputs.

Both forms cache the last `CalculationResult` in `_result` and render it while
`_showResults` is true. Only two of roughly a dozen inputs reset that flag — the
UK notice-unit `SegmentedButton` and the enhanced-redundancy `Switch`. Salary,
weekly pay, holiday days, notice value, income-to-date and all three date
pickers did not. (That two of them *did* is what makes this a defect rather than
a design: the intent was already there and the coverage was partial.)

**Failure scenario.** A user enters their details, taps Calculate, and sees a
net total. Scrolling back up they realise the weekly pay was wrong and change
£900 to £600. The results below still show the £900 answer, with nothing to say
it is out of date. They scroll down and tap **Export as PDF** — the Pro
feature — and `ExportResultButton` hands `PdfExportService` the same superseded
`CalculationResult`. The document they email to HR or take to Citizens Advice
carries figures their own screen has already contradicted. This is the worst
version of the bug because the PDF is exactly the artefact meant to be
authoritative.

**Fix.** `_invalidateResults()` on both forms, wired into every input that feeds
the engine. Four tests in `test/calculator_flow_test.dart`, including one
asserting the export button itself disappears with the stale result.

### CR-4 — the US tax card overstates gross income and mislabels taxable income *(fixed)*

**Location:** `lib/features/calculator/widgets/us_calculator_form.dart:801` and
`:820`.

`TaxBreakdown.totalTaxableIncome` is filled by the US engine
(`calculation_service.dart:521`) with `incomeToDate + severanceIncome` — that is
**gross**, before any deduction, despite the field name. The card then displayed
`totalTaxableIncome + standardDeduction` as "Total gross income" and
`totalTaxableIncome` as "Taxable income", so both rows were overstated by one
standard deduction.

**Failure scenario.** A single filer with $50,000 earned to date and $20,000
severance sees, on one card, in this order: "Income earned to date $50,000",
"Severance & termination pay $20,000", "**Total gross income $86,100**". The
first two do not add to the third, on screen, at the same time. Worse, "Taxable
income" then reads $70,000 while the bracket rows immediately below it were
computed on $53,900 — so the card states a taxable figure the tax underneath it
was not calculated from. A user checking this against a W-2 concludes the
calculator is wrong, and on this row they are right.

**Fix.** Gross now shows `totalTaxableIncome`; taxable shows
`totalTaxableIncome - standardDeduction`, clamped at zero, which is the figure
the bracket rows actually use. Stage 3's engine tests were correct throughout —
this only ever lived in the widget.

### CR-5 — the Documents tab loses everything on restart *(FIXED — stage-4 fix round)*

**Location:** `lib/features/documents/screens/documents_screen.dart:10-30`.

```dart
// Simple in-memory storage for demo (would use Hive in production)
final documentsProvider =
    StateNotifierProvider<DocumentsNotifier, List<StoredDocument>>((ref) {
  return DocumentsNotifier();
});
```

`DocumentsNotifier` starts from `[]` and never touches Hive. This is the same
defect stage 3 fixed for `RemindersNotifier`, in the same words, one directory
across — and it was not caught because reminders was the one that got looked at.

**Failure scenario.** Documents is one of the four bottom-nav tabs. Its empty
state says "Upload Document"; it has a Timeline view that sorts by event date;
each entry carries a document type, free-text notes and a date. Someone attaches
their redundancy letter and their settlement agreement, tags each with the date
it arrived, and types notes about what HR said. They close the app. Everything
is gone, with no warning before or after — and the thing they lost is the
paperwork trail for a legal process with statutory deadlines.

**It also contradicts the spec.** `docs/PRODUCT_SPEC.md:122-124` states
"Documents and reminders live in their own Hive boxes". Documents live in no box
at all, and reminders now live in the shared `settings` box. Both halves of that
sentence are wrong and should be corrected with the fix.

**Why I did not fix it at review time.** It was not narrow. Persisting the
metadata is the easy half and follows `RemindersNotifier` exactly; the hard half
was `filePath`, which comes from `file_picker` and points into a cache directory
the OS may reclaim, so a restored entry can dangle. Doing it properly meant
copying user documents into app storage — a change to what this app retains on
disk and for how long, which was squarely inside what stage 4b was auditing at
the time. That decision needed making once, deliberately, not slipping in under
a concurrent security review.

**Resolution (flutter-architect, 2026-08-06).** Fixed together with SEC-3,
which is the other half of the same defect. The feature was kept, not cut.

- `lib/services/document_store.dart` (new) owns the files. On attach the picked
  file is copied into `getApplicationDocumentsDirectory()/documents` and the
  picker's cache copy is deleted straight after — but only when it really is
  the picker's, i.e. inside the temporary directory, because on desktop
  `file_picker` returns the path of the user's *original* file and deleting
  that would destroy it.
- `DocumentsNotifier` now persists a JSON index to the shared `settings` box,
  exactly as `RemindersNotifier` does. `Delete` removes the file and the entry;
  an entry whose file has gone is dropped on the next launch.
- The index stores the **file name**, not an absolute path. This was the reason
  the durable half was not trivial: on iOS the container is a UUID directory
  that changes on every app update, so an index of absolute paths would fail
  every existence check after an update and the prune would silently delete the
  user's whole document list. `StoredDocument.filePath` became
  `storedFileName`; the directory is resolved once in `main()` and joined onto
  it, the same shape as the Hive box override.
- **A second defect surfaced while testing.** The document id was
  `DateTime.now().millisecondsSinceEpoch`, and the id also names the file on
  disk. Two documents attached inside the same millisecond therefore shared a
  file name: the second overwrote the first's file, and deleting either took
  both. `DocumentsNotifier._newId()` now disambiguates against the ids already
  in the list. `test/documents_test.dart` pins it by attaching eight files in a
  tight loop and reading all eight back. (`RemindersNotifier` generates ids the
  same way, but nothing there is named after the id, so the collision is
  invisible — left alone.)
- `test/documents_test.dart`, 33 tests in the stage-3 style: restart
  round-trips, the cache copy being gone after an attach, delete removing the
  file, the missing-file prune, and the path-traversal and desktop cases above.
  The picker is never called — the notifier takes a source path, and the store
  takes injected directories.

`docs/PRODUCT_SPEC.md` § Data model was corrected with it: it claimed two Hive
boxes that never existed, and said nothing about the file copies.

(My original recommendation here said to store the copied file's *path*. The fix
correctly did not: storing the name and resolving the container at launch is the
better call, for the iOS reason above. The recommendation has been removed
rather than left to mislead.)

### Re-verification of CR-5 (mobile-code-reviewer, 2026-08-06)

Re-reviewed as the original reviewer, against the four things that could still
have left the user wrong about their own files. Gate run independently:
`flutter analyze` **0 issues** · `flutter test` **295 passing** (294 from the fix
round, plus one I added — below).

- **Persistence and restore.** Index in the shared `settings` box, files under
  `getApplicationDocumentsDirectory()/documents`. `_restore()` returns early
  without writing when the index will not parse, so damaged data is left on disk
  rather than destroyed — the same rule stage 3 set for reminders.
- **Delete.** `removeDocument` drops the entry, deletes the file, and sweeps
  `<temp>/file_picker` for remnants. It deliberately does *not* call the
  plugin's `clearTemporaryFiles()`, which on iOS empties the whole temporary
  directory — including the PDF `PdfExportService` has just handed to the share
  sheet. That restraint is correct and the reasoning is written down where the
  next person will find it.
- **The prune does not eat valid entries.** This was the failure I most wanted
  to rule out, because `_restore()` writes the pruned index back and there is no
  undo. Covered by the fix round for the partial case ("a missing file does not
  take the surviving ones with it") and the no-op case ("an intact index is left
  exactly as written").
- **The id/filename change.** `_storedFileName` whitelists the extension to
  lowercase alphanumerics of eight characters or fewer and otherwise falls back
  to the bare id, so nothing a user named a file can steer where it lands; the
  fix round pins `../../../evil.pdf`. I separately probed the two everyday cases
  the suite did not name — the same original filename attached twice, and
  deleting one of two same-named files — and both hold: distinct ids give
  distinct stored names, and neither overwrites or over-deletes the other.

**One gap found and closed.** The whole reason the index stores a file name
rather than a path — the iOS container UUID changing on every App Store update —
was documented in three places but asserted in none. If it were ever wrong, every
user would lose their entire document list on their next update, silently, on
launch, with the pruned index written back over the good one. I added
`test/documents_test.dart` › "an app update that moves the whole container keeps
everything", which attaches two documents, moves the container to a new absolute
path as iOS does, and checks both survive — with a control that resolving
against the *old* container prunes to nothing, so the assertion cannot pass for
the wrong reason. It passes.

**Verdict on CR-5: genuinely closed.** No regressions found in the surrounding
code; CR-1 to CR-4 and the PDF backstop are all still in place and still
covered.

**One observation, not a defect.** Nothing in the app opens, previews or shares
a stored document — `DocumentsNotifier.pathFor` has no production call site, only
test ones. That was equally true before (the old code stored a path it never
opened), so it is not a regression, and the file copy is still right for delete
semantics and for whatever opens it later. Worth knowing that the tab's value
today is the index and the timeline, not the files.

---

## Minor

**Fixed here:**

- **CR-6** — `_showAddDialog` (`reminders_screen.dart:147`) and
  `_showDocumentDialog` (`documents_screen.dart:88`) created
  `TextEditingController`s that were never disposed, leaking three per dialog
  open. Now disposed via `whenComplete`.
- **CR-7** — `AppStrings.viewSources` was referenced nowhere (stage 3 flagged
  it). Deleted; sources render through `SourcesSection`.
- **CR-8** — the screenshot harness's `_fillUsSeverance` is gone, superseded by
  CR-12 below.

**Handed on:**

- **CR-9** — `explainer_screen.dart:40` wraps a synchronous string match in
  `Future.delayed(500ms)` behind an "analyzing" spinner. It is a fake progress
  indicator on a paid feature. Nothing breaks, but it is half a second of
  invented latency and the honest version is faster.
- **CR-10** — `entitlement_provider.dart:152`, `_grant()` does not await
  `_box.put`. Hive's in-memory write is synchronous so the flag is never lost in
  practice, but the returned future is unhandled and would throw into the void
  if the box were closed.
- **CR-11** — `purchase_service.dart:156`, `restore()`'s completer resolves on
  the first non-pending result on a *broadcast* stream, so an unrelated purchase
  event arriving during the 12-second window would be reported as the restore's
  outcome. Only reachable with two purchases in flight at once; worth a product
  ID or correlation check if this ever gains a second SKU.
- **CR-12** — `uk_calculator_form.dart:1288`, the `else` branch showing
  "Estimated tax (20%)" is unreachable: `taxBreakdown` is null only for the
  under-two-years result, where `estimatedTax` is 0 and the card is not built.
  Dead code that reads like a live fallback.
- **CR-13** — `us_calculator_form.dart:125`, `_updateEstimatedIncome` writes to
  `_incomeToDateController` without `setState`, so the "Based on $X salary over
  ~N months" explanation beside it lags a frame behind the figure it explains.

---

## Decision: PDF export and non-Latin-1 characters

Stage 3 handed this over: `AppStrings.calculatorDisclaimer` is shared between
the UI and the exported PDF, so a copy edit is one character away from
corrupting a paid export, and asked 4a to choose between embedding a Unicode
font and keeping the guard test.

**Decision: keep the guard, do not embed a font, and add a runtime backstop.**

First, what actually happens, measured on `pdf` 3.12.0 rather than assumed.
`PdfType1Font.glyphMetrics` throws on a rune above U+00FF, but `pw.Text` never
lets it get that far — it checks `isRuneSupported`, prints `Unable to find a
font to draw "—" (U+2014) try to provide a TextStyle.fontFallback`, and emits
the glyph as nothing. The document saves normally. So stage 3's characterisation
was right: silent deletion, not a crash.

Separately, and worth writing down because it looks alarming and is not: the
line `Helvetica has no Unicode support see .../Fonts-Management` is printed
unconditionally from an `assert` in `PdfType1Font.create`, once per base-14
font, on every document build regardless of content. It is debug-only noise. It
is *not* a signal that anything was dropped, and chasing it is a dead end.

**Against embedding a font.** Nothing user-entered reaches this document — every
string in it is app copy or a formatted number, so there is no real body of text
needing glyphs Latin-1 lacks. Latin-1 already covers the accented characters a
UK/US English app would plausibly meet. An embedded font is roughly 340KB for
regular plus bold (dart_pdf does not subset), it changes the look of every
document already specified, and it puts an asset load that can throw inside the
paid export path. That trades a hypothetical silent drop for a real new failure
mode.

**What I did instead.** `PdfExportService.toLatin1` now transliterates the
typographic characters this app's copy actually uses (em and en dashes, curly
quotes, ellipsis, bullet, non-breaking space, minus, multiplication sign) and
maps anything still above U+00FF to `?` rather than nothing — a visible mark
beats an invisible hole in a document someone is reading in a meeting. Every
string entering the document goes through it, including the two
`TableHelper.fromTextArray` blocks, which build their own `Text` widgets and
could not use the `_text` wrapper.

The guard test stays, retargeted: it still fails on a non-Latin-1 character in
any string reaching the document, but now says so in terms of "the PDF and the
screen will stop matching" rather than "this will be corrupted", which is the
truth once the backstop exists. Five new tests cover the transliteration table,
Latin-1 passthrough including both currency symbols, the `?` fallback, and an
end-to-end build of a result stuffed with em dashes that asserts dart_pdf never
complains. I verified that last one has teeth by neutering `toLatin1` and
watching three tests fail with the dropped characters named.

---

## Screenshot harness: `05_us` unblocked

`ScreenshotSeed` covered only the UK form, so `USCalculatorForm` came up empty
and the harness filled it by hand — six fields and two date pickers driven
through the real widget tree on a real device. Stage 3 reported that step never
reached a result.

`USCalculatorForm` now seeds itself in `initState` exactly as the UK form has
since stage 1, from three new `ScreenshotSeed` constants (`usAnnualSalary`
$104,000, `usPtoDays` 8, `usSeveranceWeeksPerYear` 2 — the same figures the
harness was typing, so nothing stage 2 specified moves). `_fillUsSeverance` is
deleted; the harness now just asserts the result rendered, with a reason line
pointing at the seed. Same `!kReleaseMode` guard as everything else in
`AppInfo.screenshotMode`, so it cannot reach a release build, and
`test/screenshot_mode_release_guard_test.dart` still pins that.

Stage 7 should be able to run `05_us` on Android now. The other two things stage
3 flagged for stage 7 — capture on Android rather than iOS, and check the md5s
differ — are unchanged by this.

---

## What is good, and worth not regressing

- The `PurchaseStart` / `PurchaseOutcome` split is the right shape for this
  problem and the comment explaining why is on the type, where it will be read.
- `ProTeaser` showing a genuine faded sample rather than a padlock, and the
  free-vs-Pro table putting every number needed to check a payout on the free
  side, are the right calls for an app whose users have just lost their jobs.
- Refusing to invent a price when the store has not answered, and shipping one
  English string to every storefront with no figure in it, is correct and is the
  thing most portfolio paywalls get wrong.
- Restore is reachable from both `/pro` and More → Legal & About without hitting
  a lock first.
- Every figure in the engines carries its source URL and effective date through
  to the PDF, and `statutory_rates_test.dart` fails on a date rather than when
  somebody notices.

---

## Files changed by this stage

- `lib/app.dart` — CR-1
- `lib/providers/entitlement_provider.dart` — CR-1, CR-2
- `lib/features/paywall/screens/paywall_screen.dart` — CR-2
- `lib/features/calculator/widgets/uk_calculator_form.dart` — CR-3
- `lib/features/calculator/widgets/us_calculator_form.dart` — CR-3, CR-4, US seed
- `lib/core/utils/screenshot_seed.dart` — US seed constants
- `lib/services/pdf_export_service.dart` — Latin-1 backstop
- `lib/features/reminders/screens/reminders_screen.dart` — CR-6
- `lib/features/documents/screens/documents_screen.dart` — CR-6
- `lib/core/constants/app_strings.dart` — CR-7
- `integration_test/screenshots_test.dart` — `05_us`
- `test/entitlement_provider_test.dart`, `test/calculator_flow_test.dart`,
  `test/pdf_export_service_test.dart` — coverage for the above

Signing was not touched. `android/key.properties` and
`android/app/keystore/release.jks` are as stage 0 left them.

### Added by the stage-4 fix round (CR-5 + SEC-3)

- `lib/services/document_store.dart` — new
- `lib/features/documents/screens/documents_screen.dart` — persistence, file
  copy, delete-the-file, id collisions
- `lib/models/document.dart` (+ generated) — `filePath` → `storedFileName`
- `lib/main.dart` — resolve the store up front, startup picker-cache sweep
- `test/documents_test.dart` — new, 33 tests
- `docs/PRODUCT_SPEC.md` — § Data model corrected

Signing still untouched.

---

Verdict: PASS
