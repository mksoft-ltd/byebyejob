# ship-app pipeline — redundancy_toolkit ("ByeByeJob")

Existing repo at `~/projects/redundancy_toolkit`. UK + US redundancy/severance
guidance app. Bundle/package ID `com.froggyeye.byebyejob` (already set on both
platforms). Conventions: `/Users/kevinlam/.claude/house-facts.md`.

Founder decisions (adopted 2026-08-05, do not re-ask):
- Monetization: free calculator + one-time non-consumable Pro unlock
  `com.froggyeye.byebyejob.pro` at **£4.99**, native `in_app_purchase` only.
  Pro gates: PDF export, letter templates, offer comparison, clause explainer.
  The redundancy calculator stays free.
- Ship end state: **submit for review on both stores** (Play fully; Apple as
  far as staging allows until founder 2FA).
- **Blocker to clear first in stage 1: statutory rates are 2024/25 — refresh
  to UK 2026/27 and US 2026 figures with sourced provenance.**

| # | Stage | Agent | Status / notes | Date |
|---|-------|-------|----------------|------|
| 0 | store records | conductor | **Play: the app is ALREADY LIVE** — record `4974591102219120942`, store name "ByeByeJob", published 19 Jan 2026, production **versionCode 4** (`1.0.0+4`), 172 countries, 0 installs, no IAP products, no billing permission in the live binary, Play dashboard shows two edge-to-edge deprecation warnings against release 4. Upload key = `android/key.properties` (alias `byebyejob`) + `android/app/keystore/release.jks` — MUST keep signing identical; keystore not yet backed up to `~/.app-keystores/` (stage 7). **This pipeline is an UPDATE release: next version `1.1.0+5`.** iOS bundle ID `com.froggyeye.byebyejob` registered (prior session). ASC app record: blocked on founder 2FA (same as passport/sleepy) — create on next live ASC session. **⚠ CORRECTED BY STAGE 5 (2026-08-06): the ASC record already EXISTS and the app is LIVE on the App Store** — id `6757801661`, released 2026-01-15, v1.0, **paid £3.99/$3.99**, primary category Utilities, 9 iPhone + **6 iPad** screenshots on file, 0 ratings. Nothing needs creating; iOS is an **update**, iPad is already a declared device family, and **the Play listing is also a paid app** (£3.59 GB / $3.99 US, "Buy" button, no IAP products). See the stage-5 notes. | 2026-08-06 |
| 1 | build | flutter-architect | **DONE** — see stage-1 notes below | 2026-08-06 |
| 2 | design | ui-designer | **DONE** — see stage-2 notes below. Icon **replaced** (the live Play icon was a 7-object toolbox/coins render, off-palette, illegible at 48px, named after the old repo) and wired into both platforms incl. adaptive + Android-13 monochrome; in-app navy/teal palette **kept** but **six tokens failed WCAG AA and were corrected**. Launch screens pinned to `#F5F7FA` in light *and* dark on both platforms. `store_assets/` built: BRAND.md, screenshot_specs.md, branding generator, 18 rendered frames with CAPTURE MISSING placeholders. | 2026-08-06 |
| 3 | test | mobile-qa-architect | **DONE** — `flutter analyze` **0 issues**, `flutter test` **249 passing** (was 61). Suite is now real across both calculation engines, the WARN Act 33% rule, the purchase/entitlement stack against a mocked `in_app_purchase`, PDF export, the paywall and the gated routes. **Fixed a live data-loss defect: reminders were never persisted** — every deadline the user typed was lost on restart. Two findings handed on: non-Latin-1 characters are silently dropped from the paid PDF (guard test added, stage 4a to decide on a Unicode font), and **iOS simulator screenshot capture returns the launch screen** — stage 7 should capture on Android. Two of stage 2's screenshot specs ask for elements 1,200px apart on an 852px screen and cannot both be framed. See stage-3 notes below and `docs/TEST_PLAN.md`. | 2026-08-06 |
| 4a | code-review | mobile-code-reviewer → flutter-architect | **PASS after the stage-4 fix round** (CR-5 + SEC-3 closed, see the stage-4-fix note below; gate `flutter analyze` **0 issues** · `flutter test` **294 passing**). Original review verdict was **FAIL — one Major open**; gate after that round's fixes: `flutter analyze` **0 issues** · `flutter test` **261 passing** (was 249). 0 Critical, 5 Major (4 fixed), 8 Minor (3 fixed). **Fixed: (CR-1) `entitlementProvider` is lazy and nothing on the launch path read it, so a PENDING purchase that cleared while the app was shut was never acknowledged on a launch that skipped the Pro screens — Play auto-refunds an unacknowledged purchase after 3 days.** (CR-2) `PurchaseOutcome.pending` had an empty case: the paywall showed an endless spinner with buy *and* restore disabled and no text explaining why. (CR-3) Both calculator forms kept rendering a stale result after an input changed — and `ExportResultButton` held that same superseded object, so **the paid PDF exported figures the user's own screen had already contradicted**. (CR-4) The US tax card showed "Total gross income" overstated by one standard deduction and a "Taxable income" that was really gross, disagreeing with the bracket rows directly beneath it. **CR-5 was open for flutter-architect and is now fixed (see the stage-4-fix note): the Documents tab was in-memory only** (same defect stage 3 fixed for reminders, one directory across); not fixed here because the durable half means copying user files into app storage, which is 4b's live audit surface. `docs/PRODUCT_SPEC.md:122-124` is wrong about both documents *and* reminders and must be corrected with it. **PDF decision made: no Unicode font** — added `PdfExportService.toLatin1` transliteration backstop instead, guard test kept and retargeted. **`05_us` unblocked**: `USCalculatorForm` now self-seeds like the UK form. Full detail in `docs/audits/code-review.md`. | 2026-08-06 |
| 4b | security | mobile-security-auditor | **DONE — `Verdict: PASS`**, see `docs/audits/security.md` and stage-4b notes below. Gate: `flutter analyze` **0 issues**, `flutter test` **260 passing**, release APK + release iOS build both OK. Overall risk **Low**; 11 findings, **1 High (fixed)**, 5 Medium (3 fixed), 5 Low. **SEC-1 High, fixed:** `Info.plist` declared `NSCameraUsageDescription` + `NSPhotoLibraryUsageDescription` worded *"upload document images for analysis"* — scaffold leftovers, no call site touches either API, and they directly contradicted the "No data collected" label on the app's **first** Apple submission; both keys removed and `PRODUCT_SPEC` § Permissions → iOS corrected (it had asserted they were absent). **SEC-2 fixed:** exported PDFs (salary, tax working, net figure) accumulated in the temp dir **forever**, one per calculation date — added `PdfExportService.clearCache()`, swept before each export and at startup. **SEC-4 fixed:** privacy policy had **no IAP section at all** on the release that introduces billing, and was dated Jan 2025 — added, both copies kept identical. **SEC-6 fixed:** `.gitignore` gaps before stage 7's public push (keystore + `key.properties` *were* already covered; missing were bare `*.jks`/`*.p8`/`.env` backstops, `local.properties`, `Generated.xcconfig`, `Pods/`, `.symlinks/`). **Open, not blocking:** SEC-3 (`file_picker` leaves a permanent cache copy of every uploaded settlement agreement and in-app **Delete does not delete it**; Documents is in-memory-only despite the spec claiming a Hive box — **4a owns the product call**), SEC-5 (iOS links **6** third-party Swift packages via `file_picker`, **3 pinned to mutable git branches** — `Package.resolved` must stay committed, never "Update to Latest Package Versions"; **FIXED 2026-08-07 in the stage-7 fix round — `file_picker` replaced by `file_selector`, all six gone, `Package.resolved` no longer exists because no remote SPM dependency remains**), SEC-8 (no R8/minify — deliberately not applied to an already-live app without a device purchase test), SEC-11 (`integration_test` links into the release iOS binary). **Verified clean:** merged **release** manifest has exactly the 4 expected permissions, `allowBackup=false` with both rule files genuinely covering the Hive box, no cleartext, no unexpected exported component; **no HTTP client anywhere in `lib/`**; no secrets; no PII in any log; every pod privacy manifest declares **zero** collected data. Privacy labels: **"Data Not Collected" (Apple)** and **"No data collected" (Play)** are both supportable — Play via the Billing carve-out, **conditional on no store text claiming the app never uses the internet**. Signing untouched. | 2026-08-06 |
| 5 | metadata | growth-monetization → release-manager | **DONE — both halves.** *release-manager half (2026-08-07):* fastlane metadata written for **en-GB and en-US on both stores**, every field verified against its store cap programmatically (**0 over-length**; tightest are Play en-US title at exactly 30/30 — fallback `ByeByeJob: Severance Pay Tax` (28) if the console counter disagrees — iOS en-GB keywords 100/100, en-GB description 3991/4000, en-US 3979/4000, ASC review notes 3979/4000). iOS primary category **FINANCE**, secondary **BUSINESS**; review_information complete incl. phone `+447415533188` and `demo_account_required=false`. `ios/fastlane/app_privacy_details.json` = **DATA_NOT_COLLECTED**. `android/fastlane/data_safety_answers.md` written as the full console answer sheet: **No data collected / No data shared**, advertising ID **No**, app access **no restrictions**, IARC **"All other app types"** with **digital goods YES** (this answer *changes* from the live rating, which was filed against a build with no billing), target audience **18+**, financial features **"none of the above"** with the reasoning written out because the Finance category will surface that form, news/government/health **No**, and **no permission declaration is filed** (no exact-alarm, no full-screen-intent, no media permission — attach goes through the system document picker). Release notes describe the update honestly: **free download, Pro unlock, PDF export is new, UK 2026/27 + US TY2026 rates, corrected head-of-household table and WARN one-third-of-site rule, key dates and documents now persist.** Copy was audited programmatically against the pipeline's own rules — **no "remind/alert/notify" anywhere in customer-facing copy, no currency figure, no government body in any indexed field, no offline-absolute, no advice framing.** `privacy_policy.md` rewritten to cover attached documents and key dates (and to stop saying "uploaded documents"), `assets/legal/privacy_policy.md` kept byte-identical, and `privacy_policy.html` generated for the canonical GitHub Pages URL. Long-form review notes preserved at `store_assets/store_listing/review_notes_full.txt`. See the stage-5b notes below. *growth half (2026-08-06):* `docs/ASO.md` and `docs/MONETIZATION.md` written from live competitor pulls (iTunes Search API `gb`/`us`, Play `gl=GB`/`gl=US`, 2026-08-06). **Two stage-0 corrections, see the stage-5 notes below: (a) ByeByeJob is ALREADY LIVE on the App Store** — id `6757801661`, released 2026-01-15, v1.0, primary category **Utilities**, 6 iPad screenshots on file, so **iOS is an UPDATE and iPad is already in the live device family**; **(b) both live listings are PAID apps** (£3.99/$3.99 Apple, £3.59/$3.99 Play), so this release is a paid→free conversion, and **Play's paid→free is irreversible**. Recommendations: Play title `ByeByeJob: Redundancy Pay UK` (en-GB) / `ByeByeJob: Severance Pay & Tax` (en-US); iOS name+subtitle and both 100-char keyword fields split en-GB/en-US; **category → Finance on both stores**; £4.99 confirmed against live rivals with **$4.99 set explicitly for US** (a documented departure from the sleepy_clock auto-conversion precedent, reasons in `MONETIZATION.md` §4); countries flagged as a founder decision, not taken. | 2026-08-06 |
| 6 | compliance | app-store-review-auditor | **DONE — `Verdict: PASS`** after two fix rounds, re-verified by the original auditor on 2026-08-07. **0 Blockers · 5 High · 4 Medium · 6 Low** — see `docs/audits/store-compliance.md`. **Both blockers closed by doing the work, not by arguing the finding away.** **C-1** (paid→free re-selling features the paid v1.0 already included): the sales lookup came back **1 Apple unit, not 0**, so a receipt-based grandfather path was built — re-verified in code: right plugin API, silent file read (**not** `startRefreshReceiptRequest`, which can raise a credentials sheet), StoreKit 2 correctly ruled out (`AppTransaction` is **iOS 16+** vs a **13.0** target, so it would have excluded the very buyer at issue), bounds-checked DER walk that fails closed and finds the payload by OID, and `_grant()` sets the single `isPro` flag so the buyer keeps **all four** gates. **C-2** (introduced by that fix, and the more dangerous of the two): `buildNumberOf` split on `.` so the sandbox sentinel `"1.0"` → build 1 → grant, and **App Review runs on sandbox receipts** — the reviewer would have seen "Pro is active" with no buy button, been unable to exercise `com.froggyeye.byebyejob.pro`, and been unable to clear it by reinstalling (Apple **2.1**), on a submission whose own notes hand them a test script for that paywall. Closed by requiring the whole trimmed string to parse as an integer; `"4"` grants, `"1.0"`/`"1.0.0"`/`"4.0"`/`"0.9"` → `undetermined` → no grant. Costs the real buyer nothing because **`CFBundleVersion` is `$(FLUTTER_BUILD_NUMBER)` and has only ever been a bare integer** (`1.0.0+4` → `"4"`). **In-binary copy landed in the same rebuild — stage 7 could never have reached it:** ToS redated **August 2026** with full **Purchases** + **Refunds** sections (non-consumable, storefront pricing, Apple/Google as processor, Restore's location, UK/EU statutory rights) plus a plain-English paragraph explaining the grandfather path to the buyer; the termination clause now carves out the paid unlock **and the same hole was closed in *Updates to the App* and *Changes to Terms***, which the finding did not ask for; the Reminders screen now says in-UI that nothing is scheduled, **in both the empty and the populated state**, with the bell replaced — `remindersNoAlertsNote` has a real consumer at `reminders_screen.dart:337` and two widget tests pin it (the populated-state one is the half that is easy to miss). **Gate re-run independently by the auditor:** `flutter analyze` **No issues found** · `flutter test` **326 passing, 0 failing** · metadata re-measured, **no over-length field**, ASC notes **3940/4000**, the two at-cap fields unchanged with fallbacks standing. **⚠ Stage 7 must upload the build carrying these fixes** — the ToS and Reminders copy are bundled assets and cannot be corrected from a console. **Remaining, all stage-7-owned or recorded decisions:** H-1/H-2 privacy URL (Pages **not enabled**, `has_pages:false`; repo exists with a **stale Jan-2025 policy** the raw `.md` URL still serves at 200; project is **not a git repo**; make the Pages HTML canonical in **both** consoles), H-3 all 18 screenshots are **CAPTURE MISSING** placeholders (two capture runs, `06_pro` needs `SCREENSHOT_LOCKED=true`, shoot on **Android**), **H-4 rewrite `screens.js:31` "What the law says you're owed" BEFORE the render** (advice framing, and false on the US storefront where one set serves both locales), H-6 **iPad decided — keep the device family, shoot no set, do NOT clear the 6 live iPad slots**, H-7 fastlane upload dirs. New **L-6**: the More-list entry still uses `Icons.notifications` + "Track important dates" (`app_router.dart:175-177`) — one tap before a screen that now says it will never ring; cosmetic, not worth a rebuild. Superseded blocker history for the record: **C-2 — the grandfather path handed Pro to App Review.** `AppReceipt.buildNumberOf` splits on `.` and takes the head, so the StoreKit **sandbox sentinel `"1.0"` → build 1 → `1 < 5` → grant**. Sandbox and TestFlight are exactly where **App Review** runs, so the reviewer launches, is silently granted Pro **permanently** (`grandfather_checked` cached), and `paywall_screen.dart`'s `if (entitlement.isPro) _AlreadyUnlocked() else …` shows them **"Pro is active" with no buy button, no restore button and no free-vs-Pro table** — they cannot exercise `com.froggyeye.byebyejob.pro` at all, and **reinstalling does not clear it** (same sandbox receipt → same grant). Apple **Guideline 2.1 App Completeness** + "Developer Action Needed" on the IAP, which is attached to the version per house-facts. Worse, `notes.txt` hands the reviewer a test script — *"Export PDF below it is locked and opens the paywall"* — for a paywall that will never appear. **The recorded rationale is a false dichotomy:** `grandfather_service_test.dart:136` says granting on `"1.0"` is *"Acceptable — the alternative is refusing the real buyer"*, and the audit resolution note says it *"has no effect on production"*. Both wrong — **the real buyer's receipt says `"4"`** (v1.0 shipped `1.0.0+4`; `CFBundleVersion = $(FLUTTER_BUILD_NUMBER)` has only ever been a bare integer), so a **dotted** value is never a genuine ByeByeJob receipt and refusing it costs the buyer nothing; and App Review is the *gate to* production. **Fix (3 lines):** `buildNumberOf` → `int.tryParse(trimmed)` on the whole string, no `.split('.')`; flip `grandfather_service_test.dart:136` to expect `notEligible` and drop the `buildNumberOf('1.0')==1` / `('1.0.0')==1` expectations at :82-83. **Unaffected — do not over-correct:** screenshot capture is fine (`06_pro` shoots on **Android** → `notApplicable` before any StoreKit call, and `SCREENSHOT_LOCKED=true` pins the locked state anyway). **C-1 RESOLVED and re-verified against the code, not the note:** `SKReceiptManager.retrieveReceiptData` is the right API and a silent file read (**not** `startRefreshReceiptRequest`, which can raise a credentials sheet ✓); the StoreKit-2 rejection is correct and load-bearing (`AppTransaction` is **iOS 16+**, target is **13.0** — it would have excluded exactly the v1.0 buyer on iOS 13–15); the DER walk in `app_receipt.dart` rejects high-tag-number/indefinite/oversized lengths, cannot spin on a zero-length element, finds the payload **by OID** not position, reads attribute **19**, fails closed everywhere; not verifying the signature is the right trade-off and fails *open* toward the customer; `_grant()` sets the single `isPro` flag so the buyer really does get **all four** gates; caching discipline right (`undetermined` deliberately uncached); Restore re-runs with `force` because a v1.0 buyer has **no IAP transaction to restore**; the "sold zero units" sentence is gone and the replacement states the real number and mechanism (surviving "zero units" strings all refer to **Play**, accurate). **⚠ H-5 and M-1 have changed OWNER, not severity — they are BUNDLED ASSETS and stage 7 cannot fix them, only a rebuild can.** C-2 forces that rebuild anyway, so `assets/legal/terms_of_service.md` (still **"January 2025"**, still **no purchase/refund section**) + the termination-clause carve-out + one honest line on the Reminders screen must ride along or they cost a whole release cycle. **H-4 must land before the capture pass** (`screens.js:31` still `'What the law says you're owed'`) or the render is done twice. H-1/H-2/H-3/H-6/H-7 remain stage-7-owned as originally written. Original blocker for the record: **C-1 — the paid→free conversion took away features people already bought.** Only **one** of the four Pro gates is new: `pdf_export_service.dart` was created 2026-08-06 (task B3, "does not exist yet"), but `templates/`, `offer_comparison/` and `document_explainer/` are **13 Jan 2026 directories** — they shipped **unlocked in the paid v1.0**, and the clause explainer was *advertised* in the live iOS description (*"Analyze settlement agreements"*, `docs/ASO.md` §7). There is **no grandfather path** in the code (`grep grandfather\|legacy\|previouslyPurchased\|wasPaid lib` → 0 hits). Apple 3.1.1/3.1.2(a) forbids removing purchased functionality. The review notes assert *"Version 1.0 sold zero units"* — grounded for **Play** (stage 0 read **0 installs** off the console) but **not for Apple**, where every source records **0 ratings**, and ratings ≠ sales. **Stage 7 must read App Store Connect → Sales and Trends (2026-01-15 → today) BEFORE uploading a binary**, not before flipping the price: zero → ship; non-zero → back to stage 1 for a grandfather path (a rebuild) and rewrite that sentence. **Highs:** (H-1) privacy URL **404** — `mksoft-ltd/byebyejob` exists but is 1 KB holding only the stale `privacy_policy.md`, **`has_pages:false`** so pushing the HTML is *not* enough (Pages must be enabled separately), and the project is **not a git repo** so the remote has history a naive push will reject; (H-2) the raw `.md` URL Apple has on file returns **200 serving the January 2025 policy** — no IAP section, "Uploaded documents", absolute no-transmit claim — so the URL that works is wrong and the URL in the binary is right but dead; make the Pages HTML canonical in **both consoles** (ASC's live Privacy Policy URL field still holds the raw one, and `supply` cannot upload Play's); (H-3) **all 18 screenshots are CAPTURE MISSING placeholders**, both `raw/` dirs are `.gitkeep`-only — needs **two** capture runs (`06_pro` needs `SCREENSHOT_LOCKED=true`) and stage 3 says capture on **Android**; (H-4) lead headline **"What the law says you're owed"** breaks `screens.js`'s own copy rule 1 *and* is **false on the US storefront** — one rendered set serves both locales, so it sits above an en-US description opening *"Nothing in US law says your employer owes you a payout at all"*; (H-5) **`assets/legal/terms_of_service.md` is dated January 2025 with no purchase/refund section at all** on the release that introduces billing — the SEC-4 defect one file across, missed because that fix was scoped to "the privacy policy"; (H-6) **iPad decision made** (`screens.js:141` deferred it here): **keep the device family, shoot no new set, do NOT clear the 6 live iPad slots** — family is `1,2` in all three configs, the listing already carries v1.0 iPad shots which ASC retains on an update, and `lib/` has **zero** `LayoutBuilder`/`maxWidth`/`ConstrainedBox`/`MediaQuery.width`, so honest iPad captures would show stretched phone layouts and make the listing *worse*; max-width + iPad set → v1.2 backlog; (H-7) `ios/fastlane/screenshots/` and `android/…/images/` don't exist. **Mediums:** Reminders screen never says nothing is scheduled (bell icon + "Add Reminder" + "Due Date"; the only denial is a **Dart doc comment** — store copy and privacy policy are honest, the app is not); ToS termination-at-any-time clause vs a paid unlock; two fields exactly at cap; single screenshot set across locales (US listing leads with a UK calculation); Finance category surfaces Play's Financial-features form (**"none of the above" stress-tested and holds** — no money movement, no filing, no advice, no lead-gen; fallback is reverting *Play* to Business, never dropping the tax estimate); headline 04 "Know what to do next". **Verified clean against artefacts, not annotations:** merged release manifest parsed as XML = **exactly** INTERNET/ACCESS_NETWORK_STATE/BILLING/DYNAMIC_RECEIVER_NOT_EXPORTED, no runtime permission, no AD_ID → **file no permission declarations**; **every metadata field re-measured in Python — 0 over cap**, matching the stage-5 self-report; native `in_app_purchase` only, non-consumable, **Restore reachable at More→Legal&About without hitting a lock**, `displayPrice` has **no fallback literal** so no GBP leaks to en-US; **two real privacy-link consumers** (paywall `url_launcher` + bundled asset offline copy, `diff`-identical to repo root) so 5.1.1(i) survives even while H-1 is open; `ITSAppUsesNonExemptEncryption=false`, no bundled crypto in Pods; `DEVELOPMENT_TEAM=696939LPWV` in **all three** configs; versionCode **5 > live 4**, CFBundleShortVersionString **1.1.0 > live 1.0**; no government body in **any** indexed field; Play's 170-char preview clean on both locales; **disclaimer chain complete** — the same `calculatorDisclaimer` renders on both forms, the comparison screen **and inside the exported PDF**, and `comparison_screen.dart:286` refuses to invent a US floor. | 2026-08-07 |
| 6-fix | C-1 grandfather path | flutter-architect | **DONE — Blocker C-1 implemented, not argued away.** The lookup C-1 demanded was done and **came back non-zero**: App Store Connect lifetime Sales and Trends shows **1 unit sold on Apple**, Play **0 installs**. So the app now grandfathers that buyer: on launch it reads `original_application_version` out of the App Store receipt already on the device (plugin API `SKReceiptManager.retrieveReceiptData`, parsed in pure Dart — **no Swift, no platform channel**) and grants Pro permanently when it is below build **5**, tagged `pro_source = grandfathered_paid_v1`. On-device, silent, run-once, fail-safe, **iOS only**. Restore re-runs the same check because a v1.0 buyer has no IAP transaction to restore. The "sold zero units" sentence is gone from all three files that carried it. **Caught a defect that `flutter analyze` could not see:** caching the non-Apple answer put a Hive write on every provider build and hung `test/pro_gate_test.dart` outright under the fake clock. Gate: `flutter analyze` **0 issues** · `flutter test` **323 passing** (was 294) · `flutter build ios --debug --no-codesign` **OK**. See the stage-6-fix notes below. | 2026-08-07 |
| 6-fix2 | C-2 + in-binary copy | flutter-architect | **DONE.** Round 1's grandfather path opened Blocker **C-2**: mapping the StoreKit sandbox's `original_application_version` `"1.0"` to build 1 granted Pro to **App Review**, who runs on sandbox — reviewer sees Pro active, no buy button, cannot exercise the IAP the review notes ask them to test (Guideline 2.1). My recorded rationale was wrong and checkable: `CFBundleVersion` is `$(FLUTTER_BUILD_NUMBER)`, only ever `4` then `5`, so the real buyer's receipt says `"4"`. `buildNumberOf` now requires a **bare integer**; every dotted form grants nothing, and TestFlight correctly sees the locked state. Same rebuild carried the in-binary copy stage 7 cannot reach: **H-5** ToS redated Aug 2026 with a full Purchases + Refunds section, **M-2** termination clause tied to unlawful use with "a bought Pro remains yours" (plus the two neighbouring clauses that reached the same outcome), **M-1** Reminders screen now states in-UI that nothing is scheduled, in **both** empty and populated states, and the bell icon is gone. Gate: `flutter analyze` **0 issues** · `flutter test` **326 passing** (was 323) · `flutter build ios --debug --no-codesign` **OK**. See the stage-6-fix-round-2 notes below. | 2026-08-07 |
| 7 | publish | store-publisher | **DONE — BOTH STORES SUBMITTED FOR REVIEW.** **Apple:** version **1.1.0 + build 7** and IAP `com.froggyeye.byebyejob.pro` are both **`WAITING_FOR_REVIEW`**, verified by API read-back. **Play:** production **versionCode 5** `completed`, sent for review by the founder, quick checks passed. Gate before upload: `flutter analyze` **0 issues** · `flutter test` **331 passing**. Apple state: price **£3.99 → Free**, territories **GBR+USA** (`availableInNewTerritories: false`), age rating 4+, 6 screenshots per locale + 5 genuine iPad captures, Pages privacy URL in both locales, IAP **£4.99 GB / $4.99 US** with review screenshot. Play state: both locales' listing text, 6 screenshots, icon, feature graphic, changelog 5; IAP **ACTIVE, `legacyCompatible`, £4.99 / $4.99**. **Builds 5 and 6 were rejected by Apple with `ITMS-90683`** — SEC-1 removed the two purpose strings that SEC-5's statically-linked `file_picker` media libraries required; the fix round swapped in `file_selector` and build 7 went **VALID in three minutes**, with all four API symbols and all six libraries at **zero** in the binary. H-1 to H-7 all closed; two fabricated-UI screenshot sets removed from the live listing. Keystore backed up to `~/.app-keystores/byebyejob/`. See the stage-7 notes and the fix-round note below. | 2026-08-07 |
| 7f | fix round | flutter-architect | **DONE — `ITMS-90683` and SEC-5 both closed by replacing `file_picker` with `file_selector`.** See the stage-7 fix-round note at the end of this file. Gate: `flutter analyze` **0 issues** · `flutter test` **331 passing** · `flutter build ipa --release --build-number=7 --export-options-plist=ios/ExportOptions.plist` **OK** · `flutter build apk --debug` **OK**. **Symbol scan of the build-7 `Runner` binary: 0** occurrences of `UIImagePickerController`, `PHPhotoLibrary`, `PHAssetCollection`, `DKImagePickerController`, `DKCamera`, `DKPhotoGallery`, `SDWebImage`, `SwiftyGif`, `TOCropViewController`, `AVCaptureDevice` — against 115/90/87/23/6 on build 5 — with `UIDocumentPickerViewController` and `FileSelectorPlugin` at **4** each as the control proving the scan can find things, the scan repeated across the whole `Payload/` tree, and no `NS*UsageDescription` in the built `Info.plist`. **`Package.resolved` is gone (both copies): the iOS graph has no remote Swift Package left to pin, so SEC-5's standing "keep it committed / never Update to Latest Package Versions" conditions no longer have a subject.** iOS deployment target 13.0 → **15.0** (all three configs + Podfile). `ios/Runner/Info.plist` untouched, and now correct for a reason that survives Apple's scan rather than an argument about call sites. `pubspec.yaml` still `1.1.0+5`, `AppInfo.firstFreeBuildNumber` still **5**, signing and `ExportOptions.plist` untouched. **Upload `build/ios/ipa/ByeByeJob.ipa` (22.3 MB, `1.1.0 (7)`).** Play's in-review versionCode 5 still carries `file_picker` and is unaffected; the next AAB must be **versionCode ≥ 6**, and upgrading Android users are covered because the launch sweep still clears `<cache>/file_picker/`. Merged Android manifest re-parsed as XML: the same four permissions, nothing added. | 2026-08-07 |


## Conductor update 2026-08-07 (post-publisher, Play console drive)

**Play: SUBMITTED FOR REVIEW.** The conductor drove every remaining Play console
step in the founder's browser:

- **Paid→free flip CONFIRMED** (founder-approved, irreversibility dialog
  accepted; App pricing now reads "available for free on Google Play, and can't
  be changed to paid").
- **Countries pruned 172 → UK+US** on production (change list showed "Remove
  170 countries/regions").
- **IARC re-run** (terms accepted per founder standing approval; email
  info@froggyeye.com; "All other app types"; **digital goods Yes** — first
  billing-era rating; everything else No; saved through Summary).
- **Release 1.1.0 (vC5)** walked to "Ready to release" — **zero errors**, no
  permission declarations required (manifest has none of the trigger
  permissions). App content page: "caught up with everything" — the live app's
  January declarations stand.
- **Publishing overview → "Submit 3 changes for review"** (1.1.0 full rollout +
  countries + app content) → confirmed → header now **"Changes in review"**,
  quick checks ~14 min, transmits on pass (same flow verified for
  passport/sleepy). Verification check scheduled.

**Apple: blocked on founder ASC login** (the web session expired ~00:30 before
the last two console steps). Remaining, in order, once a session is alive:
1. Pricing and Availability → Availability → **UK + US only** (console-only —
   the publisher proved `appAvailabilities` permits no UPDATE for a live app),
   and untick "make available in new territories".
2. App Privacy → **Data Not Collected → Publish** (submission returns
   APP_DATA_USAGES_REQUIRED until published).
3. Publisher agent then finishes via API: attach build 5 (was still in Apple
   processing at handoff), add the IAP from its own page to the draft
   reviewSubmission, submit, verify WAITING_FOR_REVIEW.
Also pending: delete the one fabricated iPad mockup via API (agent, decision
recorded); remove the internal-track release after production rolls out.

---

## Stage 1 — build (flutter-architect, 2026-08-06)

Gate: `flutter analyze` **0 issues** · `flutter test` **61 passing** ·
`flutter build apk --debug` **OK** · `flutter build ios --debug --no-codesign`
**OK** · installed and exercised on an **API 36 emulator**, no runtime errors.

Version bumped `1.0.0+4` → **`1.1.0+5`** per the stage-0 finding that Play is
already live. `AppInfo.versionName` mirrors it and `test/app_info_test.dart`
fails if the two drift.

### This is an UPDATE, not a first release

Carried here so stages 2, 5 and 7 do not have to go back to the stage-0 row:

- **Google Play: already live.** App id `4974591102219120942`, store listing
  name **"ByeByeJob"**, published 19 Jan 2026 to production in 172 countries,
  0 installs. Live production build is **versionCode 4** (`1.0.0+4`).
- **Stage 5 writes an update, not a new listing.** The listing name, and
  whatever description is on Play now, already exist — check them before
  drafting rather than assuming a blank slate.
- **Signing is untouched and must stay that way.** `android/key.properties`
  (alias `byebyejob`) + `android/app/keystore/release.jks` are the live app's
  upload key. I did not modify either. Stage 7 still needs to back the
  keystore up to `~/.app-keystores/`.
- **No IAP product exists on Play yet**, and the live binary has no billing
  permission. Stage 7 uploads the new AAB *before* creating
  `com.froggyeye.byebyejob.pro`.
- Apple has no app record yet (blocked on founder 2FA), so iOS is a genuine
  first release while Android is an update.

### Edge-to-edge (clears the two Play warnings on release 4)

Play flagged release 4 with "may not display edge-to-edge for all users" and
"uses deprecated edge-to-edge APIs". Both came from the old toolchain; the
state now:

- Builds on **Flutter 3.44.4**, resolved **targetSdk 36 / minSdk 24**. No
  `windowOptOutEdgeToEdgeEnforcement` anywhere. Verified by parsing the merged
  manifest.
- `main.dart` `_configureSystemBars()` asks for
  `SystemUiMode.edgeToEdge` explicitly, so API 24–34 devices get the same
  layout as API 35+ where the platform enforces it — that is the "not for all
  users" half.
- The overlay style sets **icon brightness only, never a bar colour**.
  `statusBarColor` / `systemNavigationBarColor` route to
  `Window.setStatusBarColor` / `setNavigationBarColor`, which *are* the
  deprecated APIs in the second warning, and are no-ops on API 35+. Icon
  brightness goes through `WindowInsetsController.setSystemBarsAppearance`.
  `AppBarTheme.systemOverlayStyle` is set explicitly for the same reason —
  AppBar's default is `SystemUiOverlayStyle.light`/`.dark`, and those constants
  carry the deprecated colour fields.
- **Real defect this caught:** both bars sit against `AppColors.surface`
  (white) and nothing was setting navigation-bar icon brightness, so the
  gesture/nav icons would have drawn light-on-white. Now dark.
- Note `AppTheme` ships **light only** — there is no `darkTheme`. Adding one
  means making the overlay style follow it.

**Verified on device, not just in a build:** installed on the API 36 emulator,
`dumpsys window` reports `EDGE_TO_EDGE_ENFORCED`, and screenshots of Home and
Calculator show dark status-bar icons on the white app bar, the bottom nav
sitting above the gesture handle, and no clipped content. Debug log clean — no
exceptions, no `RenderFlex` overflows.

That run also confirmed the rates refresh end-to-end on a real device: the
seeded case (11 years' service, age 47, £900/wk) renders £10,890 tax-free
redundancy, which is 14.5 weeks × **£751** — the new cap, not the old £700.

### Blocker cleared: statutory rates

Full provenance — source URL and effective date per figure — is in
**`assets/data/SOURCES.md`**. Read that before touching a number.

UK, now 2026/27 (effective 6 April 2026):

| Figure | Was | Now |
|---|---|---|
| Week's pay cap | £700 | **£751** |
| Max statutory redundancy | (not held) | **£22,530** |
| Max unfair dismissal basic award | (not held) | **£22,530** |
| Max compensatory award | (not held) | **£123,543** |
| £30,000 tax-free threshold | £30,000 | unchanged |
| Income tax bands, PA taper, Class 1 NI | 2024/25 values | unchanged — frozen to April 2031, so the old values were already right |

US, now tax year 2026 (Rev. Proc. 2025-32):

| Figure | Was (2024) | Now (2026) |
|---|---|---|
| Single brackets | 11,600 / 47,150 / 100,525 / 191,950 / 243,725 / 609,350 | **12,400 / 50,400 / 105,700 / 201,775 / 256,225 / 640,600** |
| MFJ brackets | 23,200 / 94,300 / 201,050 / 383,900 / 487,450 / 731,200 | **24,800 / 100,800 / 211,400 / 403,550 / 512,450 / 768,700** |
| Head of household | *reused the single table* | **own table: 17,700 / 67,450 / 105,700 / 201,750 / 256,200 / 640,600** |
| Standard deduction S/MFJ/HOH | 14,600 / 29,200 / 21,900 | **16,100 / 32,200 / 24,150** |
| Social Security wage base | 168,600 | **184,500** |
| Rates, Medicare, $200k surtax threshold | — | unchanged (OBBBA made the seven TCJA rates permanent; the surtax threshold is not indexed) |

Two correctness fixes beyond a straight refresh:

- **Head of household was a real bug**, not just stale — it borrowed the
  single-filer brackets, overstating tax for every HOH user.
- **WARN Act mass-layoff test was wrong.** It treated any 50+ layoff at a 100+
  employer as covered. The federal test also needs the layoff to be ≥33% of
  the site's workforce below 500 people. `checkWarnAct` now applies that using
  the inputs it already had; the eligibility screener (which only asks yes/no)
  now says in-line that it cannot see the 33% test.
- US result notes now say the figure is an estimated annual **liability**, and
  that employers withhold severance at the flat 22% supplemental rate — so it
  will not match a payslip.

**Staleness now fails loudly.** `test/statutory_rates_test.dart` pins every
headline figure and fails on these dates:

- **2027-04-06** — next UK uprating order.
- **2027-01-01** — next US tax year.
- **2027-01-01** — Employment Rights Act 2025 s25 commences: unfair dismissal
  qualifying period drops 2 years → 6 months and the compensatory cap is
  removed, for terminations on or after that date. It is *not* in force now.
  Redundancy pay's own 2-year rule (ERA 1996 s155) is unaffected.

### Pro unlock

- `com.froggyeye.byebyejob.pro`, one-time **non-consumable**, £4.99, native
  `in_app_purchase` only. **Not yet created in either console** — stage 7.
- Price is `ProductDetails.price` and nothing else; no figure is hardcoded in
  any UI string. When the store has not answered the button reads "Unlock Pro".
- Entitlement cached in the Hive `settings` box under `pro_unlocked`.
- Gates: PDF export, letter templates, offer comparison, clause explainer.
  Calculator and every check stay free. Each locked screen shows a real faded
  sample plus a route to `/pro` — no dead ends.
- Restore reachable at `/pro` and at More → Legal & About without hitting a
  lock first. Paywall footer carries the privacy-policy link (Apple 5.1.1(i)).
- **PDF export did not exist** — the `pdf` package was declared and unused. It
  is now built (`lib/services/pdf_export_service.dart`): breakdown, tax
  working, sources, disclaimer, shared via `share_plus` from the temp dir with
  an iPad popover anchor.

Key files: `services/purchase_service.dart`, `providers/entitlement_provider.dart`,
`features/paywall/screens/paywall_screen.dart`, `core/widgets/pro_gate.dart`,
`core/widgets/export_result_button.dart`, `core/constants/app_info.dart`.

### Screenshot mode (stages 2 and 7)

```
flutter run --dart-define=SCREENSHOT_MODE=true                              # Pro unlocked, worked calculation, onboarding skipped
flutter run --dart-define=SCREENSHOT_MODE=true --dart-define=SCREENSHOT_LOCKED=true   # paywall + teasers as a buyer sees them
```

`AppInfo.screenshotMode` is `!kReleaseMode && bool.fromEnvironment(...)`, so a
release build with the define set cannot give Pro away.
`test/screenshot_mode_release_guard_test.dart` pins that. Demo values in
`lib/core/utils/screenshot_seed.dart`. `SCREENSHOT_LOCKED` is the run that
produces the IAP review screenshot both consoles want.

### Things later stages must know

1. **Permissions changed.** `flutter_local_notifications` was declared but
   never imported, contributing `POST_NOTIFICATIONS` + `VIBRATE` with nothing
   to justify them. Removed. Merged debug manifest now has exactly four
   entries, none of them runtime: `INTERNET`, `ACCESS_NETWORK_STATE`,
   `com.android.vending.BILLING` (all from `in_app_purchase`) and the AndroidX
   `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. No exact-alarm permission.
   Verified by parsing the merged manifest, not grepping.
2. **The live 1.0.0+4 binary has no billing permission; 1.1.0+5 does.** Expect
   the Play data-safety and permissions review to differ from last time.
3. **Reminders do not remind.** No notification is ever scheduled.
   **Store copy must not promise alerts or notifications.** Also,
   `RemindersNotifier` keeps its list in memory and may not persist — worth a
   look at stage 3/4.
4. **Android backup is now off** (`allowBackup="false"` + `backup_rules.xml` +
   `data_extraction_rules.xml`) so the `pro_unlocked` flag cannot ride a
   restore onto another store account.
5. **The test suite had never run.** Every test imported
   `package:redundancy_toolkit/` while the pubspec package is `byebyejob` — so
   `flutter test` failed at load. Fixed; the suite is real now.
6. Analyzer was at 51 issues (deprecated `withOpacity`, unused imports and
   locals) and is now clean, so stage 4 starts from zero noise.
7. **`AppInfo.privacyPolicyUrl` is unverified** —
   `https://mksoft-ltd.github.io/byebyejob/privacy_policy.html` follows the
   house convention but the repo is not pushed. Stage 7 must confirm 200 and
   that it matches what both stores have on file.
8. Docs: **`docs/PRODUCT_SPEC.md`** (features, screen map, data model,
   permissions with justifications, gaps) and **`assets/data/SOURCES.md`**
   (rate provenance + refresh procedure).

---

## Stage 2 — design (ui-designer, 2026-08-06)

Gate: `flutter analyze` — **0 issues in files this stage touched** (one
`unnecessary_import` remains in `lib/features/reminders/screens/reminders_screen.dart`,
which belongs to stage 3's in-flight work, not this stage) ·
`flutter build apk --debug` **OK, with the new icon verified inside the APK**
(`res/mipmap-anydpi-v26/ic_launcher.xml`, all five mipmap densities and both the
foreground and monochrome drawables) · `flutter build ios --debug --no-codesign`
**OK** after the storyboard edit.

Deliverables: `store_assets/BRAND.md`, `store_assets/README.md`,
`store_assets/screenshot_specs.md`, `store_assets/branding/` (generator + all
art), `store_assets/screenshots/` (frame system + 18 rendered frames).

### The icon was replaced, not polished

The live Play listing's icon was a rendered scene — blue toolbox, wrench,
clipboard with three ticks, a £, a $, two coins and a swoosh. Four reasons it
goes, in order of cost:

1. **Illegible at launcher size.** Seven objects in a 48 px square.
2. **Off-palette.** Sky blue `#4A9BD9` and lime `#7ED957` against an app built
   from navy `#1E3A5F` and teal `#00897B`. The icon and the product did not
   look like the same app.
3. **The metaphor was the old repo name.** A toolbox is `redundancy_toolkit`.
4. **Coins and currency glyphs are the wrong shelf signal** for a UK/US
   employment app — that is where payday-loan and claims-management apps live.

With **0 installs** there is no recognition to protect, and Play allows a live
listing's icon to be updated on any release. The in-app palette was **kept** —
it is genuinely right for the domain — and the new mark is built from it.

**The new mark ("the floor"):** a shield, paper-white above and teal below,
split by a single step — flat, then rising. The flat part is the statutory
minimum; the step is what knowing it does for you. One closed silhouette, two
colours, no text. Geometry is constants in
`store_assets/branding/make_branding.py`; two sizings are **computed**
(`coverage_for_round_mask`) because this mark's farthest-from-centre point is a
top corner of the shield, giving span/max-radius of 1.48 where the usual 78%/60%
rules of thumb assume ~2 — eyeballing would have put the shoulders outside a
round launcher mask. Verified by compositing the foreground under a 288 px round
mask with the 264 px safe circle drawn on top, and by looking at the 48 px
preview.

### Six palette tokens failed WCAG AA — corrected in `lib/core/constants/app_colors.dart`

**This is a real defect stage 4 would otherwise find, and it was widespread.**
Measured as text against the surface each token is actually painted on:

| Token | Was | On white | Now | Worst surface now |
|---|---|---|---|---|
| `textTertiary` | `#999999` | **2.85** | `#6D6D6D` | 4.54 |
| `warning` | `#FFA726` | **1.94** | `#9E5E00` | 4.53 |
| `info` | `#64B5F6` | **2.21** | `#1565C0` | 5.00 |
| `success` / `positive` | `#4CAF50` | **2.78** | `#2E7031` | 5.25 |
| `error` / `negative` | `#E57373` | **2.99** | `#C62828` | 4.81 |
| `neutral` | `#9E9E9E` | **2.68** | `#6D6D6D` | 4.54 |

Two things made it worse than the white column suggests:

- **`textTertiary` is never a fill, only ever a foreground**, and it carries the
  bottom navigation's unselected labels on every screen, every field hint, and
  the source and disclaimer lines under the results — the text this app most
  needs a stressed user to be able to read.
- **The status colours are painted on their own 10% tint** (`InfoCard` derives
  the card background from the same colour), so the binding surface is darker
  than white. Warning measured **1.81:1** in that combination.

The corrections are the same hues taken to the Material 800 register, so nothing
was flattened to grey. `accent` `#00897B` was deliberately left alone at 4.32:1
— it clears the 3:1 non-text floor and darkening it would have moved the brand
teal including in the icon; the rule "accent for icons and large figures,
`accentDark` for accent-coloured text under 18px" is written into
`app_colors.dart`. Full table and reasoning in `store_assets/BRAND.md`.

### Launch screens: a real light/dark defect, now fixed

Both platforms were on stock Flutter templates using `?android:colorBackground`
and a white storyboard, with a blank 1×1 placeholder image. Under
`Theme.Black.NoTitleBar` in `values-night`, `?android:colorBackground` is
**black** — so a dark-mode phone flashed black and then loaded a near-white app.

Everything is now `#F5F7FA`, the app's own scaffold colour, in **light and dark
on both platforms**: `values/window_background.xml` (its own file, because
`flutter_launcher_icons` owns `colors.xml` and rewrites it every run), both
`launch_background.xml` drawables, `NormalTheme` in all four value buckets, new
`values-v31`/`values-night-v31` setting `windowSplashScreenBackground` for the
Android 12+ SplashScreen API, and the iOS storyboard as a literal colour so it
does not follow the device appearance. iOS `LaunchImage` is now the mark
inverted for light ground (navy above the step, teal below) at 96 pt.

`flutter_native_splash` was deliberately **not** added — hand-wiring avoids its
habit of reindenting all of `Info.plist` and rewriting the storyboard from its
own template.

### Things later stages must know

1. **`flutter_launcher_icons` 0.14.4 corrupted the pbxproj again**, exactly as
   on the sibling apps: it overwrote the *project-level*
   `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` with the
   string `AppIcon` in both build configurations. Reverted to `YES`. **This repo
   is not under git**, so back the pbxproj up before ever re-running
   `dart run flutter_launcher_icons`. Documented in `store_assets/README.md` §2.
2. **Retired art deleted.** `assets/icons/app_icon_source.png` (686 KB, bundled
   into the APK via the `assets/icons/` glob despite being referenced by
   nothing) and `assets/marketing/feature_graphic.html`. Both are superseded by
   `store_assets/branding/`.
3. **`pubspec.yaml` gained a dev dependency**, `flutter_launcher_icons ^0.14.4`,
   plus its config block. The art it consumes lives outside `assets:` on
   purpose — it is a build-time source, not a bundled asset.
4. **Screenshots: specs and frames are ready, captures are not.** All 18 frames
   (6 screens × 3 canvases) render today with a branded "CAPTURE MISSING" card
   naming the screen, the state it needs and the exact `--dart-define` run that
   produces it. Stage 7 drops raws into `store_assets/screenshots/raw/{ios,android}/`
   and re-runs `render.sh`; nothing else changes. No emulator captures were
   taken at this stage.
5. **Two capture runs, not one.** 01–05 come from `SCREENSHOT_MODE=true`; 06
   (the paywall) needs `SCREENSHOT_LOCKED=true` as well, and that same capture
   is the IAP review screenshot both consoles want.
6. **Copy constraints are encoded in `screens.js`, not just prose** — no
   currency figures in any headline or subhead, no "remind/alert/notify"
   anywhere (nothing schedules a notification), never advise, and no "never
   touches the internet" absolute. Stage 5 should reuse these when drafting the
   store description; the shot-04 note explains why `/more/reminders` must not
   be the screenshot for "Know what to do next".
7. **No iPad screenshot set.** Nothing has been laid out or tested at that
   width. If stage 6 confirms iPad support, `screenshot_specs.md` needs a
   2064 × 2752 block and the screens re-shot.
8. **The app is light-theme only and that is now load-bearing.** Both launch
   screens assume it. Adding a `darkTheme` means revisiting them *and* the
   status-bar overlay pinning from stage 1 — see `BRAND.md`, Colour palette.

### Addendum, 2026-08-06 — shots 01/02 framing conflict, resolved

Stage 3 measured the UK results page on a real 393 × 852 surface and found two
of the shots uncapturable as originally specified: the page is **2,058 logical
pixels of scroll**, so shot 01's "total *and* the guidance line" is a 1,177 px
span into an 852 px screen, and shot 02's "tax rows *and* a source link" are
~1,200 px apart. `docs/TEST_PLAN.md` §4 has the measurements.

**Decision: accept the harness's split. No `lib/` change.** The alternative was
reordering the results page so the disclaimer sat above the export card, and
that was rejected on product grounds before pipeline ones — a disclaimer belongs
at the *end* of a result as a closing caveat, and hoisting it above the export
call-to-action would be designing the product around its own store listing. It
would also have been a `lib/` edit while 4a/4b were reading the file.

**The part option (a) did not cover on its own: shot 02's copy had to change.**
It read "Every figure shows its working" with a subhead naming income tax and
National Insurance — none of which is in the frame the harness produces.
Accepting the split without rewriting would have shipped a card that promises
working and shows links. Shot 02 is now:

| | Was | Now |
|---|---|---|
| Screen name | Calculator — tax breakdown and sources | Calculator — official sources and the guidance line |
| Headline | Every figure shows its working | **Not our numbers. The law's.** |
| Subhead | Income tax and NI, with the official source beside it | **Every figure links to GOV.UK or ACAS. Check it yourself.** |

Card 01 is unchanged in copy; its spec now names the five elements the harness
actually pins and states that the guidance line is carried by 02. Shot 05 was
tightened the same way — the estimated-liability note is the single required
element, with the bracket rows wanted but not load-bearing — so the next device
measurement does not produce a third round trip.

**The tax story survives on card 01**, which frames Gross Total and Net Total
together. The band-by-band rows were a nice-to-have; "here is what you actually
take home" is the part that matters.

`02_breakdown` **keeps its slug** even though it no longer frames a breakdown.
Renaming means changing `integration_test/screenshots_test.dart`,
`screens.js` and `render.sh` in lockstep, and a mismatch silently renders a
"capture missing" card instead of failing. Noted in all three places.

**General rule now written into `screenshot_specs.md` §4a:** a results shot
names **one** required element. If a card needs two, measure the gap first —
`scrollSoThat` will frame either one and silently drop the other.

All 18 frames re-rendered against the new copy; every accent phrase still
resolves inside its headline.

---

## Stage 3 — test (mobile-qa-architect, 2026-08-06)

Gate: `flutter analyze` **0 issues** · `flutter test` **249 passing, 0
failing**, 13s. Both figures are from a real run, not an estimate.

Full coverage map, risk table, harness commands and the manual device
checklist are in **`docs/TEST_PLAN.md`**. Only what later stages must act on is
repeated here.

### Tests added, by area

| Area | File | Tests |
|---|---|---|
| UK redundancy engine | `test/calculation_service_uk_test.dart` | 35 |
| US severance engine | `test/calculation_service_us_test.dart` | 33 |
| Federal WARN Act | `test/warn_act_test.dart` | 20 |
| Purchase plumbing (mocked `in_app_purchase`) | `test/purchase_service_test.dart` | 28 |
| Paywall | `test/paywall_screen_test.dart` | 24 |
| Reminders (incl. the persistence fix) | `test/reminders_test.dart` | 18 |
| PDF export | `test/pdf_export_service_test.dart` | 13 |
| Calculator flow | `test/calculator_flow_test.dart` | 10 |
| Pro navigation / no dead ends | `test/pro_navigation_test.dart` | 8 |

Stage-1's 61 tests were kept as-is. `test/widget_test.dart` was deleted — four
`expect(total, greaterThan(0))` assertions the engine files now cover properly.

**Every expected figure in the engine tests was worked out by hand** from ERA
1996 s162/s86, the 2026/27 tax and NI thresholds and the Rev. Proc. 2025-32
tables, then written down. None is a recording of what the code returned, so
the tests can disagree with the implementation — and on the first run they all
agreed. **No arithmetic defect was found in either calculator.** The stage-1
HOH fix and the WARN 33% fix are both pinned, including one person either side
of the 33% boundary (98 vs 99 out of 300).

### RemindersNotifier verdict: it was broken, and it is fixed

Reminders were held in memory with a comment saying Hive would be used "in
production". Every deadline a user entered — end of consultation, settlement
signing date, when notice runs out — was gone on the next launch, and they
would not find out until the date had passed.

Fixed narrowly in `lib/features/reminders/screens/reminders_screen.dart`: JSON
in the existing `settings` box, matching `SettingsNotifier` and
`CountryNotifier`. Unreadable data starts the session empty and is left on disk
rather than deleted. `toggleComplete` now uses `copyWith` rather than
reconstructing the object field by field. **Nothing schedules a notification
and nothing should** — store copy still must not promise alerts.

### Things later stages must know

1. **PDF export silently drops non-Latin-1 characters** (`—`, `…`, curly
   quotes). dart_pdf logs to stdout and emits nothing; the document still
   saves. No shipped string hits it today, but `AppStrings.calculatorDisclaimer`
   is shared between the UI and the PDF, so a copy edit is one character away
   from corrupting a paid export. A guard test fails if any string reaching the
   document goes above U+00FF. **Stage 4a decides** whether to embed a Unicode
   font.
2. **iOS simulator screenshot capture does not work.** `binding.takeScreenshot`
   returned the launch screen for four different screens — byte-identical, md5
   `656a3845c227878910f6c9e53c53cf53`. The harness's widget assertions passed at
   the same time, so the app was on the right screens; the grab gets the launch
   storyboard layer. `convertFlutterSurfaceToImage` is Android-only.
   `test_driver/integration_test.dart` now supports host-side capture via
   `SCREENSHOT_SIMULATOR_UDID` + `xcrun simctl`, which produces real frames —
   but clear any system alert off the simulator first (this machine had an
   "Apple ID Verification" dialog on screen). **Stage 7: capture on Android.**
   And check the md5s differ after any capture run.
3. **Two of stage 2's screenshot specs cannot be framed on a phone.** Measured
   on 393 × 852: shot 01 wants the total (y=1429) and the guidance line
   (y=2555) together — 1,177px into 852. Shot 02 wants the tax rows and a
   source link, ~1,200px apart. The harness frames the best achievable split
   (01 = totals + breakdown rows, 02 = official sources + guidance line) and
   asserts exactly that. **Stage 2 owns the resolution** — either reorder the
   results page so the disclaimer sits above the export card, or accept the
   split.
4. `05_us` is the one harness step not yet green on device: the US severance
   form is not covered by `ScreenshotSeed` (only the UK form is), so the
   harness fills it by hand and the run did not reach a result. A date-landed
   assertion now fails at the real cause. `06_pro` has not been run.
5. `AppStrings.viewSources` is referenced nowhere — dead constant, safe to
   delete at 4a. Sources render under "Official Sources" via `SourcesSection`.
6. `integration_test` was added to dev_dependencies; `test_driver/` is new.
7. Widget tests must not touch a real Hive box. A write started under the fake
   clock never finalises and hangs the whole test file at shutdown *after*
   every test reports as passed. `test/support/memory_box.dart` exists for
   this; `docs/TEST_PLAN.md` §6 has the detail.

---

## Stage 4a fix round — CR-5 + SEC-3 (flutter-architect, 2026-08-06)

Gate: `flutter analyze` **0 issues** · `flutter test` **294 passing, 0 failing**
(was 261). Signing untouched.

The Documents tab was two halves of one defect and both were fixed together:
the list was in memory only, so every attached settlement agreement was lost on
restart (CR-5), while `file_picker`'s cache copy of each file stayed on disk
forever and in-app **Delete** never touched it (SEC-3). The user was wrong in
both directions — "I saved it" and "I deleted it".

The feature was kept, not cut. What it does now:

- **Attach** copies the picked file into
  `getApplicationDocumentsDirectory()/documents`, then deletes the picker's
  cache copy — but only when that copy sits inside the temporary directory. On
  desktop `file_picker` returns the user's *original* file path, and deleting
  whatever came back would have destroyed it.
- **Restart** restores from a JSON index in the shared `settings` box, the
  same shape as stage 3's reminders fix. Entries whose file has gone are
  dropped, and the pruned index is written back.
- **Delete** removes the file and the entry, then sweeps `<temp>/file_picker`
  for remnants left by earlier versions.
- **Launch** clears the picker cache once, for everything uploaded before this
  fix.

Two things worth carrying forward:

1. **The index stores the file *name*, not a path.** `StoredDocument.filePath`
   became `storedFileName`, and the directory is resolved once in `main()` and
   overridden into `documentStoreProvider`, like the Hive box. On iOS the app
   container is a UUID directory that changes on **every app update**, so an
   index of absolute paths would fail every existence check after an update —
   and the missing-file prune would then silently delete the user's entire
   document list. Anything storing a file path in this app must do the same.
2. **The plugin's `clearTemporaryFiles()` is called at launch and nowhere
   else.** On Android it deletes exactly `cache/file_picker/`; **on iOS it
   empties the whole temporary directory**, which is where `PdfExportService`
   writes the exported calculation before handing it to the share sheet
   (SEC-2). Calling it from the delete path could truncate a file the user is
   mid-share on. Everywhere else uses a targeted directory sweep.

**A second defect surfaced while testing.** The document id was
`DateTime.now().millisecondsSinceEpoch` and the id also names the file on disk,
so two documents attached inside the same millisecond shared a file name: the
second overwrote the first's file, and deleting either took both. Ids are now
disambiguated against the list. (`RemindersNotifier` generates ids the same way
but nothing there is named after the id — left alone.)

**Android backup: no change needed, and verified rather than assumed.**
`getApplicationDocumentsDirectory()` on Android is
`context.getDir("flutter", MODE_PRIVATE)` = `<data>/app_flutter`, so the
documents sit at `app_flutter/documents` — a **sibling of `files/`**, which
means `domain="file"` does *not* cover them. `domain="root"` does: in AOSP's
parser (`FullBackup$BackupScheme`, android-36) the root token resolves to
`getDataDir()`, and both a missing path attribute and `path="."` canonicalise
to that directory. `backup_rules.xml` and `data_extraction_rules.xml` (both
`<cloud-backup>` and `<device-transfer>`) already exclude it — the same rule
stage 4b verified against the Hive box, which lives in the same directory.
Neither rule file was edited.

Files: `lib/services/document_store.dart` (new),
`lib/features/documents/screens/documents_screen.dart`,
`lib/models/document.dart` (+ generated), `lib/main.dart`,
`test/documents_test.dart` (new, **33 tests**), `docs/PRODUCT_SPEC.md`
§ Data model (it claimed two Hive boxes that never existed), and resolution
notes in `docs/audits/code-review.md` (now `Verdict: PASS`) and
`docs/audits/security.md`.

---

## Stage 4b — security (mobile-security-auditor, 2026-08-06)

Gate: `flutter analyze` **0 issues** · `flutter test` **260 passing, 0 failing**
· `flutter build apk --release` **OK** · `flutter build ios --release
--no-codesign` **OK**. Full audit in **`docs/audits/security.md`**.
**`Verdict: PASS`** — overall risk **Low**, no Critical or High finding remains.

Signing configuration was not touched.

### The one High, and why it was graded that way

`ios/Runner/Info.plist` declared two purpose strings that described a product
this app is not:

```
NSCameraUsageDescription      "…capture document photos for analysis."
NSPhotoLibraryUsageDescription "…upload document images for analysis."
```

Both were `flutter create` leftovers. No call site touches a camera or
photo-library API — the single `file_picker` call is
`pickFiles(type: FileType.custom)`, which routes to the document picker and
needs no permission.

Nothing leaked and no attacker is involved, so the grade comes entirely from the
collision: this is the app's **first** Apple submission, it will be filed as
**"No data collected"**, and its listing says the user's paperwork never leaves
the device. "Upload … for analysis" describes a server-side pipeline that does
not exist, and privacy-label contradictions are a leading cause of Apple privacy
rejections. It had also propagated into `docs/PRODUCT_SPEC.md`, which asserted
the plist declared *no* `NS*UsageDescription` keys — so stage 6 would have
cleared it without reopening the file. Both keys removed; the spec now records
what was there and why it went.

### Things later stages must know

1. **Two Medium findings are open and both belong to stage 4a, not to me.**

   - **Documents does not persist and its Delete does not delete.**
     `DocumentsNotifier` is `super([])` with a *"would use Hive in production"*
     comment, so the list dies on every restart — but `file_picker` copies each
     chosen file into the app cache and **nothing ever removes it**. Press
     Delete on a settlement agreement and the card goes; the PDF stays. Also
     note `docs/PRODUCT_SPEC.md` § Data model claims "Documents and reminders
     live in their own Hive boxes" — reminders do (stage 3 fixed that),
     **documents do not**. I did not patch this: the right fix depends on
     whether Documents ships at all, and bolting cache cleanup onto a feature
     that loses its own index each launch would delete files a rebuilt UI still
     lists.
   - **`file_picker` is the most expensive dependency in the project.** Under
     Swift Package Manager (which is what Flutter 3.44 uses here — `pod install`
     installs Flutter alone) it links **six** third-party packages
     unconditionally: DKImagePickerController, DKCamera, DKPhotoGallery,
     SDWebImage, SwiftyGif, TOCropViewController. **Three are pinned to mutable
     git branches** on personal repos, including one branch named `4.3.9` that
     looks like a tag and is not. There is no SPM equivalent of the CocoaPods
     `PICKER_MEDIA=false` opt-out. If Documents is cut or moved to a
     document-picker-only plugin, all six go away — and so does the standing
     condition on SEC-1.

2. **`Package.resolved` must be committed and left alone.** It pins exact
   revisions for those six packages and is what makes builds reproducible
   despite the branch pins. It is deliberately **not** git-ignored. Never run
   Xcode's *Update to Latest Package Versions* before a release; if a resolve
   moves, diff the revisions before shipping.

3. **`Generated.xcconfig` was found configured for the screenshot harness** —
   `FLUTTER_TARGET=integration_test/screenshots_test.dart` with
   `SCREENSHOT_MODE=true` in the base64 `DART_DEFINES`. **The paid unlock was
   never at risk**: `AppInfo.screenshotMode` is `!kReleaseMode && …`, both
   compile-time constants, so release folds it to `false` — the guard works. The
   real risk was an Xcode **Archive** shipping the test harness as the app entry
   point. Reset by this stage's release build and now git-ignored, but **stage 7
   must build with `flutter build ipa`, never an Xcode Archive against whatever
   the last screenshot run left behind.**

4. **`.gitignore` is now fit for a public repo.** The two that mattered —
   `android/key.properties` and `android/app/keystore/` — were already correct,
   and no credential was found exposed. Added: bare `*.jks` / `*.keystore` /
   `key.properties` backstops, Apple credential patterns (`*.p8`, `*.p12`,
   `*.mobileprovision`, `*.cer`, `.env`) for the fastlane work at stage 7,
   `/android/local.properties`, `ios/Flutter/Generated.xcconfig`, `ios/Pods/`,
   `ios/.symlinks/`, `.gradle/` and the desktop ephemerals.

5. **Release build runs no R8.** `android/app/build.gradle.kts` release block
   sets only `signingConfig` — no `isMinifyEnabled`, no `isShrinkResources`, no
   proguard rules, against house-facts §7. Confirmed on evidence: the release
   APK carries `Lcom/froggyeye/byebyejob/MainActivity;` unobfuscated. Graded
   **Low** — there is no secret in the binary to protect, and the statutory
   tables are published by GOV.UK and the IRS. **Not applied here on purpose:**
   enabling R8 without proguard rules on an app that is *already live* risks
   breaking `in_app_purchase` reflection paths, and broken billing on an update
   is far worse than readable class names. Stage 7 adopts the house pattern with
   a signed build and an on-device purchase test, or records the deviation.

6. **Privacy labels: "Data Not Collected" (Apple) and "No data collected"
   (Play) are both supportable** — verified, not assumed. Every pod privacy
   manifest in the iOS graph declares zero collected data types and no tracking
   (this is the check that sank the same claim on `passport_photo_app`, where ML
   Kit declared Device ID + analytics). **The Play answer rests on the Billing
   carve-out, not an empty binary**: the AAB does contain Play Billing's
   Firelog telemetry components. That carve-out holds only while **no store
   text, screenshot caption or policy line claims the app never uses the
   internet.** "Works offline", "no account needed" and "your data stays on your
   device" are all fine; "never touches the internet" is not. Stage 2 already
   encoded this in `screens.js` — it applies to the long description too.

7. **The privacy policy now covers the purchase, and the wording was checked
   against the code.** `entitlementProvider.init()` is **not** watched at app
   root — only Pro-aware screens watch `isProProvider` — so the store is first
   contacted when the user opens a screen that offers Pro, not at cold start.
   The policy says exactly that, avoiding the "only when you buy" phrasing that
   was inaccurate on `sleepy_clock`. Both copies (`privacy_policy.md` and
   `assets/legal/privacy_policy.md`) are byte-identical and must stay so.
   Content is correct; **hosting is still outstanding** —
   `AppInfo.privacyPolicyUrl` 404s until stage 7 pushes the repo.

8. **Restated because it is a privacy claim, not just copy:** nothing in the app
   schedules a notification, so no store metadata may promise reminders, alerts
   or notifications.

---

## Stage 5a — metadata / growth (growth-monetization, 2026-08-06)

Deliverables: **`docs/ASO.md`** (competitor set, titles/subtitles/keywords per
locale, categories, description direction, growth plan) and
**`docs/MONETIZATION.md`** (price sanity-check, product IDs, gates, console
work, v1.2 ideas, risks). `release-manager` writes the fastlane files from
those two.

Competitor data pulled **live** from the iTunes Search API (`gb`, `us`) and
Google Play search + listing pages (`gl=GB`, `gl=US`) on 2026-08-06. Not from
listicles.

### Two corrections to stage 0 that change what stages 6 and 7 do

**1. ByeByeJob is already live on the App Store.** Stage 0 recorded "Apple has
no app record yet … iOS is a genuine first release". The record exists:

| Field | Live value |
|---|---|
| App Store ID | **6757801661** |
| Released | **2026-01-15**, v1.0, never updated |
| Price | **£3.99 / $3.99 — paid** |
| Primary category | **Utilities** (secondary Business) |
| Screenshots on file | 9 iPhone, **6 iPad** |
| Ratings | 0 |

So: nothing to create, the "ByeByeJob" name question is closed (it is ours),
iOS is an **update**, and **iPad is already a declared device family** —
`store_assets/screenshot_specs.md` §2 assumes there is no iPad set, but stage 6
is now deciding whether to *remove* a device family the listing advertises, not
whether to add one. That needs deciding before the build is submitted.

**2. Both stores currently sell the app paid.** Apple £3.99/$3.99; Play £3.59
GB / $3.99 US, with a "Buy" button and no in-app products. This release is a
**paid → free conversion on both stores**, and **Play's is irreversible**
("Once your app has been offered for free, the app can't be changed to paid").
It is the right call — 0 installs after seven months means the paid model has
already been tested and returned nothing — but stage 7 should click it knowing
it is permanent.

### The finding that shapes the whole plan

**The niche is unclaimed and nobody has ever won it.** Six apps compete here
across both stores, and **not one has a single rating**; the most successful has
**ten Play installs**. Apple's `gb` storefront exhausts relevant results for the
bare query `redundancy` at position two and then serves a storage cleaner and an
idle game. Our own listing appears in **none** of the Play top-14 for
`redundancy calculator`, `redundancy pay`, `severance calculator`, `severance
pay` or `settlement agreement`, on either locale — because the Play title is the
single word "ByeByeJob" (9 of 30 characters, zero query terms), the iOS category
is Utilities, and the app is behind a Buy button.

Evidence the demand is real sits one shelf over: **UK Salary Calculator 2026/27
has 1,606 ratings at 4.8** and a sibling has 3,116 — both free, both **Finance**.

### Headline recommendations

| Field | en-GB | en-US |
|---|---|---|
| Play title (30) | `ByeByeJob: Redundancy Pay UK` | `ByeByeJob: Severance Pay & Tax` |
| iOS name (30) | `ByeByeJob: Redundancy Pay UK` | `ByeByeJob: Severance & Layoff` |
| iOS subtitle (30) | `Statutory pay calculator` | `Pay, tax and offer calculator` |
| Category | **Finance** primary, Business secondary (both stores) | same |

iOS keyword fields, both exact-counted, in `docs/ASO.md` §2.3. The en-GB/en-US
split is not cosmetic here: the UK has a statutory floor and the US has none, so
the two locales describe genuinely different promises. Live precedent that
per-locale App Store names render — the rival *Settle* ships as "Settle:
Employee Benefit" on GB and "Settle: Severance Calculator" on US from one
`trackId`.

Price: **£4.99 holds** (the only paid rival doing the same job is £8.99 upfront
with no free tier). US: **set $4.99 explicitly** rather than auto-converting — a
documented departure from the sleepy_clock precedent, reasoned in
`docs/MONETIZATION.md` §4.

### Things `release-manager` and stage 6 must not get wrong

Full list in `docs/ASO.md` §7. The five that cost the most:

1. **The live descriptions on both stores break four of this pipeline's copy
   rules** and must be replaced, not edited: *"Know exactly what you're owed"*
   (advice framing, and false for the US), *"KNOW YOUR RIGHTS"*, *"Key dates and
   deadline reminders"* (**nothing schedules a notification**), *"Analyze
   settlement agreements"* (the explainer is keyword matching on a curated
   clause library). Also *"No accounts, no cloud, no tracking"* → use the
   stage-4b line, `No ads. No account. Your figures stay on your phone.`
2. **US copy must never promise a legal entitlement or a comparison against a
   legal minimum.** True for en-GB, false for en-US — the app itself says so at
   `lib/features/offer_comparison/screens/comparison_screen.dart:286`.
3. **No government body (GOV.UK, ACAS, IRS, DOL) in the app name, subtitle or
   keyword field.** Fine in the description body as sourcing; in an *indexed*
   field it reads as an affiliation claim.
4. **iPad** — see correction 1 above.
5. **Privacy policy URL mismatch**: Apple has
   `raw.githubusercontent.com/mksoft-ltd/byebyejob/…/privacy_policy.md` on file;
   `AppInfo.privacyPolicyUrl` is `mksoft-ltd.github.io/byebyejob/privacy_policy.html`.
   Support URL on both live listings is `froggyeye-ltd.github.io`, not the house
   `froggyeye.com`.

### Open founder decision, flagged not taken

**Countries.** Play is live in 172; the app models UK and US only. Pruning to
GB + US is recommended on a reversibility argument (territory availability
swings both ways, unlike the price change) and because the first ten ratings
decide this app's fate while every rival sits at zero. Sharper on Apple: the
en-GB localization is what several non-UK English storefronts fall back to, so a
"UK"-titled listing would display to Australian and Irish users. Trade-off both
ways in `docs/ASO.md` §8 — **not decided here.**

---

## Stage 5b — metadata / release copy (release-manager, 2026-08-07)

Every field was written from `docs/ASO.md` and `docs/MONETIZATION.md`, checked
against the code, and then **measured against its store cap in a script** rather
than eyeballed. `sleepy_clock`'s fastlane layout was the template.

### Files written

**iOS** — `ios/fastlane/metadata/`
`copyright.txt` (© 2026 Froggy Eye Ltd) · `primary_category.txt` **FINANCE** ·
`secondary_category.txt` **BUSINESS** ·
`en-GB/` and `en-US/` × { `name`, `subtitle`, `keywords`, `promotional_text`,
`description`, `release_notes`, `privacy_url`, `support_url`, `marketing_url` } ·
`review_information/` × { `first_name` Kevin, `last_name` Lam,
`email_address` info@froggyeye.com, `phone_number` +447415533188,
`demo_account_required` **false**, `notes` } ·
`ios/fastlane/app_privacy_details.json` = `{"data_protections":[{"id":"DATA_NOT_COLLECTED"}]}`

**Android** — `android/fastlane/metadata/android/`
`en-GB/` and `en-US/` × { `title`, `short_description`, `full_description`,
`changelogs/5.txt`, `changelogs/default.txt` } ·
`android/fastlane/data_safety_answers.md`

**Repo** — `privacy_policy.md` (rewritten), `assets/legal/privacy_policy.md`
(kept byte-identical), `privacy_policy.html` (new, for the canonical Pages URL),
`store_assets/store_listing/review_notes_full.txt` (the uncut review notes).

### Cap verification — 0 over-length, and where the headroom is thin

| Field | Used / cap |
|---|---|
| Play en-US title | **30 / 30** — exactly at the limit |
| iOS en-GB keywords | **100 / 100** — exactly at the limit |
| iOS en-US keywords | 98 / 100 |
| iOS en-GB description | 3991 / 4000 |
| iOS en-US description | 3979 / 4000 |
| ASC review notes | 3979 / 4000 |
| Play en-GB short description | 79 / 80 |
| Play en-GB changelog | 489 / 500 |

The two fields at exactly their cap are the ones a console counter could
disagree with. **Play en-US title fallback: `ByeByeJob: Severance Pay Tax` (28)**
— drops only the ampersand, per `docs/ASO.md` §2.1. If the iOS en-GB keyword
field is rejected, drop the trailing `,exit` (95 chars).

### Compromises the caps forced

1. **The ASC review notes were cut from 7,880 characters to 3,979.** The uncut
   version — which carries the full permission rationale, the per-feature Pro
   walkthrough, the localization explanation and a five-step test script — is at
   `store_assets/store_listing/review_notes_full.txt`. Nothing load-bearing was
   dropped from the shipped version: the paid→free conversion, the "listing is
   replaced, not edited" note, the IAP location and exactly what it gates, that
   the calculator is ungated, restore reachability (3.1.1), the privacy-policy
   link on the paywall (5.1.1(i)), zero permissions, Data Not Collected, the
   Finance-category justification, the "nothing schedules a notification" line
   and a test script all survive. What went was elaboration, not fact.
2. **The en-US description lost the "UK mode" paragraph's second half** and
   several bullet elaborations to fit 4000.
3. **No currency figure appears in any store field** (`docs/ASO.md` §7.3). That
   costs the en-GB description the two most quotable UK numbers — the week's-pay
   cap and the tax-free termination threshold — which are described in words
   instead. It also means the description does not go stale on 6 April 2027.

### Copy audit — run as a script, not a read-through

A regex pass over every shipped `.txt` in both fastlane trees, checking for:
alert/reminder promises · advice framing ("know your rights", "know exactly") ·
network absolutes ("never touches the internet", "nothing ever leaves your
device") · document-analysis claims · currency figures · guarantees ·
government bodies in an **indexed** field (name/subtitle/keywords/title/short
description).

**Three hits, all in the review notes, all denials** — "the 1.0 copy claimed
things the build does not do, e.g. *deadline reminders*", "no … notifications or
tracking", and "NOTHING SCHEDULES A NOTIFICATION". **Zero hits in any
customer-facing field.** All four of the live listings' violations named in
`docs/ASO.md` §7.2 are gone, because the text is replaced rather than edited.

The privacy line that ships is the stage-4b-approved one — **"No ads. No
account. Your figures stay on your phone."** — and both long descriptions then
state that the app talks to the store for price, purchase and restore. That is
what keeps the Play "No data collected" carve-out defensible; it is written up
in `android/fastlane/data_safety_answers.md` §1.1 with the exact quotes checked.

### Data safety headline answers

Collect or share user data **No** · advertising ID **No** · login restriction
**No** · IARC **All other app types**, digital goods **Yes** (changed from the
live rating), everything else **No** · target audience **18+** · government app
**No** · financial features **none of the above** · news **No** · health **No** ·
permission declarations **none apply, file none** · Play category **Finance**.

### Privacy policy — what changed and why

The policy predated both the attached-documents feature and the persistence
work. Added: what the app stores and where (naming key dates and documents),
a **Documents you attach** section stating that the file is copied into an
app-private folder, that the picker's cache copy is deleted, that nothing is
sent anywhere, and that deleting a document deletes the file rather than just
the list entry; a **Key dates** section stating plainly that the app schedules
no notifications; an **External links** section stating that government links
open in the user's own browser and that Froggy Eye Ltd has no affiliation; a
**Sharing and exporting** section for the PDF; and Android backup exclusion.
Removed the phrase **"Uploaded documents"** — the SEC-1 lesson is that "upload"
in a privacy document contradicts a Data-Not-Collected label. Children's section
now says 18+, matching the Play target-audience answer.

`privacy_policy.html` is generated from the markdown and is what
`https://mksoft-ltd.github.io/byebyejob/privacy_policy.html` will serve.
**Both filed URLs must match whatever is actually served** — the live Apple
listing currently files the raw `.md` URL and `AppInfo.privacyPolicyUrl` points
at the Pages `.html`; stage 7 has to make one of them win and file it in both
consoles.

### Things stage 6 must scrutinise

1. **The Scottish-bands limitation is stated in the store copy and in
   `SOURCES.md`, but the app itself never says it.** `docs/PRODUCT_SPEC.md`
   claims "Scottish rates are not modelled **and the app says so**" — grep finds
   the string nowhere in `lib/`, only in a code comment at
   `statutory_rates.dart:82`. Either the app gains that line or the spec is
   wrong. Store copy is currently the *more* honest of the two.
2. **Northern Ireland.** The UK figures come from SI 2026/310, a GB order; NI
   sets its own limits. The app does not distinguish them and says nothing about
   it in the UI. The store copy and the review notes now disclose it as a
   limitation — **verify that is the right call** rather than a self-inflicted
   claim, and consider whether the UI should say it too.
3. **iPad.** Still undecided, and still blocking: the live listing carries six
   iPad screenshots and the live app declares iPad hardware, while
   `store_assets/screenshot_specs.md` §2 produces no iPad set. Dropping a device
   family the listing advertises, or shooting a 2064 × 2752 set, must be decided
   before the build is submitted.
4. **Play en-US title is exactly 30 characters** and iOS en-GB keywords exactly
   100. Fallbacks recorded above.
5. **The IARC digital-goods answer changes** from the live rating. The content
   rating questionnaire must be re-run, not inherited.
6. **Both privacy-policy URLs must resolve and agree** (see above), and the
   support/marketing URLs are now `https://froggyeye.com` rather than the live
   listings' `froggyeye-ltd.github.io`. Both need a 200 before submission.
7. **Countries remain a founder decision** (`docs/ASO.md` §8) — 172 today,
   recommendation is GB + US. Sharper on Apple, where en-GB is the fallback
   localization for other English storefronts and the name now ends in "UK".

---

## Stage 6 fix round — C-1 grandfather path (flutter-architect, 2026-08-07)

Gate: `flutter analyze` **0 issues** · `flutter test` **323 passing, 0
failing** (was 294) · `flutter build ios --debug --no-codesign` **OK**.
Signing untouched, paywall UX unchanged.

### The lookup C-1 asked for came back non-zero

App Store Connect → Sales and Trends, lifetime, `com.froggyeye.byebyejob`:
**1 unit sold on the App Store.** Play: **0 installs**. C-1 branched on this
number and this is the expensive branch — the review-notes sentence could not
just be softened, the app needed a grandfather path and a rebuild.

Three of the four Pro gates — letter templates, offer comparison, clause
explainer — shipped **unlocked** in the paid 1.0. Only PDF export is new. That
one customer must not open this update and find features they bought behind a
£4.99 paywall (Apple 3.1.1 / 3.1.2(a), and UK consumer law).

### Mechanism: plugin API + a Dart parse. No Swift, no platform channel.

The plugin API surface was checked rather than assumed
(`in_app_purchase 3.3.0` → `in_app_purchase_storekit 0.4.11`):

- `InAppPurchaseStoreKitPlatformAddition` exposes `sync()`,
  `presentCodeRedemptionSheet()`, `refreshPurchaseVerificationData()`,
  `setDelegate()`, `showPriceConsentIfNeeded()`. **Nothing that returns
  `originalAppVersion`.**
- `SKReceiptManager.retrieveReceiptData()` **is** usable and is what we use. Its
  native side (`FIAPReceiptManager.m`) is a plain read of
  `Bundle.main.appStoreReceiptURL`, base64-encoded. No network, no prompt.
- The StoreKit 2 wrappers (`sk2_*`) cover products, transactions and
  storefronts. There is **no `AppTransaction` wrapper**, so StoreKit 2's
  `AppTransaction.originalAppVersion` is not reachable through the plugin.

So the only two candidates were (a) plugin receipt bytes + our own parse, or
(b) a Swift addition to `Runner` calling `AppTransaction.shared`. **(a) won:**

- `AppTransaction` is **iOS 16+** and this app's deployment target is **13.0**.
  A v1.0 buyer on iOS 13–15 would have been silently excluded by (b), which is
  precisely the customer the fix exists for.
- Swift has no receipt parser either, so (b) would still need an `#available`
  fallback — two code paths, one of them untestable from `flutter test`.
- The parse in Dart is unit-testable against a synthetic receipt with the
  receipt layer faked, which is what stage 7's confidence rests on. A platform
  channel would have moved the interesting logic somewhere the suite cannot
  reach.

`lib/services/app_receipt.dart` walks the PKCS#7 SignedData container
(ContentInfo → `[0]` → SignedData → the encapContentInfo whose OID is
`1.2.840.113549.1.7.1` → OCTET STRING) and reads receipt attribute **19**,
`original_application_version`. On iOS that field is **`CFBundleVersion` at
first download** — the build number, not `CFBundleShortVersionString` — so a
1.0.0+4 buyer carries `"4"` forever.

`lib/services/grandfather_service.dart` turns that into an outcome against
`AppInfo.firstFreeBuildNumber = 5`.

**The signature is deliberately not verified.** Doing so means shipping Apple's
root and a full X.509 + PKCS#7 digest check to protect a £4.99 unlock that the
person in question has already bought once; a forged receipt buys an attacker
nothing sideloading would not. Written into the file so it reads as a decision
rather than an omission.

### The four properties C-1 implied, and how each is met

| Property | Implementation |
|---|---|
| On-device only | A file read. **`startRefreshReceiptRequest` is deliberately not called** — it can raise an App Store credentials sheet, which a silent background check must never do |
| Silent | No UI, no busy state, no spinner. `init()` runs it before the store call and nothing renders off it |
| Runs once | A settled answer writes `grandfather_checked`. An **unresolved** one deliberately does not — caching "no" on a receipt that was merely missing once would deny the real buyer permanently |
| Fail-safe | Missing receipt, unreadable receipt, non-DER bytes, absent field 19, a reader that throws: every one grants nothing and throws nothing |
| Never on Android | `Platform.isIOS` guard **before** any StoreKit call, pinned by a test asserting the reader was called zero times |

Grant lands in the same Hive `settings` box as a purchase, tagged
`pro_source = grandfathered_paid_v1` so it is distinguishable from `purchase`.

### Restore was made to actually work, not just asserted to

StoreKit will tell a v1.0 buyer there is **no in-app purchase to restore** —
there never was one. So `restore()` now re-runs the receipt check after the
store answers (`restorePurchases()` has just made StoreKit refresh the
receipt), and **ignores the cached answer**, because someone who taps Restore
has explicitly asked. Two tests cover it.

### ~~Sandbox / TestFlight: testers will see Pro unlocked~~ — WRONG, see round 2

This was the round-1 decision and it was a **Blocker (C-2)**: granting on the
sandbox's `"1.0"` would have handed Pro to **App Review**. Corrected below.
Testers now correctly see the locked state.

### A defect that got past `flutter analyze`

The first cut cached the "not applicable" answer on non-Apple platforms too.
That put a **Hive write on the launch path of every provider build**, and a real
Hive write started under `flutter_test`'s fake clock never finalises — so
`test/pro_gate_test.dart` **hung outright on its first test**, with `flutter
analyze` still reporting 0 issues and the two new test files passing in
isolation. The platform branch now returns `notApplicable` and writes nothing,
which is the better design regardless (re-deciding it is one boolean). Pinned
by an assertion that the box is empty after an Android-path `init()`.

This is the stage-3 note 7 lesson arriving from a new direction: it is not only
widget tests that must avoid a real box, it is **anything the widget tests build
that might write to one**.

### Tests: +29 (294 → 323)

| File | Tests | Covers |
|---|---|---|
| `test/grandfather_service_test.dart` | 16 | Parsing and the version comparison with the receipt faked: grant at builds 1–4, no grant at 5/6/12/100, sandbox `"1.0"`, malformed / truncated / non-base64, missing field 19, a reader that throws, and zero StoreKit calls on Android |
| `test/entitlement_grandfather_test.dart` | 13 | The same through the real notifier: silent grant, persistence and `pro_source` tag, run-once cache, unresolved answers **not** cached, an existing purchase never overwritten, both Restore paths, no box write on Android |
| `test/support/fake_receipt.dart` | — | The fixture |

The fixture encodes a **genuine PKCS#7 container** — version integer, digest
algorithm set, a **decoy** content type carrying the signedData OID, a 200-byte
certificate blob and a signer-info set — so the parser has to navigate rather
than be handed the payload. It also carries attribute **3**
(`application_version` = "5") alongside 19, so a parser that grabbed the wrong
field is caught instead of looking correct.

### Files touched

New: `lib/services/app_receipt.dart`, `lib/services/grandfather_service.dart`,
`test/grandfather_service_test.dart`, `test/entitlement_grandfather_test.dart`,
`test/support/fake_receipt.dart`.

Changed: `lib/providers/entitlement_provider.dart` (grandfather check in
`init()` and `restore()`, `pro_source` tagging),
`lib/core/constants/app_info.dart` (`firstFreeBuildNumber`), `pubspec.yaml`
(`in_app_purchase_storekit` promoted from transitive to a direct dependency —
it was already in the graph; `depend_on_referenced_packages` requires the
declaration), `ios/fastlane/metadata/review_information/notes.txt`,
`store_assets/store_listing/review_notes_full.txt`,
`android/fastlane/data_safety_answers.md`, `docs/PRODUCT_SPEC.md`,
`docs/audits/store-compliance.md` (C-1 resolution appended; **verdict line left
alone for the auditor to re-run**).

### Things stage 7 must know

1. **`AppInfo.firstFreeBuildNumber` is a historical fact, not the current build
   number.** It stays **5** when the app ships build 6, 12, 20. Bumping it with
   the version would hand Pro to every free user who arrived in between. The
   doc comment says so; there is no test that can catch it, because the correct
   value is unrelated to anything else in the repo.
2. **The ASC review notes are back at 3940 / 4000** after the rewrite (were
   3979). Still tight; the same fallbacks recorded at stage 5b apply.
3. **`in_app_purchase_storekit` is now a direct dependency.** It resolves to the
   same 0.4.11 the plugin already pulled in, so the iOS package graph and
   `Package.resolved` are unchanged — but do not "clean up" the pubspec line.
4. **A TestFlight build shows the paywall, like production does.** Round 2
   made the sandbox `"1.0"` string a no-grant. If a TestFlight tester ever
   reports Pro already unlocked, that is a bug, not the design.

---

## Stage 6 fix round 2 — C-2 + the in-binary copy (flutter-architect, 2026-08-07)

Gate: `flutter analyze` **0 issues** · `flutter test` **326 passing, 0
failing** (was 323) · `flutter build ios --debug --no-codesign` **OK**.
Signing untouched, paywall UX unchanged.

### C-2: round 1's sandbox mapping would have handed Pro to App Review

The re-verifier confirmed C-1 closed and then found that the *fix* had opened a
worse blocker. `AppReceipt.buildNumberOf` took the leading dot-separated
component, so the StoreKit sandbox's `original_application_version` of `"1.0"`
read as build 1, which is below 5, which granted. **App Review runs on
sandbox.** The reviewer would have opened the app with Pro already active, no
buy button, and no way to exercise `com.froggyeye.byebyejob.pro` — while our
own review notes hand them a test script for that paywall. Guideline 2.1.

**The rationale I recorded for it was wrong, and it was checkable.** I wrote
that refusing `"1.0"` would refuse the real buyer. `ios/Runner/Info.plist` sets
`CFBundleVersion` to `$(FLUTTER_BUILD_NUMBER)` — the integer after the `+` in
`pubspec.yaml` — so it has only ever been `4` and now `5`, and the real buyer's
receipt says `"4"`. I checked the plist this round rather than taking the
finding's word for it. **Lesson worth carrying: "accepted consequence" is the
phrase to distrust in my own notes.** It reads like a decision was made, which
stops the next reader checking whether the premise was ever true.

**The fix is three lines**: the whole trimmed string must parse as a
non-negative integer. `"4"` grants; `"1.0"`, `"1.0.0"`, `"4.0"`, `"0.9"`,
`"v4"`, `""` all return null and grant nothing. Nothing else changed — same
plugin API, same DER walk, same fail-safe and run-once behaviour.

It stayed three lines because the **parse and the policy are separate
functions**: `originalAppVersionFromBase64` still returns the receipt field
verbatim, dotted or not, and `buildNumberOf` decides what is shippable. The
parser test that reads `"1.0"` out of a receipt was kept and annotated rather
than deleted, because it is still asserting the right thing about the layer it
covers.

Test additions worth noting: the sandbox case flipped to no-grant, and there is
now a loop over `"1.0"`, `"1.0.0"`, **`"4.0"` and `"0.9"`**. The last two are
the point — a fix that special-cased the literal string `"1.0"` would pass the
first two tests and fail these.

### In-binary copy carried in the same rebuild

Stage 7 cannot reach any of this; it is compiled into the binary or bundled as
an asset.

**H-5 — Terms of Service** (`assets/legal/terms_of_service.md`, one copy only,
verified with `find` — unlike the privacy policy this file is not duplicated).
Was dated **January 2025** with no purchase or refund section at all, on the
release that introduces billing. Redated to August 2026 with a **Purchases**
section: free versus paid, one-time non-consumable and explicitly not a
subscription, **Apple and Google take the payment and we never see card
details**, the price shown is the storefront's, where Restore lives and that it
needs no purchase to reach, no account required, and a **Refunds** section
pointing at `reportaproblem.apple.com` and Play's account page with UK/EU
statutory rights preserved. It also tells a pre-conversion buyer in plain
English that they keep those features at no further cost, that it is automatic,
and what to do if it does not happen.

**M-2 — the termination clause.** *"terminate or restrict your access to the
App at any time, for any reason, without notice"* against a paid one-time
unlock is gone. Termination is now tied to unlawful or harmful use, limited to
"no wider than the problem requires", and says outright that a bought
ByeByeJob Pro remains yours. **Two neighbouring clauses were closed with it**,
because the same outcome was reachable through either: *Updates to the App* now
says a paid feature will not be taken away by an update, and *Changes to Terms*
says changes are not retroactive to a completed purchase. Fixing only the
clause the audit named would have left the hole open one heading away.

**M-1 — the Reminders screen now admits nothing is scheduled.** The only denial
anywhere in the app was a Dart doc comment; the screen showed a bell icon, a
button called "Add Reminder" and a field called "Due Date". Added
`AppStrings.remindersNoAlertsNote` — *"These dates live in this app only.
ByeByeJob does not send notifications or alerts, so check back here."* — in an
`info`-toned card, rendered in **both** the empty state and the top of the
populated list. The populated half is the one that is easy to miss: a user who
has saved a date never sees the empty state again. `Icons.notifications_none`
became `Icons.event_note`, because the bell *was* the promise; heading changed
from "No reminders set" to "No dates saved yet". Two widget tests pin the note
in both states and assert the bell is gone.

### Things stage 7 must know (updated)

1. **TestFlight now behaves like production** — the paywall appears. If a
   tester reports Pro already unlocked, that is a bug.
2. **The ASC review notes needed no rewrite.** They already say "unlocks Pro
   when it predates build 5", which is now literally true. Still **3940 /
   4000**.
3. The store-facing copy rule stands and is now backed by the app itself: **no
   metadata may promise reminders, alerts or notifications.**
4. `AppInfo.firstFreeBuildNumber` stays **5** forever (round-1 note 1).

---

## Stage 7 — publish (store-publisher, 2026-08-07)

Gate before any upload: `flutter analyze` **No issues found** · `flutter test`
**326 passing, 0 failing**.

**Play is submitted and in review. iOS is blocked on a binary defect that no
stage before this one could have caught, described in full below.**

### The iOS blocker: ITMS-90683, and why two audit findings had to be read together

Both iOS uploads **failed processing**. `altool` reported `UPLOAD SUCCEEDED` for
build 5 and again for build 6, and `altool --validate-app` reported
`VERIFY SUCCEEDED with no errors` against the same IPA — but App Store Connect
rejected both asynchronously:

> **ITMS-90683: Missing purpose string in Info.plist.** Your app's code
> references one or more APIs that access sensitive user data … should contain
> an `NSCameraUsageDescription` key … and an `NSPhotoLibraryUsageDescription`
> key with a user-facing purpose string.

**A failed upload never becomes a `builds` resource**, so `GET /v1/builds` stayed
at `4, 3, 1` for six hours and every API-side check said "still processing".
The only place the failure was visible was **TestFlight → Build Uploads** in the
console. Polling an API for a resource that can never be created is a shape
worth recognising: if a build has not appeared within ~20 minutes, look at the
console before assuming lag, and never conclude "Apple is slow" from an endpoint
that would report the same thing for a rejected binary.

**Root cause: SEC-1 and SEC-5 are the same fact, and the audit recorded them as
two independent findings.**

- **SEC-1** removed `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`
  because "no call site touches a camera or photo-library API — the single
  `file_picker` call is `pickFiles(type: FileType.custom)`". True of our Dart
  code. **Apple scans the linked binary, not the call graph.**
- **SEC-5**, in the same audit, already wrote down why that makes it false:
  `file_picker` under SPM links **six** third-party packages unconditionally and
  there is no SPM equivalent of the CocoaPods `PICKER_MEDIA=false` opt-out.

Verified against the shipped binary rather than inferred. Symbols inside
`Payload/Runner.app/Runner`:

| Symbol | Count | | Library | Count |
|---|---|---|---|---|
| `UIImagePickerController` | 6 | | `DKImagePickerController` | 115 |
| `PHAssetCollection` | 4 | | `SDWebImage` | 90 |
| `PHPhotoLibrary` | 1 | | `DKPhotoGallery` | 87 |
| `AVCaptureDevice` | 1 | | `DKCamera` | 23 |

They are **statically linked into the main executable** — the only bundled
frameworks are `App.framework`, `Flutter.framework` and
`libswift_Concurrency.dylib` — so the scan finds them regardless of what the
app calls. v1.0 uploaded fine in January because it still carried the strings.

**One correction to SEC-1 worth carrying:** declaring a purpose string does
**not** affect the privacy nutrition label. The label is about data
*collection*; "Data Not Collected" remains true and publishable either way. The
real defect SEC-1 found was the *wording* — "upload document images for
analysis" described a server-side pipeline that does not exist — not the
existence of the keys.

**Decision escalated to the conductor and flutter-architect, not taken here**,
because it reverses a documented High finding and changes the app's declared
permissions. `ios/Runner/Info.plist` is untouched. Options: (A) restore both
keys with honest wording — smallest change; (B) replace `file_picker` with a
document-picker-only plugin, which deletes all six libraries, removes the keys
legitimately and closes **SEC-5** including the three packages pinned to mutable
git branches. B is the better release, A is the faster one.

**Builds 5 and 6 are burnt.** The next attempt is
`flutter build ipa --release --build-number=7 --export-options-plist=ios/ExportOptions.plist`.
Do **not** bump `pubspec.yaml`: Play already holds versionCode 5, and
`AppInfo.firstFreeBuildNumber` must stay **5** or the grandfather path starts
handing Pro to new free users. `MinimumOSVersion` 13.0 also draws a warning on
every upload and becomes a hard error in Spring 2027.

### Google Play — submitted, in review

- **AAB versionCode 5** uploaded to **production as a draft**, then the founder
  ran the console sequence (paid→free, countries, data safety, IARC re-run,
  target audience) and sent it for review. Quick checks passed; the change is
  transmitted.
- Listing text, **6 screenshots**, icon and feature graphic for **en-GB and
  en-US**, changelog 5. Verified by API read-back through a discarded edit:
  exactly 6 per locale, one icon, one feature graphic — **not** the doubled set
  that a trusted `supply` success line can hide.
- **IAP `com.froggyeye.byebyejob.pro`: ACTIVE**, `legacyCompatible: true`,
  **GB £4.99** and **US $4.99**, confirmed by read-back.

**Two Play mechanics worth keeping.** First, `convertRegionPrices` takes a
**tax-exclusive** price, so £4.99 on the shelf means feeding it 4.158333333;
and its own conversion of that base produced **USD 5.49**, which is exactly the
drift the founder's explicit-$4.99 decision exists to prevent. Second, creating
the product failed with *"Can't create product. To fix, request billing
permission."* even though the billing-declaring AAB was uploaded: **Play
evaluates that against artifacts ACTIVE in a track, and a draft release does not
count** — the only active artifact was production versionCode 4, which predates
billing. Fixed by putting build 5 on the **internal** track as a completed
release (`tools/publish/play_internal_release.rb`), which is invisible to the
public and needs no review. Remove it once production has rolled out.

### Apple — everything except the binary is staged and verified

Version **1.1.0** created (platform IOS; no stray `MAC_OS` version — checked
before uploading anything). Metadata and **6 screenshots per locale** delivered.
**Price flipped £3.99 → Free.** Age rating set to 4+ — on the *editable*
appInfo, because a live app has two and the READY_FOR_SALE one answers
`409 … not editable`, which is the wrong resource rather than a problem to fix.
**IAP READY_TO_SUBMIT** at £4.99 GB / $4.99 US with its review screenshot (the
`SCREENSHOT_LOCKED` paywall capture). Privacy-policy URL is the Pages HTML in
**both** locales.

**Apple territory availability is console-only for an app that is already live**
— established by trying it, not assumed. `appAvailabilities` answers
`403 … Allowed operations are: CREATE, GET_INSTANCE` to both PATCH and DELETE,
`CREATE` answers `409 … already exists`, and `PATCH /v2/territoryAvailabilities/<id>`
is a 404. The founder pruned it in the console; read-back confirms **2 of 175
available, `availableInNewTerritories: false`**.

### The screenshots, and a class of defect counting cannot find

All six shots were captured on **both** an Android emulator and a 6.9" iPhone
simulator — **6 unique md5s per platform**, every frame opened as an image
before upload. Three things had to be fixed to get there:

1. **The harness reported green while producing unusable creative.**
   `expectInFrame` checked the screen rectangle, but the app bar and bottom
   navigation bar are opaque and painted over the scroll view. Shot 01 was
   scrolled with `topAt: 24`, which put "Gross Total" and "Net Total" — the two
   elements the card exists for — *behind the app bar*, and sliced both hero
   figures at the top edge. It now measures against the visible band.
2. **The five-element span for shot 01 is 746pt; the visible band is 752pt on
   the Android emulator and 746pt on the 6.9" iPhone.** The same shot passed on
   one device and failed on the other by a single point. The Notice Pay row is
   no longer pinned, per `screenshot_specs.md` §4a.
3. **iOS host-side capture cannot take more than one shot per run.** The driver
   delivers its `onScreenshot` callbacks *after* the test body finishes, so
   every `xcrun simctl` grab photographs whichever screen the run ended on: five
   shots came back byte-identical, all of them `05_us`, under a green run and a
   `screenshot:` line per slug. Fixed with `SCREENSHOT_ONLY`, which must be set
   on **both** the target (`--dart-define`, to stop early) **and** the driver
   (env var, to stop it writing the slugs it passed on the way).

**And a defect the compliance audit could not see because it counted
screenshots instead of opening them.** The en-US listing was still carrying a
9-shot `APP_IPHONE_65` set from v1.0, two of them `ChatGPT_Image_*.png`:
**AI-generated mockups with fabricated app UI** — garbled table rows under a
"£12,540" figure — headed **"Know Your Rights"** and "Understand your
entitlements". That is the copy `docs/ASO.md` §7.2 condemns and the framing H-4
was raised for, on the **US** storefront whose description opens "Nothing in US
law says your employer owes you a payout at all", and a fabricated screenshot is
a straight Apple **2.3.3** exposure. The set was deleted. One file in the
protected iPad set was the same kind of mockup; it was raised rather than
removed, and deleted only once the conductor confirmed — leaving the **five
genuine iPad simulator captures** H-6 wanted kept.

### Tooling added

`tools/publish/` — `asc.rb`, `asc_state.rb`, `asc_finish.rb`, `asc_submit.rb`
(also a **preflight**: `DRY_RUN=1` POSTs a `reviewSubmissionItem` and prints one
line per outstanding blocker), `asc_territories.rb`, `ios_profile.rb`, `play.rb`,
`play_state.rb`, `play_iap.rb`, `play_internal_release.rb`.
`store_assets/sync_fastlane.sh` stages art into both fastlane trees, asserts
pixel dimensions, and renumbers en-US so `05_us` leads (M-4).
`ios/ExportOptions.plist` + `ios/fastlane/`, `android/fastlane/` lanes.

Keystore backed up to `~/.app-keystores/byebyejob/` (700/600, sha256 verified
identical to `android/app/keystore/release.jks`).

### Repeat the release

```
cd android && fastlane release     # AAB -> production draft + listing
cd ios     && fastlane release     # once the ITMS-90683 fix lands
GEM_HOME=/opt/homebrew/Cellar/fastlane/2.237.0/libexec GEM_PATH=$GEM_HOME \
  /opt/homebrew/opt/ruby/bin/ruby tools/publish/asc_submit.rb
```

---

## Stage 7 fix round — ITMS-90683 / SEC-5: `file_picker` → `file_selector` (flutter-architect, 2026-08-07)

Gate: `flutter analyze` **0 issues** · `flutter test` **331 passing, 0 failing**
(was 326) · `flutter build ipa --release --build-number=7` **OK** ·
`flutter build apk --debug` **OK**. Signing, `ExportOptions.plist` and
`pubspec.yaml`'s `version: 1.1.0+5` untouched.

**Option B was taken**, per the decision escalated at the end of the stage-7
notes: replace the picker rather than restore the purpose strings. It removes
all six libraries, closes **SEC-5** including the three mutable branch pins, and
makes the absence of the keys a property of the binary instead of an argument
about call sites.

### The plugin, and why it was checked before being trusted

**`file_selector ^1.1.0`** (flutter/packages, first-party). Its iOS
implementation was read before the swap rather than assumed clean:
`file_selector_ios/ios/file_selector_ios/Package.swift` declares
`dependencies: []`, and the whole native implementation is **three Swift
files** whose only picker is `UIDocumentPickerViewController`. Android uses
`Intent.ACTION_OPEN_DOCUMENT`. No fallback to a hand-rolled platform channel
was needed.

Two behaviours were read out of the plugin sources because the cleanup depends
on them, and both differ from `file_picker`:

- **Android** copies to `<cache>/<uuid>/<name>` — *one directory per pick*,
  where `file_picker` used a single `<cache>/file_picker/`. The uuid is
  `UUID.nameUUIDFromBytes(uri)`, so re-picking the same file reuses the
  directory rather than multiplying them.
- **iOS** returns the OS's import copy at `<tmp>/<bundle-id>-Inbox/<name>`
  and does **not** move it, where `file_picker` moved it to the temp root.

Both land inside `getTemporaryDirectory()`, so the existing "only delete a
source that sits inside the temp dir" guard — which exists so the *desktop*
case, where the picker returns the user's real file, cannot destroy an original
— still holds unchanged and was verified, not assumed.

### Stage-4 Documents semantics preserved, with two gaps closed

Copy-into-app-storage on attach, delete-the-picker-copy, missing-file prune,
delete-removes-file-and-entry, and the file-name-not-path index are all as
stage 4 left them. Two things had to change:

1. **`FilePicker.platform.clearTemporaryFiles()` is gone and was not replaced
   with an equivalent.** There is no equivalent, and that is the point: on iOS
   that call emptied the **whole temporary directory**, which is also where
   `PdfExportService` leaves an export waiting on the share sheet. It is
   replaced by `sweepPickerLeftovers()`, which deletes **directories it can
   name** — `file_picker`'s old `<cache>/file_picker/` (still on the disk of
   anyone running the currently-published Play build) and any `*-Inbox` — and
   **never touches a file in the temp root**. A test asserts an export file
   survives the sweep.
2. **Cancelling the Add Document dialog now deletes the picker's copy.**
   Picking a file and backing out left a copy with nothing aware of it; the old
   launch-time `clearTemporaryFiles()` happened to mop it up, and a targeted
   sweep cannot, because Android's directory name is a hash of the source URI.
   So it is cleaned up where the path goes out of scope
   (`DocumentStore.discardPickerCopy`), which is deterministic rather than
   opportunistic. `_showDocumentDialog` now returns whether the file really
   landed in app storage; the copy is discarded on cancel, on dismiss, and on a
   failed copy.

Empty per-pick directories are pruned upward while they are empty and strictly
inside the temp dir, so Android does not accumulate one dead directory per
attachment. It cannot reach the temp dir itself.

### Symbol scan — the actual verification

`Payload/Runner.app/Runner` from the build-7 App Store IPA, `strings -a` and
`nm -a`:

| Symbol | build 5 (rejected) | **build 7** |
|---|---|---|
| `DKImagePickerController` | 115 | **0** |
| `SDWebImage` | 90 | **0** |
| `DKPhotoGallery` | 87 | **0** |
| `DKCamera` | 23 | **0** |
| `UIImagePickerController` | 6 | **0** |
| `PHAssetCollection` | 4 | **0** |
| `PHPhotoLibrary` | 1 | **0** |
| `AVCaptureDevice` | 1 | **0** |
| `SwiftyGif` / `TOCropViewController` | linked | **0** |

**A zero count means nothing unless the scan can find things**, so the control
is recorded too: `UIDocumentPickerViewController` and `FileSelectorPlugin` each
appear **4** times in the same binary. The scan was also run across the entire
`Payload/` tree rather than the main executable alone (0 files contain any of
the names), and `otool -L Runner` links no photo, camera or asset framework.
`Info.plist` in the built app contains **no** `NS*UsageDescription` key.

**`Package.resolved` no longer exists — both copies.** Xcode deleted them on
the first resolve because the iOS graph now has **no remote Swift Package
dependency at all**; every entry in the generated
`FlutterGeneratedPluginSwiftPackage/Package.swift` is a local path. SEC-5's
standing conditions ("keep it committed", "never Update to Latest Package
Versions") no longer have a subject. If a future dependency reintroduces the
file, they come back with it.

### iOS 15.0

`IPHONEOS_DEPLOYMENT_TARGET` 13.0 → **15.0** in all three configurations, and
`ios/Podfile` now sets `platform :ios, '15.0'` (it was a commented-out `13.0`).
The built `Info.plist` reads `MinimumOSVersion 15.0`. The grandfather receipt
path is unaffected — it is a file read plus a DER walk, not a version-gated API.

### What the publisher needs to know

- **IPA: `build/ios/ipa/ByeByeJob.ipa`, 22.3 MB, `1.1.0 (7)`.** Builds 5 and 6
  stay burnt. `pubspec.yaml` is still `1.1.0+5` and
  `AppInfo.firstFreeBuildNumber` is still **5** — the build number came from
  `--build-number=7` on the command line, as intended.
- **Android is a rebuild, not a re-upload.** Play already has versionCode 5 in
  review carrying `file_picker`; nothing here forces a new Play submission. But
  the repo and that artifact now differ, so **the next AAB must be versionCode
  6 or higher** and will carry the new picker. Upgrading Android users are
  handled: the launch sweep still clears `<cache>/file_picker/`.
- **The permission surface did not move.** The merged Android manifest was
  re-parsed as XML after the swap: exactly the same four entries
  (INTERNET, ACCESS_NETWORK_STATE, BILLING, DYNAMIC_RECEIVER_NOT_EXPORTED),
  no runtime permission, no `READ_MEDIA_IMAGES` — the JPEG/PNG entries in the
  accepted type list arrive through the document picker, not a media store.
  Privacy answers on both stores are unchanged.
- **`ios/Runner/Info.plist` was not touched**, as instructed, and is now correct
  for a reason that survives a scan.
- SEC-8 (no R8/minify) and SEC-11 (`integration_test` links into the release
  iOS binary) remain open and were out of scope for this round.

### Files touched

`pubspec.yaml`, `pubspec.lock`, `lib/services/document_store.dart`,
`lib/features/documents/screens/documents_screen.dart`, `lib/main.dart`,
`ios/Podfile`, `ios/Podfile.lock`, `ios/Runner.xcodeproj/project.pbxproj`,
`test/documents_test.dart` (33 → **39** tests), `docs/PRODUCT_SPEC.md`
(§ Data model, § Permissions → Android + iOS, new § iOS supply chain),
`docs/audits/security.md` (SEC-5 resolution + status, SEC-1 corrected where its
reasoning was the thing that failed, SEC-6 and the supply-chain section
updated), `PIPELINE.md`.

---

## Stage 7 — submission (store-publisher, 2026-08-07)

**Both stores are submitted. This closes the pipeline.**

| | Apple | Google Play |
|---|---|---|
| Artifact | **1.1.0 build 7** | **versionCode 5** (`1.1.0`) |
| State | version **`WAITING_FOR_REVIEW`** | production `completed`, sent for review, quick checks passed |
| IAP | `com.froggyeye.byebyejob.pro` **`WAITING_FOR_REVIEW`** | **ACTIVE**, `legacyCompatible` |
| Price | app **Free**, Pro **£4.99 / $4.99** | app **Free**, Pro **£4.99 / $4.99** |
| Territories | **GBR + USA**, new-territories off | UK + US |

All verified by API read-back, not by a tool's exit code.

### The fix worked, and the binary proves it

`file_selector` replaced `file_picker`. In the shipped `Payload/Runner.app/Runner`,
every symbol Apple's scan named and every library behind them is now at **zero**:
`UIImagePickerController`, `PHPhotoLibrary`, `AVCaptureDevice`,
`PHAssetCollection`, `DKImagePickerController`, `DKPhotoGallery`, `DKCamera`,
`SDWebImage`, `SwiftyGif`, `TOCropViewController`. No purpose strings are
declared and none are required. The IPA fell from 26.4 MB to **22.3 MB**, and
`UIDeviceFamily` is still `[1,2]` so the iPad family survives.

**Build 7 reached `VALID` in three minutes.** Builds 5 and 6 never became
`builds` resources at all. That gap is the tell: a rejected upload is not a slow
upload, and no amount of polling `/v1/builds` can distinguish them, because the
resource a failed upload would occupy is never created. **TestFlight → Build
Uploads is the only place the failure is visible.** Six hours were spent
polling an endpoint that could not have answered.

### The IAP had to be added from its own page, and the API cannot do it

The draft submission created by `asc_submit.rb` contained **only the app
version**. `POST /v1/reviewSubmissionItems` with an `inAppPurchaseV2`
relationship answers `409 ENTITY_ERROR.RELATIONSHIP.UNKNOWN — 'inAppPurchaseV2'
is not a relationship on the resource 'reviewSubmissionItems'`. There is no API
path for it.

It is a console click: the IAP's own page → **Add for Review** → choose the
**existing** draft submission rather than "Create New Submission", so the
product is reviewed *with* version 1.1.0. App Store Connect states the reason on
that page: *"Your first non-consumable in-app purchase must be submitted with a
new app version."* Submitting the version alone would have shipped a paywall the
reviewer could not exercise — the Guideline 2.1 failure mode C-2 was raised for,
arriving from a different direction.

Two items in the submission, both `READY_FOR_REVIEW`, before `submitted: true`
was set. Verified before submitting, not after.

`asc_submit.rb` also needed a real fix rather than a retry: re-adding a version
that is already in a submission fails with
`ENTITY_ERROR.RELATIONSHIP.INVALID.NOT_ALLOWED`, which names nothing about
duplication and is indistinguishable from a genuine blocker. The script now
decides from the **version's own state** — `READY_FOR_REVIEW` means already
added, `PREPARE_FOR_SUBMISSION` means not — because `?include=appStoreVersion`
answers 400 on that endpoint and the relationship cannot be read directly.

### How to check review status

Apple: App Store Connect → Distribution → 1.1.0, or re-run
`ruby tools/publish/asc_state.rb`. Play: Publishing overview.
