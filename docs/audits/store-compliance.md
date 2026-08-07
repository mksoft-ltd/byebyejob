# ByeByeJob — store compliance audit (stage 6)

App: **ByeByeJob** · `com.froggyeye.byebyejob` · **v1.1.0+5** · Froggy Eye Ltd ·
iPhone + iPad + Android
Auditor: app-store-review-auditor · Date: **2026-08-07**
Scope: Apple App Review Guidelines + Google Play Developer Programme Policies,
against **both** the code and the actual submission artefacts under
`ios/fastlane/`, `android/fastlane/`, `store_assets/` and the two live store
records (Apple `6757801661`, Play `4974591102219120942`).

This release is an **update to two live, paid listings** and converts both to
free plus a £4.99 non-consumable. That shape — not the code — is where the risk
in this audit sits.

Everything below was verified against the artefact, not against a prior stage's
annotation:

- every field in both fastlane trees was **re-measured in Python** (`len()` on
  the newline-stripped string), not read off the stage-5 self-report;
- every URL in the metadata was **curled**, and the GitHub repo behind the
  privacy URL was queried through the API;
- permissions were **parsed as XML** out of the release merged manifest at
  `build/app/intermediates/merged_manifest/release/processReleaseMainManifest/AndroidManifest.xml`;
- `ITSAppUsesNonExemptEncryption` was read from `ios/Runner/Info.plist` and
  grepped across all of `ios/`;
- the IAP, restore and privacy-link claims in the review notes were traced to
  their call sites in `lib/`;
- **screenshots were opened as images**, not listed;
- the live-serving privacy policy was downloaded and compared against the repo
  copy.

---

## APP REVIEW RESULT

**Approval probability: Medium as it stands / High once the blocker is answered
and the artefact gaps close.**
**Platforms analysed: Apple App Store + Google Play.**

The policy substance is the strongest of the three apps audited in this
portfolio run. The merged release manifest carries **exactly four permissions**
and not one is a runtime permission; the IAP is a native `in_app_purchase`
non-consumable with **no third-party billing SDK**, a Restore reachable on every
launch without first hitting a lock, and **no hardcoded price**; there is no
analytics, crash-reporting or advertising SDK and no HTTP client of the app's
own; `ITSAppUsesNonExemptEncryption` is present and correctly `false`;
`DEVELOPMENT_TEAM` is the current team `696939LPWV` in all three build
configurations; version coherence holds on both stores. The disclaimer story is
genuinely coherent — the same `AppStrings.calculatorDisclaimer` renders on the
UK form, the US form, the comparison screen **and inside the exported PDF**,
with `generalDisclaimer` on onboarding and a fuller notice on the Legal screen.
The Play "No data collected" carve-out is documented with its own binding
condition, and the shipped copy honours it.

**Both blockers are closed, and nothing that remains blocks a binary upload.**

**C-1 — the paid→free conversion re-selling features the paid version already
included — is RESOLVED.** The sales lookup it demanded came back **non-zero (1
Apple unit)**, so the expensive branch was the real one, and a genuine
grandfather path was built rather than the claim being softened. Re-verified
against the code: the mechanism is sound and the one buyer keeps all four Pro
features.

**C-2 — the grandfather check granting Pro on a sandbox receipt, which would
have left App Review unable to reach the paywall or exercise the IAP — is
RESOLVED.** `buildNumberOf` now requires the whole string to parse as an integer,
so the sandbox sentinel `"1.0"` grants nothing while the real buyer's `"4"` still
does. Verified in the code, in the flipped tests, and by running the suite.

**The in-binary copy findings landed in the same rebuild** — H-5 (Terms of
Service), M-2 (termination clause) and M-1 (the silent Reminders screen). These
were the ones stage 7 could never have fixed, and the Terms rewrite went further
than the finding asked.

Counts after two fix rounds: **0 Blockers · 5 High · 4 Medium · 6 Low** — every
remaining item is work stage 7 does anyway (dead privacy URL and the Pages
switch, placeholder captures, fastlane directories, the screenshot headline
before render) or a recorded decision (iPad, countries, at-cap fields).

---

## REJECTION RISKS

| # | Risk | Platform | Policy reference | Severity |
|---|---|---|---|---|
| C-1 | ~~Three of the four Pro features shipped unlocked in the paid v1.0 and are now behind a £4.99 IAP with no grandfather path~~ | Apple | Apple 3.1.1 · 3.1.2(a) | **RESOLVED 2026-08-07** — re-verified, see below |
| C-2 | ~~The grandfather path grants Pro on a sandbox receipt, so App Review cannot reach the paywall or exercise the in-app purchase~~ | Apple | Apple 2.1 (App Completeness) | **RESOLVED 2026-08-07** — re-verified, see below |
| H-1 | Privacy policy URL returns **HTTP 404**. GitHub Pages is **not enabled** on `mksoft-ltd/byebyejob`, and the project is not a git repo | Both | Apple 5.1.1(i) · 1.5 · Play User Data | High |
| H-2 | The URL Apple currently has on file (`raw.githubusercontent.com/…/privacy_policy.md`) returns **200 serving the January 2025 policy** — no IAP section on the release that introduces billing | Apple | Apple 5.1.1 | High |
| H-3 | **All 18 rendered screenshots are "CAPTURE MISSING" placeholder art**; both `raw/` directories hold only `.gitkeep` | Both | Apple 2.3.3 · Play Store Listing | High |
| H-4 | Lead screenshot headline **"What the law says you're owed"** is entitlement framing, and is **false on the US storefront**, where the same rendered set ships and the description's own first line says US law owes you nothing | Both | Apple 2.3.10 · 2.3.1 | High |
| H-5 | In-app **Terms of Service is dated January 2025** and has **no in-app-purchase or refund section at all** on the release that introduces billing | Both | Apple 3.1.1 · Play Payments | High |
| H-6 | **iPad decision was deferred to this stage and is still open.** Device family is `1,2`, the live listing carries 6 iPad screenshots, and `lib/` contains **zero** responsive-layout code | Apple | Apple 2.4.1 · 2.3.3 | High |
| H-7 | `deliver` / `supply` upload directories do not exist on either platform | Both | Publish precondition | High |
| M-1 | The **Reminders screen never tells the user nothing is scheduled** — bell icon, "Add Reminder", "Due Date". Store copy and privacy policy are honest; the app is not | Both | Apple 2.3.1 · product accuracy | Medium |
| M-2 | ToS reserves the right to "terminate or restrict your access to the App at any time, for any reason, without notice" against a paid unlock | Both | Consumer law · Apple 3.1.1 | Medium |
| M-3 | Play en-US title is **exactly 30/30** and iOS en-GB keywords **exactly 100/100** | Both | Console counter risk | Medium |
| M-4 | One rendered screenshot set serves **both locales**; the US storefront's lead frame is a **UK statutory calculation** | Both | Apple 2.3.10 | Medium |
| M-5 | Category moves Utilities→Finance (Apple) and Business→Finance (Play); the Play move surfaces the **Financial features declaration** | Both | Play Financial Services | Medium |
| M-6 | `screens.js` copy rule 1 ("no headline may read as legal advice") is broken by its own headline 01; headline 04 "Know what to do next" sits next to the ASO-banned "KNOW YOUR RIGHTS" framing | Both | Apple 2.3.1 | Medium |
| L-1 | `data_safety_answers.md` cites a merged-manifest path that does not exist | — | Internal accuracy | Low |
| L-2 | Neither store description carries a non-affiliation line, though GOV.UK / ACAS / DOL / IRS all appear in the body | Both | Apple 5.2.5 (precaution) | Low |
| L-3 | `docs/ASO.md` §7 still records the retired `froggyeye-ltd.github.io` and raw `.md` URLs with no "do not use" marker | — | Draft staleness | Low |
| L-4 | `Package.resolved` pins 3 Swift packages to mutable git branches (SEC-5), and **nothing is committed** because the project is not a git repo | Apple | Supply chain | Low |
| L-5 | Countries: 172 live vs the GB+US recommendation — open founder decision | Both | — | Low |

---

## REQUIRED FIXES

### C-1 — The paid→free conversion takes away features people already bought. **Blocker.**

**The problem.** ByeByeJob Pro gates four features. **Only one of them is new in
this release.**

| Pro feature | Vintage | Evidence |
|---|---|---|
| PDF export | **New in 1.1.0** | `lib/services/pdf_export_service.dart` created 2026-08-06; PIPELINE task B3 is titled "build PDF export (Pro feature, **does not exist yet**)" |
| Letter and email templates | **Shipped in paid v1.0** | `lib/features/templates/screens/` directory created 13 Jan 2026; files edited 6 Aug 2026 (gating added, feature not) |
| Offer comparison | **Shipped in paid v1.0** | `lib/features/offer_comparison/screens/` created 13 Jan 2026 |
| Clause explainer | **Shipped in paid v1.0**, and *advertised* | `lib/features/document_explainer/screens/` created 13 Jan 2026, and `docs/ASO.md` §7 records that the **live iOS description sells** *"Analyze settlement agreements and severance letters"* |

So anyone who paid £3.99 (Apple) or £3.59 (Play) for v1.0 installs this update
and finds three features they already own — one of them a headline selling point
of the listing they bought from — behind a new £4.99 paywall. There is **no
grandfather path anywhere in the code**: `grep -rn "grandfather\|legacy\|previouslyPurchased\|paidVersion\|wasPaid" lib` returns nothing, and
`EntitlementController` knows only the store's answer and a local cache flag.

Apple's position on this is settled: you may not remove functionality a customer
has already purchased and re-sell it (Guideline 3.1.1, and 3.1.2(a) on
degrading a paid experience). It is also a straightforward UK consumer-law
problem for a company selling into GB.

**Why this is a Blocker and not a High.** Both the review notes and the Play
sheet state the conclusion as settled fact:

> `ios/fastlane/metadata/review_information/notes.txt`:
> "Version 1.0 sold zero units, so no existing customer loses anything."

For **Play** that claim is grounded — stage 0 read **0 installs** off the live
console, and zero installs means zero buyers. For **Apple it is not grounded by
anything in this repo.** Every source in the pipeline records Apple's **0
ratings**, and ratings are not sales. Nobody has opened App Store Connect →
Sales and Trends. The audit is being asked to certify a statement to App Review
that has not been checked.

The remedy branches, and that is why the check must come **before the binary is
uploaded**, not before the price is flipped:

- **Units = 0** → the claim is true, nothing changes, delete this blocker and
  ship. Expected outcome, and a two-minute lookup.
- **Units > 0** → the build as it stands is non-compliant, and the fix is a
  **code change and a rebuild**: grandfather prior purchasers. The cheapest
  honest mechanism for a StoreKit app is to treat a receipt whose
  `original_application_version` predates `1.1.0` as entitled, and on Play the
  equivalent is a first-run migration that sets `pro_unlocked` when the install
  predates the free conversion.

**Fix**

1. In App Store Connect → **Sales and Trends**, filter to `com.froggyeye.byebyejob`
   for **2026-01-15 to today** and read total units. Record the number in
   `PIPELINE.md`, not just the conclusion.
2. If it is zero, leave the review notes as written.
3. If it is not zero, stop, hand back to stage 1 for a grandfather path, and
   **rewrite the sentence in `notes.txt`** — App Review will check a claim like
   that against their own data, and being caught overstating it costs far more
   than the paragraph is worth.
4. Either way, soften the assertion to what is provable. "Play reports 0 installs
   and the App Store reports N units sold" is a stronger sentence than "sold zero
   units" precisely because it shows the work.

Platform: Apple (Play is clear on the evidence already gathered).

**RESOLUTION (stage-6 fix round, flutter-architect, 2026-08-07).**

**Step 1 of the fix was carried out and it did not come back zero.** App Store
Connect → Sales and Trends, lifetime, `com.froggyeye.byebyejob`: **1 unit sold
on the App Store.** Play remains **0 installs**. So the branch this finding
called "the build as it stands is non-compliant" is the branch we are on, and
the grandfather path has been built rather than the claim being softened.

**The mechanism.** `lib/services/grandfather_service.dart` +
`lib/services/app_receipt.dart`. On launch, before the app talks to the store,
`EntitlementNotifier.init()` reads the App Store receipt already on the device
via the plugin's own `SKReceiptManager.retrieveReceiptData()`, parses
`original_application_version` (receipt attribute 19) out of the PKCS#7
payload in pure Dart, and grants Pro permanently when it is below
`AppInfo.firstFreeBuildNumber` (**5**, the first free build). On iOS that field
is `CFBundleVersion` at first download, so builds 1–4 — every paid one — grant.

Properties, against the four this finding implied:

| Requirement | How it is met |
|---|---|
| On-device only | A file read of `Bundle.main.appStoreReceiptURL`. No network call, and deliberately **no** `startRefreshReceiptRequest`, which can raise an App Store sign-in sheet |
| Silent | Nothing renders, nothing goes busy, the paywall never spins on it |
| Runs once | A settled answer writes `grandfather_checked` to the `settings` box. An *unresolved* one deliberately does not, so a receipt that happened to be missing on one launch cannot deny the buyer forever |
| Fail-safe | Every failure path — no receipt, unreadable receipt, non-DER bytes, missing field 19 — grants nothing and throws nothing |
| Apple only | Guarded by `Platform.isIOS` before any StoreKit call. Play sold zero units and has no receipt equivalent |

The grant is written to the same Hive `settings` box as a purchase but tagged
`pro_source = grandfathered_paid_v1`, distinguishable from `purchase`, so a
support question or a later release can tell a gift from a sale.

**Restore also works for this user, and that is not incidental.** StoreKit will
tell a v1.0 buyer there is no *in-app purchase* to restore, because there never
was one. `EntitlementNotifier.restore()` therefore re-runs the receipt check
after the store answers — `restorePurchases()` has just made StoreKit refresh
the receipt, so it is the best moment in the app's life to look — and it
ignores the cached answer, because a user who taps Restore has explicitly
asked. Verified by test, not by reading: *"Restore rescues the buyer when the
silent check has already failed"* and *"re-asks even after a cached 'not
eligible'"*.

**~~Documented consequence: sandbox and TestFlight see Pro unlocked.~~
SUPERSEDED — this was wrong, and it became Blocker C-2.** See the C-2
resolution below: mapping the sandbox `"1.0"` string to build 1 would have
granted Pro to App Review. Only a bare integer counts as a build number now,
so sandbox and TestFlight correctly see the locked state.

**The signature is not verified**, on purpose: doing so means shipping Apple's
root and a full PKCS#7 chain walk to protect a £4.99 unlock that the person in
question has already paid for once, and a forged receipt buys an attacker
nothing that sideloading would not.

**The review notes were rewritten to the truth.** The sentence this finding
quoted is gone from all three places that carried it
(`ios/fastlane/metadata/review_information/notes.txt`,
`store_assets/store_listing/review_notes_full.txt`,
`android/fastlane/data_safety_answers.md`). The shipped ASC notes now read:

> Version 1.0 sold one unit on the App Store and none on Google Play; that
> customer keeps everything automatically, because on launch the app reads
> original_application_version from the on-device App Store receipt and
> permanently unlocks Pro when it predates build 5.

That field re-measured at **3940 / 4000** characters after the rewrite.

**Tests: 29 added, suite 294 → 323 passing.**
`test/grandfather_service_test.dart` (16) fakes the receipt layer and covers
grant at builds 1–4, no grant at 5/6/12/100, the sandbox `"1.0"` string,
malformed and truncated and non-base64 receipts, a missing field 19, a reader
that throws, and that **no StoreKit call is made at all** when the platform is
not iOS. `test/entitlement_grandfather_test.dart` (13) covers the grant through
the real notifier, its persistence and `pro_source` tag, the run-once cache,
that an *unresolved* answer is not cached, that an existing purchase is never
overwritten, and both Restore paths. The fixture in
`test/support/fake_receipt.dart` encodes a genuine PKCS#7 container — decoy
content type, certificate blob, signer infos — so the parser has to navigate,
and carries attribute 3 (`application_version`) alongside 19 so a parser that
grabbed the wrong field is caught rather than looking correct.

**One defect found and fixed while doing this**, worth recording because it
would have shipped: caching the "not applicable" answer on non-Apple platforms
put a Hive write on the launch path of *every* build of the provider, and a
real Hive write started under `flutter_test`'s fake clock never finalises —
`test/pro_gate_test.dart` hung outright on its first test, with `flutter
analyze` still clean. The platform branch now returns `notApplicable` and
writes nothing, which is the better design anyway. Pinned by a regression
assertion that the box is empty after an Android-path init.

Gate for this round: `flutter analyze` **0 issues** · `flutter test` **323
passing, 0 failing** · `flutter build ios --debug --no-codesign` **OK**.
Signing untouched, paywall UX unchanged.

**RE-VERIFICATION BY THE ORIGINAL AUDITOR (2026-08-07). C-1 is closed. It is
closed properly, and the mechanism was checked against the code rather than the
note above.** What I confirmed independently:

- **The plugin API is real and is the right one.**
  `SKReceiptManager.retrieveReceiptData()` exists in
  `in_app_purchase_storekit`; its native side is a read of
  `Bundle.main.appStoreReceiptURL`, base64-encoded. **Not** calling
  `startRefreshReceiptRequest` is the correct call — that one can raise an App
  Store credentials sheet, and a silent launch-path check must never do that.
- **The deployment-target argument holds and matters.**
  `AppTransaction.originalAppVersion` is iOS 16+, `IPHONEOS_DEPLOYMENT_TARGET`
  is **13.0**. The StoreKit-2 route would have silently excluded a v1.0 buyer
  still on iOS 13–15 — precisely the customer the fix exists for. Choosing the
  receipt parse over a Swift addition was right, not merely convenient.
- **The DER walk is sound.** I read `app_receipt.dart` line by line. It rejects
  high-tag-number form, indefinite length, >4-byte lengths and any length
  running past its limit; `children()` cannot spin on a zero-length element
  because the header is always ≥2 bytes; every failure path returns null. It
  finds the encapsulated content **by OID** (`1.2.840.113549.1.7.1`) rather than
  by position, and reads the inner `UTF8String` of attribute **19**, which is
  the correct field. The comment identifying it as `CFBundleVersion` rather than
  `CFBundleShortVersionString` is also correct — and it is what makes the fix
  work, because v1.0 shipped as `1.0.0+4`, so the real buyer's receipt carries
  `"4"`.
- **Not verifying the signature is the right trade-off**, and it fails *open* in
  the direction that protects the customer. Correct for this threat model.
- **The one buyer genuinely keeps all three features.** `_grant()` writes
  `pro_unlocked` and sets `isPro: true` on the single entitlement flag every Pro
  surface reads, so templates, offer comparison and the clause explainer all
  unlock — plus PDF export, which they never paid for. Generous in the right
  direction.
- **The caching discipline is exactly right**: `grant` and `notEligible` are
  settled and cached; `undetermined` is deliberately not cached, so a receipt
  missing once cannot lock the buyer out forever; `notApplicable` writes nothing.
- **Restore re-running the check is necessary, not decorative** — a v1.0 buyer
  has no IAP transaction for StoreKit to return.
- **The review-notes sentence is now truthful.** The shipped text names the
  actual number and the mechanism. The three surviving "zero units" strings in
  the repo all refer to **Play**, where it is accurate.

**But the fix introduced a new Blocker. See C-2 immediately below.**

---

### C-2 — The grandfather path hands Pro to App Review, so the IAP cannot be reviewed. **Blocker.**

**The problem.** `AppReceipt.buildNumberOf` takes the leading dot-separated
component:

```dart
final head = originalAppVersion.trim().split('.').first;   // "1.0" → "1"
```

So the sandbox value `"1.0"` becomes build **1**, and `1 < 5` is
`GrandfatherOutcome.grant`. This is not an oversight — it is enshrined in
`test/grandfather_service_test.dart:136`:

> `test('sandbox and TestFlight report "1.0", and that grants', …)`
> "Documented consequence, not an accident … **Acceptable — the alternative is
> refusing the real buyer this exists for.**"

and in the resolution note above as *"It has no effect on production."*

**Both statements are wrong, and in the same way.**

**The rationale rests on a false dichotomy.** The choice is presented as "grant
on `1.0` and lose the sandbox, or refuse `1.0` and lose the real buyer." There is
no such trade-off. **The real buyer's receipt says `"4"`, not `"1.0"`.**
ByeByeJob's `CFBundleVersion` is `$(FLUTTER_BUILD_NUMBER)`, and the only build
ever released to the App Store was `1.0.0+4` — a bare integer. A **dotted**
value is not an ambiguous case that might be a genuine customer; it is the
StoreKit sandbox sentinel. Refusing it costs the real buyer nothing whatsoever.

**"No effect on production" mistakes the gate for the destination.** App Review
is not production, and App Review is where this fires:

1. The reviewer installs the build. The receipt present is a **sandbox** receipt
   reporting `"1.0"` → build 1 → `grant`, written permanently to
   `grandfather_checked`.
2. `paywall_screen.dart` branches `if (entitlement.isPro) const _AlreadyUnlocked()
   else …`. With Pro granted the reviewer sees only **"Pro is active"** — there is
   **no buy button, no restore button and no free-vs-Pro table** on the screen.
3. The reviewer therefore **cannot exercise `com.froggyeye.byebyejob.pro` at
   all.** Per house convention the first non-consumable is attached to the
   version and reviewed with it, so the product returns "Developer Action
   Needed" and the version draws **Guideline 2.1 — App Completeness** ("we were
   unable to review the in-app purchase").
4. **It is not recoverable by the reviewer.** Deleting and reinstalling yields
   the same sandbox receipt and the same grant.
5. The review notes actively hand the reviewer a test script for a paywall that
   will never appear — *"Export PDF below it is locked and opens the paywall"* —
   so the submission contradicts itself on the exact feature under review.

**Expected cost is higher than the finding it came from.** C-1 was a
post-approval exposure affecting one customer. C-2 is a pre-approval blocker
affecting the reviewer with near-certainty, and it costs a full review cycle on
an app that has already waited seven months for an update.

**Fix — small, precise, and it costs the real buyer nothing.** Grant only when
`original_application_version` parses as a **bare integer** below
`AppInfo.firstFreeBuildNumber`. A value containing a `.` is a sandbox/TestFlight
receipt and must not grant:

```dart
static int? buildNumberOf(String originalAppVersion) {
  final trimmed = originalAppVersion.trim();
  // A dotted value is the StoreKit sandbox / TestFlight sentinel ("1.0"),
  // never a real ByeByeJob receipt: CFBundleVersion has only ever been a
  // bare integer (1.0.0+4 → "4"). Granting on it would unlock Pro for App
  // Review and leave the reviewer unable to reach the paywall at all.
  final value = int.tryParse(trimmed);
  if (value == null || value < 0) return null;
  return value;
}
```

Then flip `test/grandfather_service_test.dart:136` to assert
`GrandfatherOutcome.notEligible` for `"1.0"` and rewrite its comment, and drop
the now-wrong `buildNumberOf('1.0') == 1` / `buildNumberOf('1.0.0') == 1`
expectations at lines 82–83. Returning `null` (→ `undetermined`) rather than
`notEligible` is also acceptable and marginally safer, since it leaves the
question open rather than caching a "no" — but either is fine, because a
sandbox install is never the real buyer's device.

**What is *not* affected, so nobody over-corrects:** the screenshot capture is
unharmed. `06_pro` is captured on **Android** (stage 3's simulator finding),
where `evaluate()` returns `notApplicable` before any StoreKit call, and
`SCREENSHOT_LOCKED=true` pins the locked state regardless.

Platform: Apple.

**RESOLUTION (stage-6 fix round 2, flutter-architect, 2026-08-07).**

**The finding is accepted in full, including that my recorded rationale was
wrong and checkable.** `ios/Runner/Info.plist` sets
`CFBundleVersion` to `$(FLUTTER_BUILD_NUMBER)`, which is the integer after the
`+` in `pubspec.yaml`. It has only ever been `4` and now `5`. So the real
buyer's receipt reads `"4"`, refusing dotted values costs them nothing, and the
"it would refuse the real buyer" justification I wrote never applied to this
app. I verified the plist rather than taking the finding's word for it.

**The fix.** `AppReceipt.buildNumberOf` was taking the leading dot-separated
component; it now requires the whole trimmed string to parse as a non-negative
integer:

```dart
static int? buildNumberOf(String originalAppVersion) {
  final value = int.tryParse(originalAppVersion.trim());
  if (value == null || value < 0) return null;
  return value;
}
```

`"4"` → 4 (grant). `"1.0"`, `"1.0.0"`, `"4.0"`, `"0.9"`, `"v4"`, `""` → null →
`undetermined` → **no grant**. Nothing else in the mechanism changed: the same
plugin API, the same DER walk, the same fail-safe and run-once behaviour.

**App Review now sees what the review notes describe.** A sandbox receipt
yields no grant, so the reviewer gets the paywall, a live "Unlock Pro" button
and a working Restore — the five-step script in
`review_information/notes.txt` is exercisable end to end. The ASC notes needed
no rewrite: they describe the mechanism as "unlocks Pro when it predates build
5", which is now literally true and was the aspiration before.

**The sandbox/TestFlight consequence note is inverted, everywhere it appeared.**
Testers on TestFlight now **correctly see the locked state**, the same as a
production install. Corrected in the C-1 resolution above (struck, not deleted,
so the wrong claim is not silently rewritten), `docs/PRODUCT_SPEC.md`,
`grandfather_service.dart`'s class doc and `PIPELINE.md`.

**Tests.** The sandbox case flipped from grant to no-grant and now carries the
Guideline 2.1 reason. Added a loop over `"1.0"`, `"1.0.0"`, `"4.0"`, `"0.9"` —
`"4.0"` and `"0.9"` are there because a rule that only special-cased the
literal `"1.0"` would pass the first two and fail these. `buildNumberOf`'s unit
test now pins `"4"`/`" 4 "`/`"12"` as accepted and every dotted form as
refused. The parser test that reads `"1.0"` out of a receipt was **kept and
annotated**: `originalAppVersionFromBase64` still returns the field verbatim,
and keeping the parse separate from the policy is what let this change be three
lines in one function.

**Also carried in this rebuild** (in-binary copy stage 7 cannot reach):

- **H-5 — Terms of Service.** `assets/legal/terms_of_service.md` rewritten and
  redated to August 2026. New **Purchases** section: what is free versus paid,
  that ByeByeJob Pro is a one-time non-consumable and not a subscription, that
  **Apple and Google take the payment and we never see card details**, that the
  price shown is the storefront's, where Restore lives and that it needs no
  purchase to reach, that no account is required, and a **Refunds** section
  pointing at `reportaproblem.apple.com` and Play's account page with UK/EU
  statutory rights preserved. It also carries a plain-English paragraph telling
  a pre-conversion buyer they keep those features at no further cost, that it
  happens automatically, and what to do if it does not. Only one copy of this
  file exists (unlike the privacy policy) — verified with `find`.
- **M-2 — the termination clause.** *"terminate or restrict your access to the
  App at any time, for any reason, without notice"* is gone. Termination is now
  tied to unlawful or harmful use, is limited to "no wider than the problem
  requires", and states outright that **a bought ByeByeJob Pro remains yours**.
  Two neighbouring clauses were closed the same way, because the old wording
  could be reached through either: **Updates to the App** now says a paid
  feature will not be taken away by an update, and **Changes to Terms** says
  changes are not retroactive to a completed purchase and will not be used to
  withdraw paid functionality. A non-excludable-liability carve-out was added
  to Limitation of Liability, and Governing Law now preserves mandatory
  consumer protections.
- **M-1 — the Reminders screen now admits nothing is scheduled.** New
  `AppStrings.remindersNoAlertsNote`: *"These dates live in this app only.
  ByeByeJob does not send notifications or alerts, so check back here."* It
  renders in an `info`-toned card in **both** states — the empty state and the
  top of the populated list — because a user who has saved a date never sees
  the empty state again, which is the half that was easy to miss. The
  `Icons.notifications_none` bell is replaced with `Icons.event_note`: the bell
  *was* the promise. The empty-state heading changed from "No reminders set" to
  "No dates saved yet" and its body no longer uses the word "reminders" as a
  verb. Two widget tests pin the note in both states and assert the bell icon
  is absent.

Gate for this round: `flutter analyze` **0 issues** · `flutter test` **326
passing, 0 failing** (was 323) · `flutter build ios --debug --no-codesign`
**OK**. Signing untouched, paywall UX unchanged.

**RE-VERIFICATION BY THE ORIGINAL AUDITOR (2026-08-07). C-2 is closed. Nothing
remaining blocks a binary upload.** Checked against the code and by running the
suite myself, not against the note:

- **`buildNumberOf` is now `int.tryParse` on the whole trimmed string**, no
  `split('.')`. Read in `lib/services/app_receipt.dart`.
- **A null maps to `undetermined`, not `notEligible`** — which is the safer of
  the two options offered, because it caches nothing. A sandbox device re-reads
  the receipt each launch (one file read, no store call) instead of recording a
  permanent "no" that could theoretically outlive a receipt problem.
- **The real buyer still grants.** `test/grandfather_service_test.dart` pins
  build 4 → `grant` explicitly ("they paid £3.99 for these features") and loops
  1–4 → `grant`, 5 → `notEligible`, 6/12/100 → `notEligible`.
- **The sandbox case is inverted and generalised.** The test is renamed *"the
  sandbox '1.0' string grants nothing — App Review runs on it"* and now expects
  `undetermined`; the loop over `"1.0"`, `"1.0.0"`, `"4.0"`, `"0.9"` is the right
  instinct — `"4.0"` is exactly the value a fix that special-cased the literal
  `"1.0"` would still have granted on.
- **Parse and policy are correctly kept separate.** `originalAppVersionFromBase64`
  still returns the field verbatim and the test saying so was kept and annotated.
  That separation is why this was a three-line change in one function.
- **The disclosure strings are genuinely rendered, not merely declared.**
  `AppStrings.remindersNoAlertsNote` has a real consumer at
  `reminders_screen.dart:337` and is pinned by two widget tests covering the
  empty state *and* the populated list — the second is the one that matters,
  since a user who has saved a date never sees the empty state again. One test
  also asserts the bell is gone. This is the check that has caught
  declared-but-unused constants on sibling apps, and it passes here.
- **The Terms of Service exceed what H-5 and M-2 asked for.** Redated to August
  2026; the Purchases section covers non-consumable status, storefront pricing,
  Apple/Google as payment processor, Restore's location and that it needs no
  purchase to reach, plus refund routes with UK/EU statutory rights preserved.
  It also explains the grandfather path to the buyer in plain English with an
  email fallback. The termination clause now carves out the paid unlock, and the
  same hole was closed in *Updates to the App* and *Changes to Terms* — which I
  had not asked for and which is the right instinct. `find` confirms a single
  copy of the file, so there is no drift risk.
- **Gate re-run independently:** `flutter analyze` → **No issues found**;
  `flutter test` → **All tests passed, 326**. Matches the reported numbers.
- **Metadata re-measured after the rewrites:** **no over-length field** on either
  store or locale; ASC review notes **3940 / 4000**; the two known at-cap fields
  (Play en-US title 30/30, iOS en-GB keywords 100/100) are unchanged and their
  fallbacks still stand (M-3).

**One Low residual, not blocking (recorded as L-6).** The *More* list entry that
leads to the screen still uses `Icons.notifications` with the description "Track
important dates" (`lib/core/router/app_router.dart:175-177`) — a bell one tap
before a screen that now says it will never ring. The destination carries the
disclosure in both states, so the user cannot miss it; worth a one-line change
whenever the file is next open, not worth a rebuild.

---

### H-1 — The privacy policy URL is dead, and enabling it takes two actions, not one

Curled 2026-08-07:

| URL | Result |
|---|---|
| `https://mksoft-ltd.github.io/byebyejob/privacy_policy.html` | **404** |
| `https://mksoft-ltd.github.io/byebyejob/` | **404** |
| `https://froggyeye.com` | 200 |
| `https://raw.githubusercontent.com/mksoft-ltd/byebyejob/refs/heads/main/privacy_policy.md` | 200 — see H-2 |

That 404 URL is filed in **four places**: `lib/core/constants/app_info.dart:22`
(compiled into the binary, launched by the paywall's Privacy Policy button at
`lib/features/paywall/screens/paywall_screen.dart:452`),
`ios/fastlane/metadata/en-GB/privacy_url.txt`,
`ios/fastlane/metadata/en-US/privacy_url.txt` and
`android/fastlane/data_safety_answers.md:55`. They agree with each other, which
is better than the sibling app managed — they are just all pointing at nothing.

The state of the repo, read through the GitHub API rather than assumed:

```
repos/mksoft-ltd/byebyejob → {"default_branch":"main","has_pages":false,
                              "private":false,"size":1,
                              "pushed_at":"2026-01-14T13:55:49Z"}
repos/mksoft-ltd/byebyejob/pages    → 404 Not Found
repos/mksoft-ltd/byebyejob/contents → ["privacy_policy.md"]
```

Three things follow that the pipeline notes do not say:

1. **The repo already exists and is not empty.** It holds one file, pushed the
   day before the App Store release. `gh repo create` will fail and a naive
   `git push` will be rejected as non-fast-forward. Stage 7 needs
   `git init` → `git remote add` → `git fetch` → push (or a deliberate
   `--force` after checking that the only thing being overwritten is the stale
   policy).
2. **`/Users/kevinlam/projects/redundancy_toolkit` is not a git repository at
   all** — `git status` returns *"fatal: not a git repository"*. Nothing has ever
   been committed, including `Package.resolved` (see L-4).
3. **Pages is off.** `has_pages: false`. Pushing `privacy_policy.html` will not
   make the URL resolve on its own; Settings → Pages → deploy from `main` /
   root is a separate click that is easy to skip because the push "succeeded".

**Fix.** `git init` the project, wire the existing `mksoft-ltd/byebyejob` remote,
push (including `privacy_policy.html` at the repo root), **enable GitHub Pages**,
then re-curl until the `.html` URL returns 200 **and** `diff` the served body
against the repo copy — Pages will happily serve a stale build or a themed 404
with a 200 status.

No rebuild is required: the URL in the binary is already correct, it just needs
something behind it. Platform: both.

---

### H-2 — The URL Apple has on file today serves an 18-month-old policy

`raw.githubusercontent.com/mksoft-ltd/byebyejob/refs/heads/main/privacy_policy.md`
returns **200** — this is the URL `docs/ASO.md` §7.5 records as the one filed on
the live Apple listing. It serves 1,961 bytes of the **January 2025** policy.
That document:

- says **"Uploaded documents"** — the exact phrase SEC-4 removed from the new
  policy because "upload" in a privacy document contradicts a Data-Not-Collected
  label;
- states **"We do not collect, store, or transmit any personal data"** as an
  absolute, which is the wording the stage-4b condition forbids now that the
  binary carries Play Billing;
- contains **no in-app-purchase section of any kind**, on the release that
  introduces billing;
- predates the attached-documents feature, the key-dates persistence and the
  PDF export.

So there are currently two live-ish URLs with different content and different
failure modes: the one Apple has on file works and is wrong, and the one the
binary uses is right and does not work. If stage 7 pushes the new files but
leaves Apple's **Privacy Policy URL** field pointing at the raw `.md`, the
reviewer opens a policy that contradicts the binary they are testing.

A second, independent reason to move off the raw URL: it serves `text/plain`.
A raw Markdown blob renders as unstyled plaintext in iOS Safari and is a known
first-submission rejection cause under 5.1.1 — the house convention permits it,
but the rendered Pages HTML is strictly better and it already exists.

**Fix.** Make the Pages `.html` URL canonical everywhere: update the **Privacy
Policy URL field in App Store Connect** (it is a console field, `deliver` will
carry `privacy_url.txt` but the *live* record currently holds the old value) and
the **Play Console privacy policy field** (`supply` cannot upload it). Then
either delete `privacy_policy.md` from the repo root or replace its contents with
the current text, so the raw URL cannot serve a contradiction to anyone who has
the old link. Platform: Apple primarily, Play for the console field.

---

### H-3 — The entire screenshot set is placeholder art

All 18 frames under `store_assets/screenshots/out/{android,ios67,ios69}/` are
"CAPTURE MISSING" cards. Both raw directories are empty:

```
store_assets/screenshots/raw/android/  → .gitkeep only
store_assets/screenshots/raw/ios/      → .gitkeep only
```

They are full-size (1080×1920, 1290×2796, 1320×2868), correctly named and
650–935 KB each, so they look finished in `ls`. Opened as images, `01_result.png`
renders a card reading **"CAPTURE MISSING · Calculator — UK result ·
run: --dart-define=SCREENSHOT_MODE=true"** followed by the framing spec and the
path `raw/android/01_result.png`. `06_pro.png` does the same for the paywall.
Uploading these is an Apple 2.3.3 and a Play listing rejection: they show build
instructions.

This is a known stage-7 item and stage 7 closes it, so it is High rather than
Blocker — but two things about *this* app's capture make it more than a
formality:

- **Stage 3 found that iOS simulator capture returns the launch screen** and
  recommended capturing on Android. Plan for that; do not discover it at upload.
- **Two frames need a second run.** `06_pro` requires
  `--dart-define=SCREENSHOT_LOCKED=true` to catch the paywall pre-purchase,
  while `01`–`05` need the unlocked run. One capture pass will silently leave
  `06_pro` as a placeholder.
- **Stage 3 also reported that two of stage 2's specs ask for elements 1,200px
  apart on an 852px screen.** `screens.js` has since been rewritten to
  acknowledge this (`01` carries the totals, `02` carries the sources and the
  guidance line). Verify the harness matches the current spec before blaming the
  capture.

The harness itself is clean on the two things that usually go wrong here:
there is **no fabricated price literal** in `integration_test/screenshots_test.dart`,
and `AppInfo.screenshotMode` is guarded by `!kReleaseMode &&`
(`lib/core/constants/app_info.dart:47`), pinned by
`test/screenshot_mode_release_guard_test.dart`. Platform: both.

---

### H-4 — The lead screenshot headline claims a legal entitlement, and is false in the US

`store_assets/screenshots/screens.js:31`:

```js
headline: 'What the law says you’re owed',
```

Two problems, and the file argues against itself on both.

**It is advice framing.** `screens.js:12-14` states the rule: *"Never advise. …
No headline may read as 'what you should accept' or as legal advice."*
`docs/ASO.md` §7 lists *"Know exactly what you're owed"* as one of the four
violations that got the live v1.0 copy condemned. "What the law says you're owed"
is a stronger version of the same claim — it asserts a determination of legal
entitlement, while the app's own disclaimer on that very screen says *"This is an
estimate for guidance only … does not constitute legal or financial advice."*

**It is false on the US storefront.** `window.BBJ_PLATFORMS` renders **one set**
per device size, with no locale dimension — the same PNGs ship to en-GB and
en-US. So the US listing gets a lead screenshot saying "What the law says you're
owed", over a UK statutory redundancy result, directly above a description whose
opening sentence is:

> "There is no federal severance minimum. Nothing in US law says your employer
> owes you a payout at all."

A listing that contradicts itself between the screenshots and the description is
the exact shape reviewers act on under 2.3.10, and the contradiction here is on
the single most load-bearing claim in the product.

**Fix.** Rewrite headline 01 to describe the calculation rather than the
entitlement — *"Statutory redundancy, worked out line by line"* or *"Every figure,
with the rule behind it"* — and re-render before capture, so the placeholder
replacement and the copy fix land in one pass. Then either split the set per
locale (put `05_us` first on en-US) or keep headline 01 regime-neutral. See also
M-4 and M-6. Platform: both.

---

### H-5 — The in-app Terms of Service predates the purchase it now governs

`assets/legal/terms_of_service.md` is dated **"January 2025"** and was last
modified **14 January 2026** — it has not been touched by any stage of this
pipeline. It is reachable in the shipping build at More → Legal & About → Terms
of Service (`lib/features/legal/screens/legal_screen.dart:83-90`).

It contains **no purchase, pricing, refund, restore or entitlement section at
all.** The release that introduces billing ships an in-app agreement that never
mentions that anything can be bought. It also still describes the app as it was
before the paid→free conversion, the PDF export and the attached-documents
feature.

This is the same defect SEC-4 found and fixed in the privacy policy — one file
across in the same directory, missed because the fix was scoped to "the privacy
policy" rather than "the legal documents".

To be precise about severity: Apple **mandates** an EULA link only for
auto-renewable subscriptions (3.1.2(c)), and this is a one-time non-consumable,
so this is not an automatic 3.1.2(c) rejection. It is High because App Review
does open in-app terms on a 3.1.1 pass, and because an agreement that
contradicts the product is a live consumer-law exposure for a UK company
selling to UK consumers.

**Fix.** Add to `assets/legal/terms_of_service.md`: an **In-app purchases**
section naming `com.froggyeye.byebyejob.pro`, stating it is a one-time
non-consumable and not a subscription, that the calculator is free and stays
free, that billing and refunds are handled by Apple / Google under their terms
(with the refund routes named), and that Restore Purchase re-grants the unlock on
a reinstall. Correct the date to August 2026. Bundled asset — this is a code
change and needs a rebuild, so do it in the same round as anything C-1 requires.
Platform: both.

---

### H-6 — iPad: the decision `screens.js` deferred to this stage

`store_assets/screenshots/screens.js:141-142` says:

```js
// No iPad set until iPad support is confirmed at stage 6; the app has not been
// laid out or tested for it.
```

That is this audit's call. Here is the state, then the call.

**iPad is already declared, and already live.** `TARGETED_DEVICE_FAMILY = "1,2"`
in **all three** Runner build configurations (`project.pbxproj:453`, `:583`,
`:636`), `UISupportedInterfaceOrientations~ipad` is present in `Info.plist`, and
the live App Store record carries **6 iPad screenshots** from v1.0.

**The app has had no responsive-layout work whatsoever.** Across all of `lib/`:

```
grep -rn "maxWidth|LayoutBuilder|MediaQuery.of(context).size.width|ConstrainedBox|BoxConstraints" lib
→ 0 matches
```

Every screen is an unconstrained `ListView`. On a 13" iPad each form field and
result card stretches the full ~2,000pt width.

**The call: keep iPad, do not shoot a new set, do not remove the device family.**

- **Removing `2` from the device family is the worst option.** It is a live app
  with iPad installs possible; dropping a device family strands those users on
  the last compatible build and reads to Apple as a capability regression on an
  update. Never worth it to dodge a screenshot slot.
- **Shooting a fresh iPad set would make the listing worse, not better.** With
  no width constraints anywhere, honest 2064×2752 captures would show stretched
  phone layouts. The v1.0 iPad shots already on file are of the same app, and
  App Store Connect **retains existing screenshots for a version update** unless
  they are replaced — so submission is not blocked.
- **Accept the 2.3.10 residue and log it.** The retained iPad shots predate
  stage 2's icon replacement and colour-token corrections. The screens
  themselves are structurally unchanged, so this is a stale-but-not-false set.
  It is the cheapest correct answer for this release.

**Fix.** Record the decision in `screens.js` (replace the deferral comment) and
in `PIPELINE.md`. Stage 7 must **not** clear the iPad slots in App Store
Connect. Add "constrain content to a max width and shoot an iPad set" to the
v1.2 backlog — it is a genuine quality gap, just not one worth blocking a
paid→free conversion on. Platform: Apple.

---

### H-7 — fastlane has nothing to upload

`deliver` reads `ios/fastlane/screenshots/<locale>/` — **the directory does not
exist**. `supply` reads
`android/fastlane/metadata/android/<locale>/images/{phoneScreenshots,featureGraphic.png,icon.png}`
— **those do not exist either**; both locale directories hold only the text
files.

The art itself is present but in the authoring location: `store_assets/branding/`
has `play_icon_512.png` and `feature_graphic.png` (the 512 icon is the one that
is usually missing — it is here). The rendered frames are in
`store_assets/screenshots/out/`, currently placeholders per H-3.

**Fix.** After capture, sync art into the fastlane paths as part of the same
step. Platform: both.

---

## MEDIUM

### M-1 — The app never tells the user that nothing will remind them

The store copy is scrupulous about this. `en-GB/description.txt:23` says *"Key
dates, kept as a list in the app"*; `privacy_policy.md` has a **Key dates**
section saying outright *"ByeByeJob does not schedule notifications or alerts"*;
the review notes shout **"NOTHING SCHEDULES A NOTIFICATION"**; and the copy audit
confirmed zero "remind/alert/notify" hits in customer-facing fields.

**Inside the app, none of that is said.** The user sees a `Icons.notifications`
bell in the More list labelled "Reminders — Track important dates"
(`lib/core/router/app_router.dart`), a screen titled "Reminders", a floating
"+", a dialog headed **"Add Reminder"** with a **"Due Date"** picker, and cards
listing future dates. Every affordance says notification. The only statement to
the contrary is a **Dart doc comment** at
`lib/features/reminders/screens/reminders_screen.dart:32` that no user will ever
read.

This is not a rejection trigger — the store copy carries the honest version, so
metadata accuracy holds. It matters because of who this app is for. Someone who
has just been made redundant types in the date their consultation period ends or
the deadline to sign a settlement agreement, sees the app accept it as a
"reminder", and is not reminded. That is a one-star review and, for a tribunal
deadline, a real harm.

**Fix.** One line of text on the empty state and under the date picker: *"This is
a list you keep — ByeByeJob does not send notifications."* Cheap, and it converts
the pipeline's most carefully-defended honesty position from something only the
store text knows into something the user knows. Bundle with H-5's rebuild.

### M-2 — The ToS termination clause is wrong for a paid product

`assets/legal/terms_of_service.md`: *"We reserve the right to terminate or
restrict your access to the App at any time, for any reason, without notice."*
That is boilerplate for a free service. Against a £4.99 non-consumable sold to UK
consumers it is an unfair term, and it directly contradicts the paywall's own
promise (`paywall_screen.dart`) that *"The calculator is never taken away"*. Fix
alongside H-5: carve the purchased unlock out of the termination right.

### M-3 — Two fields sit exactly on their cap

Re-measured independently in Python (newline stripped), **0 fields over cap**
across both stores and both locales. The stage-5 self-report is accurate. Two
have no headroom at all:

| Field | Used / cap |
|---|---|
| Play en-US `title` | **30 / 30** |
| iOS en-GB `keywords` | **100 / 100** |
| iOS en-US `subtitle` | 29 / 30 |
| Play en-GB `short_description` | 79 / 80 |
| iOS en-GB `description` | 3991 / 4000 |
| ASC review notes | 3979 / 4000 |

Fallbacks are recorded and correct: Play en-US title →
`ByeByeJob: Severance Pay Tax` (28); iOS en-GB keywords → drop the trailing
`,exit` (95). Console counters occasionally disagree with `len()` on ampersands
and commas — have both to hand.

### M-4 — One screenshot set, two locales

`window.BBJ_PLATFORMS` has no locale dimension, so en-GB and en-US receive
identical frames. Four of the six are UK-framed (`01` statutory redundancy,
`02` GOV.UK/ACAS sources, `03` "against the floor" — a floor that does not exist
federally, `04` UK checklist); only `05_us` speaks to the US market, and it is
fifth. The US listing therefore leads with the wrong country. Compounds H-4.
**Fix:** at minimum reorder for en-US so `05_us` is first; ideally render two
sets. Play supports per-listing screenshots and App Store Connect supports
per-localisation sets, so this costs render time, not store capability.

### M-5 — Finance category, and the financial-features answer

The category move is right. `docs/ASO.md` §3's evidence is strong — UK Salary
Calculator 2026/27 sits in Finance with 1,606 ratings while ByeByeJob sat in
Utilities with zero — and Finance is where users look for a severance
calculator.

The consequence is that Play will surface the **Financial features declaration**.
`data_safety_answers.md` §8 answers **"none of the above"** and writes out the
reasoning. **Stress-tested, that position holds**, and I verified each leg
against the build rather than the doc:

- **No money movement.** No payment SDK beyond `in_app_purchase`; no HTTP client
  anywhere in `lib/`; nothing touches a bank, card or wallet.
- **Not tax preparation or filing.** It computes an estimate and says so — the
  US result carries *"This estimate includes federal taxes only"*
  (`us_calculator_form.dart:884`) and the statutory-rates comment documents that
  the figure is an annual liability that will not match a payslip because
  employers withhold at the flat supplemental rate. Nothing is submitted to HMRC
  or the IRS.
- **No advice, no recommendation, no lead generation.** The disclaimer renders on
  every results surface and in the PDF; there is no third party in the app at
  all.
- **No credit, lending, insurance, investment or crypto surface.**

The comparison the doc reaches for — a mortgage or payslip calculator lives in
Finance without being a financial product — is the right one. The recorded
fallback (revert **Play** category to Business, a console-only change, and never
offer to remove the tax estimate) is also the right concession order. Medium
only because the form is new to this listing and will be read by a human.

Apple has no equivalent declaration; Finance primary / Business secondary is
already written to `ios/fastlane/metadata/`.

### M-6 — The screenshot copy rules are not being enforced against the screenshot copy

Beyond H-4: headline 04 is **"Know what to do next"**. `docs/ASO.md` §7 lists
*"KNOW YOUR RIGHTS"* among the live listing's violations. "Know what to do next"
is milder — it describes a procedural checklist rather than asserting a legal
position — and I would not block on it. But it is the same verb doing the same
work, on a set whose own header comment forbids the pattern, which is the tell
that rule 1 was written and then not applied. Re-read all six headlines against
`screens.js:11-25` when fixing H-4.

---

## LOW

**L-1** — `android/fastlane/data_safety_answers.md` cites
`build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`.
The actual path is
`build/app/intermediates/merged_manifest/release/processReleaseMainManifest/AndroidManifest.xml`
(singular `merged_manifest`, `processReleaseMainManifest`). The *content* of the
claim is correct — I parsed the real file and it holds exactly the four declared
permissions, `versionCode 5`, `versionName 1.1.0`, `allowBackup=false`. Only the
breadcrumb is wrong, and a future auditor following it will conclude the file
does not exist.

**L-2** — Neither description carries a non-affiliation line, although GOV.UK,
ACAS, DOL and IRS all appear in the body as sourcing (correctly — the ASO rule
keeps them out of indexed fields, and I verified they appear in **no** name,
subtitle, keyword, title or short description on either store). The privacy
policy, the ToS footer and the review notes all disclaim affiliation. Adding
*"Not affiliated with any government agency"* to the description footer is cheap
insurance for a listing that names four government bodies.

**L-3** — `docs/ASO.md:696-701` still records the retired
`raw.githubusercontent.com/.../privacy_policy.md` and `froggyeye-ltd.github.io`
values. The Play Console **privacy policy URL** and **contact website** fields are
not uploadable by `supply` — a publisher types them by hand out of the drafts, so
a stale value in a doc silently reintroduces H-1/H-2. Mark both "**retired — do
not use**".

**L-4** — `ios/Runner.xcworkspace/xcshareddata/swiftpm/Package.resolved` exists
and SEC-5 requires it to stay committed (3 of 6 Swift packages under
`file_picker` are pinned to mutable git branches). **Nothing is committed** —
the project is not a git repo. When stage 7 runs `git init`, confirm
`Package.resolved` is tracked and is not caught by a `.gitignore` rule, and never
run "Update to Latest Package Versions" in Xcode.

**L-5** — Countries: 172 live, GB+US recommended (`docs/ASO.md` §8). Founder
decision, correctly flagged and not taken by any stage. Worth deciding before
submission on the Apple side specifically, because en-GB is the fallback
localisation for other English storefronts and the en-GB name now ends in "UK".

---

## VERIFIED CLEAN

Recorded so a later stage does not re-derive it.

**Permissions (Play).** Release merged manifest parsed as XML: exactly
`INTERNET`, `ACCESS_NETWORK_STATE`, `com.android.vending.BILLING`,
`com.froggyeye.byebyejob.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. No runtime
permission of any kind; the app declares none of its own. No `AD_ID`. No
`uses-feature`. `allowBackup=false` with both rule files. Only `MainActivity` and
`ProfileInstallReceiver` (guarded by `DUMP`) are exported. Matches
`data_safety_answers.md` exactly, so **no permission declaration form applies** —
no exact-alarm, no full-screen-intent, no photo/video, no all-files, no location.
Do not file one "to be safe".

**Permissions (Apple).** `Info.plist` declares **no** `NS*UsageDescription` keys.
SEC-1's removal of the scaffold camera/photo strings is confirmed in the file.
No ATT, no `AdSupport`, no tracking framework.

**IAP (Apple 3.1.1 / Play Payments).** Native `in_app_purchase: ^3.2.0` only —
no RevenueCat, Stripe, PayPal or wrapper SDK anywhere in `pubspec.yaml`.
`buyNonConsumable` on a single non-consumable `com.froggyeye.byebyejob.pro`.
**Restore is reachable without first hitting a lock**, at More → Legal & About
(`legal_screen.dart` `_ProSection`, rendered whether or not Pro is owned) as well
as on the paywall. `displayPrice` returns the storefront's own localised string
with **no fallback literal**, so the button reads "Unlock Pro" with no figure
until the product is live — which is also what keeps a GBP price out of the US
listing. Pending purchases are handled with an explanatory notice rather than a
dead spinner, and `completePurchase` is called on every branch including unknown
products.

**Apple 5.1.1(i) — privacy link in the app.** Two of them, and both are real
consumers, not a declared-but-unused constant: the paywall footer launches
`AppInfo.privacyPolicyUrl` via `url_launcher`
(`paywall_screen.dart:452`) — that screen is also the IAP review screenshot, so a
reviewer is already looking at it — and More → Legal & About renders the
**bundled** `assets/legal/privacy_policy.md`, which works offline and is
byte-identical to the repo root copy (verified by `diff`). The bundled copy means
H-1 does not leave the app with *no* policy, only with a broken external link.

**Privacy labels.** Apple `DATA_NOT_COLLECTED` and Play "No data collected" are
both supportable. No analytics, crash-reporting or advertising SDK; no HTTP
client in `lib/`; the only network paths are store billing and `launchUrl`
handing a URL to the user's browser. The Play answer rests on the Billing
carve-out, documented in `data_safety_answers.md` §1.1 along with the honest
admission that Play Billing's `datatransport` telemetry is live code — and its
binding condition (**no store text may claim the app never uses the internet**)
is met: the strongest privacy line shipped is *"No ads. No account. Your figures
stay on your phone."* and both descriptions then state that the app talks to the
store for price, purchase and restore.

**Export compliance.** `ITSAppUsesNonExemptEncryption` = `false`, present in
`ios/Runner/Info.plist:27` and nowhere else in `ios/`. `ios/Pods/` bundles no
crypto library — no OpenSSL, libsodium or BoringSSL. Correct answer, and it
saves the "Missing Compliance" click on every upload.

**Version coherence.** `pubspec.yaml` `1.1.0+5`; merged manifest
`versionCode="5"` (live production is **4** ✓) and `versionName="1.1.0"`;
`CFBundleShortVersionString` resolves from `FLUTTER_BUILD_NAME` to `1.1.0`
(live App Store version is **1.0** ✓). `AppInfo.versionName` mirrors it and
`test/app_info_test.dart` fails if the two drift.

**Signing and identity.** `DEVELOPMENT_TEAM = 696939LPWV` — the *current* team —
in all three Runner configurations. `CFBundleName` and `CFBundleDisplayName` are
both `ByeByeJob`. Android release signing reads `key.properties` with the live
`byebyejob` alias; nothing in this audit touched it.

**Copy.** Re-scanned every shipped `.txt` in both fastlane trees: no
alert/reminder promise, no currency figure, no offline absolute, no guarantee, no
competitor mark, and **no government body in any indexed field** on either store
or locale. Play's first-170-character description preview — visible copy on the
listing — leads with product framing on both locales and names no locked feature.
Both long descriptions carry an explicit **"WHAT IT DOES NOT DO"** section
disclosing the Scottish-bands, Northern Ireland, state-tax, mini-WARN and
clause-library limitations before install rather than after, which is the single
best thing in this metadata set.

**Disclaimer coherence** (the thing this app most had to get right). The same
`AppStrings.calculatorDisclaimer` renders on the UK form
(`uk_calculator_form.dart:831`), the US form (`us_calculator_form.dart:721`), the
offer comparison (`comparison_screen.dart:498`) **and inside the exported PDF**
(`pdf_export_service.dart:438`); `generalDisclaimer` renders on onboarding; the
Legal screen carries a fuller "Important Notice"; the ToS has three disclaimer
sections; and both store descriptions state it in their own words. The US
comparison screen refuses to invent a floor — *"The US has no statutory severance
minimum"* (`comparison_screen.dart:286`) — which is the claim the whole en-US
listing rests on. **This app presents as guidance, not advice, on every surface
that matters.** The only gap in the chain is M-1, and that is about
notifications, not advice.

**Content rating / target audience.** IARC "All other app types", **digital goods
Yes** (correctly changed from the live rating — the questionnaire must be re-run,
not inherited), everything else No, target audience 18+, not opted into Designed
for Families. Coherent: unobjectionable content, adult subject matter. No UGC —
nothing is published, shared between users, or moderated, so no reporting or
blocking system is required.

---

## STAGE-7 CONSOLE CHECKLIST

Ordered. Items 1–4 gate the upload; the rest are console mechanics.

**Before any binary is uploaded**

- [x] **1. Apple existing-buyer check (C-1).** ✅ **DONE 2026-08-07 — 1 unit sold
      on the App Store, 0 on Play.** Grandfather path built; review notes
      rewritten to the truth. C-1 closed.
- [x] **2. Fix C-2 before the release build.** ✅ **DONE 2026-08-07 —
      `buildNumberOf` now requires a bare integer; the sandbox `"1.0"` grants
      nothing and App Review gets the real paywall. Re-verified, suite re-run
      (326 passing).**
- [ ] **3. Founder confirmation: paid → free is irreversible on Play.** *"Once
      your app has been offered for free, the app can't be changed to paid."*
      Charging again means a new package name, i.e. a new app. Apple's is
      reversible; Play's is not. Get this on the record before clicking.
- [x] **4. Land the remaining in-binary fixes in the C-2 rebuild** — ✅ **DONE
      2026-08-07.** H-5 (Terms rewritten, redated August 2026, full Purchases +
      Refunds sections), M-2 (termination carve-out, plus the same hole closed in
      *Updates* and *Changes to Terms*), M-1 (Reminders now states in-UI that
      nothing is scheduled, in both empty and populated states, bell removed).
      **The build stage 7 uploads must be the one carrying these** — they are
      bundled assets and cannot be fixed from a console.
- [ ] **5. Rewrite screenshot headline 01 (H-4) *before* the capture pass** —
      `store_assets/screenshots/screens.js:31`, still
      `'What the law says you're owed'`. Not in the binary, but rendering after
      the fix means one capture pass instead of two.
- [ ] **6. Capture and render the screenshot set (H-3).** Two runs:
      `SCREENSHOT_MODE=true` for `01`–`05`, then
      `SCREENSHOT_MODE=true SCREENSHOT_LOCKED=true` for `06_pro`. Capture on
      **Android** — stage 3 found iOS simulator capture returns the launch
      screen. Confirm no frame still says "CAPTURE MISSING" **by opening them**.
      Do **not** clear the 6 iPad slots in App Store Connect (H-6).

**Repo and URLs**

- [ ] 5. `git init` the project; the remote `mksoft-ltd/byebyejob` **already
      exists** with one stale file and history — fetch before pushing, `gh repo
      create` will fail.
- [ ] 6. Push `privacy_policy.html`, and **enable GitHub Pages** (Settings →
      Pages → `main` / root). `has_pages` is currently `false`; the push alone
      does not make the URL resolve.
- [ ] 7. Re-curl `https://mksoft-ltd.github.io/byebyejob/privacy_policy.html`
      until **200**, then **`diff` the served body against the repo copy** —
      Pages serves stale builds and themed 404s with a 200 status.
- [ ] 8. Replace or delete the repo-root `privacy_policy.md` so the raw URL
      cannot serve the January 2025 text (H-2).
- [ ] 9. **Update the Privacy Policy URL field in App Store Connect** — the live
      record still holds the raw `.md` URL. Same field in Play Console (`supply`
      cannot upload it). Confirm `froggyeye.com` has a ByeByeJob page.
- [ ] 10. Back up `android/app/keystore/release.jks` + `key.properties` to
      `~/.app-keystores/` — still outstanding from stage 0, and it is the one
      mistake that cannot be undone.

**Google Play**

- [ ] 11. **Upload the 1.1.0+5 AAB first.** Play will not let you create an
      in-app product until a build carrying `com.android.vending.BILLING` is
      uploaded. Signing must stay on the existing `byebyejob` upload key.
- [ ] 12. Create `com.froggyeye.byebyejob.pro`, non-consumable, **£4.99 GB /
      $4.99 US as explicit per-territory prices** (not auto-conversion —
      `docs/MONETIZATION.md` §4).
- [ ] 13. Convert paid → free (item 2 confirmed).
- [ ] 14. Attach `06_pro` as the IAP review screenshot.
- [ ] 15. Category → **Finance**. Expect the **Financial features** form; answer
      **"none of the above"** with `data_safety_answers.md` §8 to hand. Fallback
      if pushed: revert the Play category to Business. Never offer to remove the
      tax estimate.
- [ ] 16. **Re-run the IARC content rating questionnaire** — the digital-goods
      answer changes to **Yes** and the live rating was filed against a build
      with no billing. It must be re-run, not inherited.
- [ ] 17. Data safety: **No data collected / No data shared**, advertising ID
      **No**, app access **no restrictions**. File **no** permission
      declarations. Target audience **18+**, do not opt into Designed for
      Families.
- [ ] 18. Sync art into `android/fastlane/metadata/android/<locale>/images/`
      (`phoneScreenshots/`, `featureGraphic.png` 1024×500, `icon.png` 512×512 —
      the 512 exists at `store_assets/branding/play_icon_512.png`).
- [ ] 19. Countries: 172 today, GB+US recommended. Founder decision (L-5).

**Apple**

- [ ] 20. Upload the build. `ITSAppUsesNonExemptEncryption=false` is already in
      `Info.plist`, so no "Missing Compliance" step.
- [ ] 21. **Create the IAP and attach it to the version.** Per house-facts:
      *the first non-consumable must be attached to the version* — an IAP that
      exists but is not attached to the submitted version is reviewed
      separately, or not at all, and the version can be approved with the
      purchase still "Waiting for Review". Attach it, and add the `06_pro`
      review screenshot.
- [ ] 22. Price → **Free**, having confirmed item 1.
- [ ] 23. Primary category **Finance**, secondary **Business** (from Utilities).
- [ ] 24. Sync screenshots into `ios/fastlane/screenshots/<locale>/`. **Leave the
      existing iPad set in place** (H-6).
- [ ] 25. App Privacy → **Data Not Collected** → **Publish**. Founder-only click;
      the API 404s on `appDataUsages`.
- [ ] 26. Review notes are written and within cap; the uncut version is at
      `store_assets/store_listing/review_notes_full.txt` if App Review asks for
      more. Contact `+447415533188`, `info@froggyeye.com`,
      `demo_account_required=false`.
- [ ] 27. Confirm the two at-cap fields survived the console counters (M-3), with
      the fallbacks to hand.

---

## Summary

**0 Blockers · 5 High · 4 Medium · 6 Low**, after two fix rounds. Nothing
remaining requires a code change, so **the binary is clear to upload**.

Both blockers this audit raised are closed, and each was closed by doing the work
rather than arguing the finding away.

**C-1** asked a question nobody had asked — how many units the paid v1.0 actually
sold on Apple — and the answer was **1, not 0**. Three of the four Pro features
had shipped unlocked in that paid version, so that customer would have opened the
update to find features they owned behind a £4.99 paywall. The fix round built a
receipt-based grandfather path: correct plugin API, a silent file read rather
than a receipt refresh that could raise a credentials sheet, StoreKit 2 correctly
ruled out because `AppTransaction` is iOS 16+ against a 13.0 target, a
bounds-checked DER walk that fails closed, and the buyer ends up with all four
features. The review notes now state the real number and the real mechanism.

**C-2** was introduced by that fix and was the more dangerous of the two: mapping
the sandbox `original_application_version` `"1.0"` to build 1 granted Pro to every
sandbox receipt, and **App Review runs on sandbox receipts**. The reviewer would
have seen "Pro is active" with no buy button, been unable to exercise
`com.froggyeye.byebyejob.pro`, and been unable to clear it by reinstalling — on a
submission whose own notes hand them a test script for that paywall. It is closed
by requiring the whole string to parse as an integer, which costs the real buyer
nothing because their receipt reads `"4"`.

The in-binary copy findings landed in the same rebuild, which matters because
stage 7 could never have reached them: the Terms of Service is redated and now
carries proper Purchases and Refunds sections (and explains the grandfather path
to the buyer in plain English), the termination clause no longer lets a paid
feature be withdrawn — with the same hole closed in two neighbouring clauses that
were not part of the finding — and the Reminders screen finally tells the user,
in both its empty and populated states, that nothing will ever go off.

What is left is stage-7 work and recorded decisions: the dead privacy URL and the
GitHub Pages switch, the placeholder screenshot set, the fastlane upload
directories, the US-facing screenshot headline to correct before rendering, and
the iPad and countries calls.

---

## Stage-7 closure (store-publisher, 2026-08-07)

Every High from this audit is closed. Ticks are against verified state, not
against a tool's exit code.

| # | Finding | State |
|---|---|---|
| H-1 | Privacy URL 404, Pages off, project not a git repo | **CLOSED** — `git init`, reconciled with the existing remote as a fast-forward (the 1 KB January commit is preserved as our parent), pushed; Pages enabled via `gh api`; `privacy_policy.html` returns **200** and `diff` against the repo copy is empty |
| H-2 | The raw `.md` URL Apple had on file served the January 2025 policy | **CLOSED, both halves** — the Pages HTML is now the filed URL on the editable appInfo in **both** locales, and the raw `.md` URL was overwritten by the push, so it now serves the *same current policy* rather than a contradiction. Either link a reviewer follows is right |
| H-3 | All 18 frames were CAPTURE MISSING placeholders | **CLOSED** — six shots captured on an Android emulator **and** a 6.9" iPhone simulator, **6 unique md5s per platform**, every frame opened as an image before upload |
| H-4 | Lead headline asserted a legal entitlement and was false on en-US | **CLOSED** — now "Every figure, line by line". M-6's "Know what to do next" went with it ("The steps, in order"), and M-4 is handled by ordering en-US so `05_us` leads |
| H-5 | ToS predated the purchase | **CLOSED on both stores** — on Play in versionCode 5 and on Apple in build 7, which is submitted |
| H-6 | iPad decision | **Recorded in `screens.js`**, device family confirmed `[1,2]` **in the shipped Info.plist**. See the amendment below |
| H-7 | fastlane upload directories absent | **CLOSED** — created and populated by the new `store_assets/sync_fastlane.sh`, which asserts pixel dimensions and refuses to stage anything off-size |

### Amendment to H-6, and a finding this audit missed

H-6 reasoned that the retained v1.0 iPad screenshots were "of the same app …
stale-but-not-false", and told stage 7 not to clear them. That is true of five
of the six. It is not true of the sixth, and it was not true of the iPhone set
at all.

The en-US listing was still carrying a **9-shot `APP_IPHONE_65` set** from v1.0.
Two of those files were `ChatGPT_Image_*.png`: **AI-generated marketing mockups
with fabricated app UI** — garbled table rows under a "£12,540" figure — headed
**"Know Your Rights"** and "Understand your entitlements and key guidance". That
is the exact copy `docs/ASO.md` §7.2 condemns, the same advice framing H-4 was
raised for, and it was sitting on the **US** storefront where the description
opens "Nothing in US law says your employer owes you a payout at all". A
fabricated-UI screenshot is also a straight Apple **2.3.3** exposure.

The set was deleted; iPhone creative is now the six new captures, which App
Store Connect scales to every smaller iPhone. One file in the iPad set was the
same kind of mockup and was deleted too, leaving the **five genuine iPad
simulator captures** H-6 wanted kept — confirmed by read-back.

Worth stating plainly for the next audit: this listing's screenshots were never
checked by *opening them*, only by counting them, and counting is what let two
fabricated images survive an audit that condemned the identical wording
elsewhere in the same listing.

### RESOLVED — both stores submitted, 2026-08-07

Apple version **1.1.0 build 7** and IAP `com.froggyeye.byebyejob.pro` are both
**`WAITING_FOR_REVIEW`**; Play **versionCode 5** is in review. The blocker below
was closed by replacing `file_picker` with `file_selector` — which also closed
**SEC-5** — and the shipped binary now contains **zero** references to every
symbol and library named below. Build 7 processed in three minutes.

One further mechanic this audit should record for next time, because it is a
Guideline 2.1 exposure and not a formality: **a first non-consumable IAP has to
be added to the review submission from its own page ("Add for Review" → the
*existing* draft), and there is no API for it** — `reviewSubmissionItems` has no
`inAppPurchaseV2` relationship. The draft that `asc_submit.rb` creates holds the
app version only. Submitting it as-is ships a paywall the reviewer cannot
exercise, which is exactly the failure C-2 was raised for.

### A new blocker this audit did not have, and could not have had

**`ITMS-90683: Missing purpose string in Info.plist` — the iOS binary cannot be
uploaded at all.** Apple rejected builds 5 and 6 during processing, requiring
`NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`.

This audit checked the *plist* and the *call graph* and found both clean, which
was correct on both counts. What neither this audit nor SEC-1 checked was the
**linked binary**, which is what Apple scans:

```
Payload/Runner.app/Runner   UIImagePickerController 6   PHAssetCollection 4
                            PHPhotoLibrary 1            AVCaptureDevice 1
                            DKImagePickerController 115 SDWebImage 90
                            DKPhotoGallery 87           DKCamera 23
```

**SEC-1 and SEC-5 are the same fact.** SEC-1 removed the two purpose strings
because no Dart call site uses those APIs; SEC-5, in the same document, recorded
that `file_picker` under SPM links six media packages unconditionally with no
`PICKER_MEDIA=false` opt-out. Filed apart, they read as one fix and one risk.
Together they say the binary references camera and photo-library APIs whatever
our code does — which is why v1.0 uploaded fine in January with the strings, and
1.1.0 does not without them.

**The generalisable lesson for the next audit: a permission finding must be
verified against the built binary, not the source plist and the call graph.**
`strings -a` over `Payload/*.app/*` is the whole check.

One correction to SEC-1 while this is open: declaring a purpose string does
**not** affect the privacy nutrition label — the label is about data
*collection*, and "Data Not Collected" stays true and publishable either way.
The real defect SEC-1 found was the *wording* ("upload document images for
analysis", describing a server pipeline that does not exist), not the keys.

Owner: flutter-architect. Either restore the keys with honest wording, or
replace `file_picker` with a document-picker-only plugin — which removes the
keys legitimately and closes **SEC-5**, including the three packages pinned to
mutable git branches. `ios/Runner/Info.plist` was left untouched by stage 7.

### What no API can do, established by trying it

**Apple territory availability is console-only for an app that is already
live.** `appAvailabilities` answers `403 … Allowed operations are: CREATE,
GET_INSTANCE` to both PATCH and DELETE, and CREATE answers `409 … an
'appAvailabilities' with a relationship to 'apps' with id '6757801661' already
exists`. There is no per-territory write either — `PATCH
/v2/territoryAvailabilities/<id>` is a 404. The prune to GBR + USA was therefore
done in the console by the founder, and verified here by read-back: **2 of 175
available, `availableInNewTerritories: false`.**

The underlying app was compliant on every substantive axis throughout and remains
so: four permissions and none of them runtime, native IAP with a reachable
restore and no hardcoded price, honest privacy labels on both stores, the correct
export-compliance key, and a guidance-not-advice disclaimer that reaches every
results surface including the exported PDF.

Verdict: PASS
