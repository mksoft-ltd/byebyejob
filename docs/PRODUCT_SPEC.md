# ByeByeJob — Product Spec

**Bundle / package ID:** `com.froggyeye.byebyejob` (identical on both platforms)
**Publisher:** Froggy Eye Ltd
**Flutter package name:** `byebyejob` (the repo directory is still
`redundancy_toolkit` — imports use `package:byebyejob/`)

---

## What it is

A redundancy and severance companion for the UK and the US. Someone who has
just been told their role is at risk opens it and gets three things: an
accurate number for what they are owed, a plain-English read on the paperwork
they have been handed, and a checklist of what to do next.

Everything runs on the device. No account, no backend, no analytics.

## Target users

- **UK employees facing redundancy** — the primary case. Statutory redundancy
  pay is formulaic but the formula is unintuitive (age bands, a weekly-pay cap,
  a service cap), and most people cannot tell whether the offer they have been
  given is above or below the legal floor.
- **US employees facing a layoff** — different problem: there is no statutory
  severance, so the value is in estimating the tax on what is offered and in
  checking whether the WARN Act was complied with.
- Both groups are typically in the first fortnight of a consultation period,
  under stress, and unwilling to spend money before they understand their
  situation. That constraint drives the free/Pro split below.

## Countries modelled

UK (rest-of-UK tax bands; Scottish rates are not modelled and the app says so)
and US federal. State income tax is a user-entered flat rate; state mini-WARN
laws are flagged as existing but not modelled.

---

## Feature list

### Free — the whole calculator

| Feature | Screen |
|---|---|
| UK statutory redundancy calculator, with enhanced-scheme comparison | `/calculator` |
| US severance estimator (weeks-per-year or flat amount) | `/calculator` |
| Income tax + National Insurance breakdown (UK), federal tax + FICA (US) | in the results |
| Notice pay, holiday/PTO accrual, pending bonus | in the results |
| Eligibility check (UK statutory / US WARN Act) | `/more/eligibility` |
| Red-flag detector | `/more/red-flags` |
| Guided checklist | `/more/checklist` |
| Meeting preparation | `/more/meeting-prep` |
| Reminders for key dates | `/more/reminders` |
| Document storage | `/documents` |
| Official source links throughout | everywhere figures appear |

The calculator is free deliberately and permanently. The app's users have just
lost their income; charging them to find out what they are owed would be
indefensible, and it is also the acquisition surface — someone who trusts the
number will pay for the paperwork.

### Pro — one-time unlock, £4.99

| Feature | Screen | Locked behaviour |
|---|---|---|
| PDF export of a calculation | button under the results | Card explaining the document, leading to `/pro` |
| Letter and email templates | `/more/templates` → `/template-editor/:id` | List browsable with Pro badges; editor shows the real letter faded out |
| Offer comparison against statutory | `/offer-comparison` | Worked sample comparison, faded |
| Plain-English clause explainer | `/document-explainer` | One real clause explanation, faded |

No locked feature is a dead end: each shows genuine output of the feature
behind a fade, then the route to the paywall. `test/pro_gate_test.dart` pins
both states of all four gates and pins that the calculator is not gated.

---

## Monetization

- **Product:** `com.froggyeye.byebyejob.pro`, one-time **non-consumable**, £4.99.
- **Plugin:** native `in_app_purchase` only. No RevenueCat, no Stripe, no
  wrapper SDK.
- **Displayed price** comes from `ProductDetails.price` and nothing else. When
  the store has not answered, the button reads "Unlock Pro" with no figure —
  hardcoding £4.99 would quote the wrong currency to most of the world and is
  a known Play rejection.
- **Entitlement** is cached locally in the Hive `settings` box under
  `pro_unlocked`. The store remains the source of truth; the cache only exists
  so the app works offline. `pro_source` records **which of the two sources**
  granted it:

  | `pro_source` | Meaning |
  |---|---|
  | `purchase` | Bought or restored `com.froggyeye.byebyejob.pro` through the store |
  | `grandfathered_paid_v1` | Owned the paid app before 1.1.0 — granted from the App Store receipt, never charged |

- **Grandfathering (iOS only).** Builds 1–4 were a **paid** download in which
  the letter templates, offer comparison and clause explainer shipped
  **unlocked**; 1.1.0+5 makes the app free and gates them. Apple 3.1.1 /
  3.1.2(a) do not permit taking back functionality somebody has paid for, so
  `GrandfatherService` reads `original_application_version` out of the App
  Store receipt already on the device and grants Pro permanently when it is
  below `AppInfo.firstFreeBuildNumber` (5). Properties that matter:

  - **On-device only.** `SKReceiptManager.retrieveReceiptData` is a file read
    of `Bundle.main.appStoreReceiptURL`. No network call, no receipt-refresh
    request — a refresh can raise an App Store sign-in sheet, which a silent
    background check must never do.
  - **Silent and fail-safe.** Nothing about it is visible. Any failure — no
    receipt, unreadable receipt, no field 19 — grants nothing, shows nothing
    and never throws on the launch path.
  - **Runs once.** A settled answer sets `grandfather_checked`. An
    *unresolved* one deliberately does not, so a receipt that was missing on
    one launch cannot lock a real buyer out forever.
  - **Never on Android.** Guarded by platform before any StoreKit call. Play
    sold zero units and has no receipt equivalent.
  - **The signature is not verified.** Verifying it means shipping Apple's
    root and a full PKCS#7 chain walk to protect a £4.99 unlock that the user
    in question has already bought once.
  - **Only a bare integer counts as a build number.** `CFBundleVersion` here is
    `$(FLUTTER_BUILD_NUMBER)`, the integer after the `+` in `pubspec.yaml`, so
    a dotted string is not a build this app ever shipped. This matters because
    **the StoreKit sandbox reports `"1.0"` for every receipt, App Review's
    included** — reading that as build 1 would grant the reviewer Pro, hide the
    buy button and leave them unable to exercise the in-app purchase the review
    notes ask them to test (Guideline 2.1). Refusing dotted values costs the
    real buyer nothing: 1.0.0+4 shipped `CFBundleVersion` `"4"`. So **sandbox
    and TestFlight testers correctly see the locked state**, the same as a
    production install.

- **Restore** re-runs the grandfather check as well as asking the store. A
  v1.0 buyer has no *in-app purchase* to restore — there never was one — so
  without this the button would tell them their account holds nothing.
- **Restore** is reachable in two places without first hitting a locked
  feature: the paywall, and More → Legal & About → ByeByeJob Pro.
- **Paywall** at `/pro` carries a privacy-policy link in its footer (Apple
  5.1.1(i)), the free-vs-Pro table, and a "one payment, no subscription" note.
- No ads, no subscriptions, no upsell interstitials, no countdown timers.

### Files
| Concern | File |
|---|---|
| Store plumbing | `lib/services/purchase_service.dart` |
| Entitlement state machine | `lib/providers/entitlement_provider.dart` |
| Paid-app grandfathering | `lib/services/grandfather_service.dart` |
| App Store receipt parser | `lib/services/app_receipt.dart` |
| Paywall | `lib/features/paywall/screens/paywall_screen.dart` |
| Lock/teaser widgets | `lib/core/widgets/pro_gate.dart` |
| Export gate | `lib/core/widgets/export_result_button.dart` |
| IDs and flags | `lib/core/constants/app_info.dart` |

---

## Data model

Local only — one Hive box plus the app's own documents directory. Nothing
leaves the device.

| Model | File | Notes |
|---|---|---|
| `EmploymentDetails` | `lib/models/employment_details.dart` | Freezed. Dates, salary, weekly pay, holiday, notice, US PTO/bonus |
| `CalculationResult` | `lib/models/calculation_result.dart` | Freezed. Line items, totals, `TaxBreakdown` |
| `TaxBreakdown` | same file | Bands, NI/FICA, per-bracket detail |
| `StoredDocument` | `lib/models/document.dart` | Freezed. Index entry for a user-attached file |
| `Reminder` | `lib/models/reminder.dart` | Key dates |
| `ChecklistItem` | `lib/models/checklist_item.dart` | Progress |
| `Country` | `lib/models/country.dart` | `uk` / `us` enum with currency |

**Persisted:** one Hive box, `settings`. It holds `onboarding_completed`,
`selected_country`, `pro_unlocked`, `pro_source`, `grandfather_checked`, and
the JSON indexes `reminders` and `documents`. There is no second box: both lists are short, both models have
generated codecs, and one box means one thing to open at launch. Calculations
are not persisted — they are recomputed from the form each time.

**Attached documents.** `file_picker` never returns the file the user chose; it
returns a copy it made in the cache directory, which the OS may reclaim and
which nothing else will ever delete. So on attach the file is copied into an
app-private directory — `getApplicationDocumentsDirectory()/documents` — and
the picker's cache copy is deleted immediately afterwards. The index records
the **file name** inside that directory, never an absolute path: on iOS the
container is a UUID directory that changes on every app update, so a stored
path stops resolving after an App Store update. Delete removes the file as well
as the index entry, and an entry whose file has gone (a restored index with no
files behind it) is dropped on the next launch. A one-time sweep at startup
clears anything an earlier version left in the picker cache. See
`lib/services/document_store.dart`.

**Android backup is disabled** (`allowBackup="false"` plus both
`backup_rules.xml` and `data_extraction_rules.xml`) for two reasons: restoring
`pro_unlocked` onto a device signed into a different store account would grant
the paid unlock to an account that never bought it, and everything else stored
is somebody's redundancy paperwork. Both rule files exclude `domain="root"`,
which resolves to the app's whole internal data directory — that covers
`app_flutter/`, where both the Hive box and the attached documents live.

---

## Statutory rate provenance

**Read `assets/data/SOURCES.md` before changing any figure.** It records, per
figure, the source URL and the date it took effect.

Current state as of **2026-08-06**:

- **UK:** 2026/27, effective 6 April 2026. Week's pay cap **£751**, maximum
  statutory redundancy **£22,530**, tax-free termination threshold **£30,000**,
  income tax and NI unchanged (frozen to April 2031).
- **US:** tax year **2026**. Rev. Proc. 2025-32 brackets, standard deductions
  $16,100 / $32,200 / $24,150, Social Security wage base **$184,500**.
- **WARN Act:** statutory, unchanged since 1989.

`test/statutory_rates_test.dart` pins every headline figure **and fails once
the next uprating is due** — 2027-04-06 for the UK block, 2027-01-01 for the
US block. It also fails on 2027-01-01 when Employment Rights Act 2025 s25
commences and cuts the unfair-dismissal qualifying period to six months.

---

## Permissions

**The app prompts the user for nothing.** No runtime permission is requested
on either platform, and `AndroidManifest.xml` declares no `<uses-permission>`
of its own — everything below is contributed by a plugin.

### Android — verified against the merged manifest

Parsed from
`build/app/intermediates/merged_manifest/debug/processDebugMainManifest/AndroidManifest.xml`
after a clean debug build on 2026-08-06. Four entries, none of them a runtime
(dangerous) permission:

| Permission | Contributed by | Justification |
|---|---|---|
| `android.permission.INTERNET` | `in_app_purchase` | Play Billing has to reach Google's servers to fetch the product price and validate the purchase |
| `android.permission.ACCESS_NETWORK_STATE` | `in_app_purchase` | Billing client checks connectivity before a purchase attempt |
| `com.android.vending.BILLING` | `in_app_purchase` | The Pro unlock. Normal protection level, no user prompt |
| `com.froggyeye.byebyejob.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX core | Internal signature-level guard on dynamically registered receivers. Not user-facing |

Deliberately **absent**, and worth re-checking if a dependency is ever added:

- **`POST_NOTIFICATIONS` and `VIBRATE`** — were present until 2026-08-06.
  `flutter_local_notifications` was declared in `pubspec.yaml` and never
  imported anywhere in `lib/`, so it contributed a runtime permission the app
  could not justify. The dependency was removed. Reminders are an in-app list
  of dates; nothing schedules a local notification. See "Gaps" below.
- **No exact-alarm permission** (`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`),
  confirmed absent from the merged manifest.
- **No media or storage permission.** `file_picker` reaches storage through
  the system document picker (`ACTION_OPEN_DOCUMENT`), which grants per-file
  access without one. `share_plus` is outbound `ACTION_SEND` only, and
  `path_provider` uses app-private directories.
- `url_launcher` adds `<queries>` entries, not permissions.

### iOS

`ios/Runner/Info.plist` declares no `NS*UsageDescription` keys, because no
permission-gated API is called. Nothing prompts the user.

This was **not** true until the stage-4b audit. The plist carried
`NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription`, both left over
from the original scaffold, and both worded as though documents were uploaded
somewhere for analysis. Nothing in `lib/` has ever called a camera or
photo-library API — `documents_screen.dart` uses
`pickFiles(type: FileType.custom)`, which routes to
`UIDocumentPickerViewController` and needs no permission. Both keys were
removed. See `docs/audits/security.md` SEC-1.

One thing to know before adding a picker: `file_picker` links
`DKImagePickerController` (and `DKCamera`, `DKPhotoGallery`, `SDWebImage`)
unconditionally under Swift Package Manager, so the *binary* contains
photo-library and camera code even though the app never reaches it. That is why
removing the keys is safe today and why changing any call site to
`FileType.image` / `.media` would need the matching purpose string put back —
the picker would otherwise crash on open.

`ITSAppUsesNonExemptEncryption` should be set to `false` at the compliance
stage — the app uses no encryption beyond HTTPS in the system libraries.

---

## Privacy posture

- **No analytics SDK. No crash reporting. No tracking. No advertising ID.**
- No backend, no account, no login.
- Network use is limited to: Play Billing / StoreKit for the purchase, and
  `url_launcher` opening GOV.UK, ACAS, DOL and IRS links in the user's browser.
- Store privacy labels should be **"No data collected"**. Verify against
  `pubspec.yaml` before asserting it — nothing currently in there contradicts
  it.
- In-app privacy policy is reachable twice: More → Legal & About (bundled
  markdown at `assets/legal/privacy_policy.md`) and the paywall footer (the
  hosted URL in `AppInfo.privacyPolicyUrl`).

---

## Screenshot harness

For stages 2 and 7:

```
flutter run --dart-define=SCREENSHOT_MODE=true
flutter run --dart-define=SCREENSHOT_MODE=true --dart-define=SCREENSHOT_LOCKED=true
```

| Define | Effect |
|---|---|
| `SCREENSHOT_MODE=true` | Skips onboarding, seeds the UK calculator with a worked case and runs it, and unlocks Pro so the gated screens can be shot as a buyer sees them |
| `SCREENSHOT_LOCKED=true` | Only meaningful alongside `SCREENSHOT_MODE`. Puts the entitlement back to locked so the **paywall and the teasers** can be captured in the state a buyer actually sees — this is also the IAP review screenshot both consoles ask for |

Both fold to a compile-time `false` in release builds
(`AppInfo.screenshotMode` is `!kReleaseMode && bool.fromEnvironment(...)`), so
a release build made with the define set cannot give Pro away.
`test/screenshot_mode_release_guard_test.dart` pins that.

Demo values live in `lib/core/utils/screenshot_seed.dart`: 11 years' service,
£46,800 salary, age 47 at the redundancy date — deliberately ordinary, so no
screenshot promises a payout the app cannot produce.

---

## Screen map

```
/onboarding                     first launch only

shell (bottom nav)
  /                             Home
  /calculator                   UK / US calculator          FREE
  /documents                    Document store
  /more                         Tools & Resources
    /more/eligibility           Eligibility check           FREE
    /more/checklist             Guided checklist            FREE
    /more/red-flags             Red-flag detector           FREE
    /more/templates             Letter template list        browsable, badged
    /more/meeting-prep          Meeting prep                FREE
    /more/reminders             Reminders                   FREE
    /more/legal                 Legal & About + Pro/restore

full screen
  /offer-comparison             Offer vs statutory          PRO
  /template-editor/:templateId  Letter editor               PRO
  /document-explainer           Clause explainer            PRO
  /pro                          Paywall
```

---

## Gaps carried forward

Things later stages should know are open, rather than discover:

1. **Reminders do not remind.** `/more/reminders` stores dates and shows them
   in a list; nothing schedules a local notification, and the notification
   plugin has been removed (see Permissions). `Reminder.notificationEnabled`
   exists in the model but is never read. Either wire up notifications — which
   brings `POST_NOTIFICATIONS` back and needs a justification — or keep it as
   an in-app tracker and make sure store copy never promises alerts. **Store
   metadata must not say "get reminded" or "notifications" as things stand.**
2. **Reminders may not persist.** `RemindersNotifier` holds a plain list in
   memory; unlike country and onboarding, nothing writes it to Hive. Worth a
   look at the test/code-review stage.
3. **Release signing is not wired.** `android/key.properties` exists but the
   release build type has not been checked against the house pattern. Stage 7.
4. **Privacy policy URL is unverified.** `AppInfo.privacyPolicyUrl` points at
   `https://mksoft-ltd.github.io/byebyejob/privacy_policy.html`, which is the
   house convention but does not exist until the repo is pushed. Stage 7 must
   confirm it returns 200 and that it matches what is filed with both stores.
5. **The IAP product does not exist in either console yet.**
   `com.froggyeye.byebyejob.pro` at £4.99 needs creating in App Store Connect
   and the Play Console before the paywall can show a real price.

## Known limitations to disclose

Worth stating in store metadata and review notes so nothing reads as a claim
the app cannot support:

- Estimates for guidance, not legal or financial advice. Stated in-app on every
  results screen and in the exported PDF.
- UK income tax is rest-of-UK; Scottish bands are not modelled.
- US state income tax is a user-entered flat rate.
- State mini-WARN laws are not modelled; the app says federal-only results
  under-report.
- The US result is an estimated annual tax **liability**. Employers withhold
  severance at the flat 22% supplemental rate, so it will not match a payslip —
  the results notes say this explicitly.
- The clause explainer is keyword matching against a curated clause library. It
  is not a language model and does not read the whole document.
