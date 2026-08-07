# Security audit — ByeByeJob (`redundancy_toolkit`) 1.1.0+5

**Stage 4b · mobile-security-auditor · 2026-08-06**
Bundle/package `com.froggyeye.byebyejob`. Play: live at versionCode 4, this is
an update to versionCode 5. iOS: genuine first release.
New in this release: a £4.99 non-consumable Pro unlock via native
`in_app_purchase`, and a PDF export.

---

## Security risk level

**Overall: Low**, after the fixes recorded below. Three of the six actionable
findings were fixed during this audit; the three left open were Medium and none
was a data-exposure path. **SEC-3 was fixed afterwards, in the stage-4 fix
round of 2026-08-06**, and **SEC-5 in the stage-7 fix round of 2026-08-07**
(see their resolution notes), leaving **SEC-8 and SEC-11** open.

This is a local-first app and the audit confirmed that on evidence rather than
on the spec's say-so: there is **no HTTP client anywhere in `lib/`**, no
analytics SDK, no crash reporter, no advertising ID, no account and no backend.
The only network use in the whole product is the store billing client and
`url_launcher` handing GOV.UK / ACAS / DOL / IRS links to the user's browser.

What raises the stakes above a typical utility app is the *content*: salary,
redundancy circumstances, settlement dates and uploaded employment paperwork.
Findings are graded against that, so file-lifecycle issues that would be Low in
a calculator are Medium here.

Calibration note for the portfolio: certificate pinning, jailbreak/root
detection and a network security config are **Low and deliberately not
recommended** for this app — it makes no first-party network calls to pin.
Client-side-only entitlement validation is the documented house norm and is
**not** worse here than in `sleepy_clock` or `passport_photo_app` (see SEC-9).

---

## Findings

| ID | Severity | Status | Summary |
|---|---|---|---|
| SEC-1 | **High** | **Fixed** | iOS declared camera + photo-library purpose strings saying documents are uploaded "for analysis"; app calls neither API |
| SEC-2 | Medium | **Fixed** | Exported PDFs containing salary and tax figures accumulated in the temp directory forever |
| SEC-3 | Medium | **Fixed** (stage-4 fix round) | `file_picker` leaves a permanent cache copy of every uploaded document; in-app "Delete" does not delete it |
| SEC-4 | Medium | **Fixed** | Privacy policy had no in-app-purchase section at all, on the release that introduces billing |
| SEC-5 | Medium | **Fixed** (stage-7 fix round) | iOS links six third-party Swift packages via `file_picker`, three pinned to mutable git branches |
| SEC-6 | Medium | **Fixed** | `.gitignore` gaps ahead of stage 7's public repo push |
| SEC-7 | Low | **Reset** | `Generated.xcconfig` was left pointing at the screenshot integration test with `SCREENSHOT_MODE=true` |
| SEC-8 | Low | Open → 7 | Release build type has no R8/minify/shrink, deviating from the house signing pattern |
| SEC-9 | Medium | Accepted | Pro entitlement is an unverified local flag (house norm, documented) |
| SEC-10 | Low | Accepted | Hive `settings` box is unencrypted at rest |
| SEC-11 | Low | Open → 7 | `integration_test` links into the release iOS binary |

---

### SEC-1 — iOS purpose strings described data practices the app does not perform · **High** · FIXED

**Affected component:** `ios/Runner/Info.plist` (lines 31–34 before the fix)

The plist declared:

```xml
<key>NSCameraUsageDescription</key>
<string>ByeByeJob needs camera access to capture document photos for analysis.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>ByeByeJob needs access to your photo library to upload document images for analysis.</string>
```

Nothing in `lib/` has ever called a camera or photo-library API. The single
`file_picker` call site, `documents_screen.dart:74`, is
`pickFiles(type: FileType.custom)`, which routes to
`UIDocumentPickerViewController` and requires no permission. Both strings were
scaffold leftovers.

**Why this is graded High rather than cosmetic.** It is a disclosure defect, not
a data-exposure one — no attacker is involved and nothing leaks. It is graded
High because of what it collides with. This is the app's *first* Apple
submission, it will be filed as **"No data collected"**, and its store listing
and privacy policy both say the user's paperwork never leaves the device. A
reviewer reading a purpose string that says the app will "upload document images
for analysis" has a direct, documented contradiction against the nutrition
label, and privacy-label contradictions are among the most common causes of
Apple privacy rejections. The words "upload" and "for analysis" describe a
server-side pipeline this product does not have.

It also propagated: `docs/PRODUCT_SPEC.md` asserted the plist declared *no*
`NS*UsageDescription` keys, so stage 6 would have signed off on a false premise
without reopening the file.

**Exploit / failure scenario.** No attacker. The realistic path is review
rejection, or worse, an accepted app whose filed privacy answers a regulator or
Apple can show are inconsistent with its own bundled declarations.

**Fix applied.** Both keys removed. `docs/PRODUCT_SPEC.md` § Permissions → iOS
rewritten to record what was there, why it went, and the one condition under
which a purpose string must come back.

**Condition attached to the fix — and it was not sufficient. ⚠** As originally
written: `file_picker` links `DKImagePickerController` unconditionally under
Swift Package Manager (see SEC-5), so the binary *contains* photo-library and
camera code even though the app never reaches it; removing the strings is
correct while every call site uses `FileType.custom`.

**That reasoning was wrong, and it cost two upload attempts.** Apple's scan
reads the linked binary, not the call graph, so what the call site passes is
irrelevant to it. Builds 5 and 6 were both rejected with **ITMS-90683** for the
absence of the very keys this finding removed. SEC-1 and SEC-5 were the same
fact recorded as two findings, and the condition written here — "safe while the
call sites use `FileType.custom`" — is the sentence that hid it.

**Resolved properly in the stage-7 fix round (2026-08-07):** `file_picker` was
replaced with `file_selector`, which links no photo or camera API at all, so
the keys are absent because the symbols are absent. See the SEC-5 resolution
note for the symbol-scan evidence. The rule that replaces the condition above:
**never argue from call sites — scan the binary.**

---

### SEC-2 — Exported calculation PDFs accumulated in the temp directory forever · Medium · FIXED

**Affected component:** `lib/services/pdf_export_service.dart`, `exportAndShare`

The export wrote `byebyejob-calculation-<date>.pdf` into
`getTemporaryDirectory()` and handed it to the share sheet. **Nothing ever
deleted it.** The filename is stamped with the calculation date, so exports on
different days did not overwrite each other — they accumulated.

The irony is that the code carried a comment explaining that leaving copies of
someone's redundancy figures in app storage "is not something to do casually",
and then did exactly that in the cache directory.

Each file contains gross pay, tax-free amount, the full line-item breakdown,
income tax and NI or FICA working, and the net figure. A Pro user who exports
once a week during a consultation period builds a dated salary-and-severance
history in a directory they cannot see and never agreed to.

**Leak scenario.** The temp directory is app-private, and Android backup is off
(SEC-0 checks below), so this is not remotely reachable. It matters on device
compromise and on device disposal: a rooted or jailbroken phone, a forensic or
vendor extraction, or a repair-shop image yields a complete, dated financial
history rather than a single transient file. Cache directories also survive
"clear cache"-style user expectations poorly — the OS reclaims them only under
storage pressure, which may be never.

**Fix applied.** Added `PdfExportService.clearCache()`, which deletes only files
matching the export prefix, and called it from two places:

- at the top of `exportAndShare`, before the new file is written;
- once at startup from `main.dart`, un-awaited so first paint is not blocked.

Together these mean an exported PDF survives at most until the next app launch
instead of indefinitely.

**Why the sweep runs before the write rather than after the share.** Deleting
the file once `Share.shareXFiles` returns is the obvious shape and is wrong on
Android: the receiving app reads through a content URI whose lifetime can outlive
that future, so deleting there can truncate the user's own email attachment. The
sweep is best-effort and swallows per-file errors — a locked file must not take
the export path or app launch down with it.

**Residual, accepted:** exactly one file, the most recent export, can exist
between the share and the next launch. Removing that too needs a share-result
signal that `share_plus` does not reliably give on Android.

---

### SEC-3 — Uploaded documents leave a permanent cache copy that "Delete" does not remove · Medium · FIXED (stage-4 fix round)

**Affected component:** `lib/features/documents/screens/documents_screen.dart`
(`DocumentsNotifier`, line 16; `_pickAndUploadDocument`, line 72)

Two things combine badly.

1. `FilePicker.platform.pickFiles` on Android copies the chosen file out of the
   content provider into the app's own cache (`.../cache/file_picker/`) so it can
   return a real filesystem path, and `StoredDocument.filePath` (line 172) keeps
   that path. Nothing in the app ever deletes those copies.
2. `DocumentsNotifier` is **in-memory only** — `DocumentsNotifier() : super([])`,
   under a comment reading *"Simple in-memory storage for demo (would use Hive in
   production)"*.

So the document list is lost on every restart while the *file* copies persist
forever. And `removeDocument` (line 23) drops the list entry only: the user
presses **Delete** on their settlement agreement, the card disappears, and the
PDF stays in the cache directory. That is a delete control that does not delete.

The documents this feature is built for are named in its own type enum:
contracts, redundancy letters, settlement agreements, severance offers,
consultation notes. This is the most sensitive data the app touches.

**Documentation mismatch, which matters for the store filings.**
`docs/PRODUCT_SPEC.md` § Data model states "Documents and reminders live in their
own Hive boxes." Reminders do (stage 3 fixed that). **Documents do not** — there
is no Hive box, and there is no `documentsBox` anywhere in `lib/`. Anyone
answering a data-safety questionnaire from the spec would describe storage the
app does not have, and would miss the cache copies it does have.

**Not fixed here, deliberately.** The right fix depends on a product decision
that is not an auditor's to make: either Documents becomes real (persist to Hive,
copy files into app-private storage under the app's own lifecycle, and make
Delete remove the file), or it is cut from this release. Patching cache cleanup
onto a feature that loses its own index every restart would produce a delete
path that deletes files still listed in a rebuilt UI. **Handed to stage 4a /
flutter-architect** with a recommendation to decide the feature's status first.

**Resolution (flutter-architect, 2026-08-06).** The feature was kept and made
real, fixed as one job with CR-5 — they are two halves of the same defect. New
`lib/services/document_store.dart`:

1. **On attach**, the picked file is copied into
   `getApplicationDocumentsDirectory()/documents` and the picker's cache copy
   is deleted immediately after the copy succeeds — but only when the source
   sits inside the temporary directory. On desktop `file_picker` returns the
   path of the user's *real* file rather than a copy, and deleting whatever
   path came back would have destroyed the original. Pinned by a test.
2. **On delete**, `DocumentsNotifier.removeDocument` deletes the stored file
   and the index entry, then sweeps `<temp>/file_picker` for remnants from
   before this fix. Delete now deletes.
3. **At startup**, `DocumentStore.clearPickerCacheAtLaunch()` clears the
   picker's leftovers once — every document uploaded by an earlier version is
   still in that directory. This is the only place the plugin's own
   `clearTemporaryFiles()` is called, deliberately: on Android it deletes
   exactly `cache/file_picker/`, but **on iOS it empties the whole temporary
   directory**, which is where `PdfExportService` writes the exported
   calculation before handing it to the share sheet (SEC-2). At launch nothing
   is mid-share; calling it from the delete path could truncate a file the user
   is in the middle of sending. Everywhere else uses the targeted directory
   sweep.
4. **The index is real**, JSON in the shared `settings` box, and it stores the
   stored file *name* rather than an absolute path — see CR-5's resolution note
   for why (iOS container UUIDs change on every app update, and an index of
   absolute paths would make the missing-file prune delete everything after
   one).

**Backup coverage re-verified for the new directory.** On Android
`getApplicationDocumentsDirectory()` is
`context.getDir("flutter", MODE_PRIVATE)` = `<data>/app_flutter` (Flutter
engine `PathUtils.getDataDirectory`), so the documents live at
`app_flutter/documents` — a **sibling of `files/`, not inside it**, which means
`domain="file"` does not cover them. `domain="root"` does: in AOSP's parser
(`android.app.backup.FullBackup$BackupScheme`, android-36) `ROOT_TREE_TOKEN`
resolves to `ceContext.getDataDir()`, and a missing or `"."` path attribute
both canonicalise to that directory itself. `backup_rules.xml` has
`<exclude domain="root" path="." />` and `data_extraction_rules.xml` has
`<exclude domain="root" />` in **both** `<cloud-backup>` and
`<device-transfer>`. That is the same rule already verified as covering the
Hive box, which lives in the same `app_flutter` directory. **No change needed;
neither rule file was edited.**

`docs/PRODUCT_SPEC.md` § Data model was corrected: it claimed two Hive boxes
that never existed and said nothing about the file copies. Covered by
`test/documents_test.dart` (33 tests).

Interim mitigations already in place: Android backup is disabled, so these
copies do not ride a restore to another device (verified below), and the cache
is app-private.

---

### SEC-4 — Privacy policy said nothing about in-app purchases · Medium · FIXED

**Affected component:** `privacy_policy.md` (repo root, the hosted copy) and
`assets/legal/privacy_policy.md` (bundled, shown in More → Legal & About)

Both copies were byte-identical, dated **"January 2025"**, and contained no
mention of in-app purchases, billing, Apple, Google Play or StoreKit. Version
1.1.0+5 is the release that introduces billing — the live versionCode 4 binary
has no billing permission at all, so this is a genuinely new data flow arriving
with no disclosure.

This matters more than a normal omission because of a portfolio precedent: the
"No data collected" label survives on Play only via the carve-out for data Google
Play collects to process a purchase, and that carve-out is only defensible while
no store text or privacy policy claims the app never touches the network. A
policy that lists what the app does *not* do, in detail, and omits the one thing
it does, invites exactly that challenge.

**Fix applied.** Added an **In-App Purchases** section to both copies (kept
byte-identical) and corrected the date to August 2026. It states that the store
handles the payment, that Froggy Eye never sees payment details, that the app
asks the store for price and purchase status, that the request identifies the
product and not the user, that no entered data is included, and that Google
Play's billing library may send Google diagnostic data about the purchase
process as store operator.

**The timing wording is accurate, and was checked rather than assumed.**
`entitlementProvider` calls `init()` on first watch, and `isProProvider` is
watched only by Pro-aware screens — the export button under a result, the
templates list, the comparison and explainer screens, the paywall and the legal
screen. It is **not** watched at app root, so the store is contacted the first
time the user opens a screen that offers Pro, not at cold start. The policy says
that, rather than the "only when you buy" phrasing that was inaccurate on
`sleepy_clock`.

---

### SEC-5 — iOS pulls six third-party packages through `file_picker`, three from mutable branches · Medium · **FIXED** (stage-7 fix round, 2026-08-07)

**Affected component:** `pubspec.yaml` (`file_picker: ^8.1.6`, resolved 8.3.7);
`ios/Flutter/ephemeral/Packages/.packages/file_picker-8.3.7/Package.swift`;
`ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`

Flutter 3.44 resolves iOS plugins through Swift Package Manager, not CocoaPods
(`pod install` installs Flutter alone — the `Pods/` directory still holding
`DKImagePickerController` and friends was stale debris from an older build).
Under SPM, `file_picker`'s `Package.swift` declares:

```swift
dependencies: [
    .package(url: "https://github.com/zhangao0086/DKImagePickerController", branch: "4.3.9")
],
cSettings: [ .define("PICKER_MEDIA"), .define("PICKER_AUDIO"), .define("PICKER_DOCUMENT") ]
```

Both the dependency and all three feature defines are **unconditional** — SPM
offers no equivalent of the CocoaPods `PICKER_MEDIA=false` opt-out. The
resulting transitive graph, from `Package.resolved`:

| Package | Pin | Kind |
|---|---|---|
| DKImagePickerController | **branch `4.3.9`** | photo picker |
| DKCamera | **branch `master`** | camera capture |
| DKPhotoGallery | **branch `master`** | gallery viewer |
| SDWebImage | `5.21.7` | networked image loader |
| SwiftyGif | `5.4.5` | GIF rendering |
| TOCropViewController | `2.8.0` | image cropping |

An app whose only picker call is a document picker links a camera, a photo
gallery and a networked image downloader.

**Supply-chain scenario.** `branch: "4.3.9"` looks like a version and is not —
it is a mutable ref on an individual's personal GitHub repository, as are the two
`master` pins. A force-push or an account compromise upstream changes what a
clean resolve fetches. Code landing that way is linked into an app that can read
the user's employment documents and salary figures, and SDWebImage is already a
network-capable component, so exfiltration would not even need a new capability.

**Mitigation already in place, and the condition on it.** `Package.resolved`
pins exact revisions for all six, including the branch-based ones, so ordinary
builds are reproducible. That protection only holds while the file is **committed
and left alone**:

- it is *not* excluded by the `.gitignore` written for SEC-6 — verified, and it
  must stay that way;
- **never run Xcode's "Update to Latest Package Versions"** before a release, and
  do not delete `Package.resolved` to "fix" a build;
- if a resolve does move, diff the revisions before shipping.

**Recommended, not applied:** the real reduction is dropping `file_picker`. It
exists solely for the Documents feature, which SEC-3 shows is unfinished and may
be cut. If Documents ships, a document-picker-only plugin removes all six
packages and the SEC-1 condition with them. That is an architecture decision for
stage 4a, and it is the single highest-leverage cleanup available on iOS.

#### Resolution — FIXED (stage-7 fix round, 2026-08-07)

The recommendation was taken. `file_picker` is removed from `pubspec.yaml` and
replaced with **`file_selector`** (`^1.1.0`), whose iOS implementation
(`file_selector_ios`) is a single Swift file with `dependencies: []` in its
`Package.swift`, presenting a `UIDocumentPickerViewController` and nothing else.
Android uses `Intent.ACTION_OPEN_DOCUMENT`.

**All six packages are gone, and the iOS package graph now has no remote Swift
Package dependency of any kind.** Every entry in the generated
`FlutterGeneratedPluginSwiftPackage/Package.swift` is a local path, and **both
`Package.resolved` files no longer exist** — Xcode removed them on the first
resolve because there is nothing left to pin. The mutable-branch exposure is
therefore not mitigated but *absent*: there is no upstream ref, on anyone's
personal account, that a clean resolve can fetch.

This retires the standing conditions this finding attached to releases. "Keep
`Package.resolved` committed", "never run *Update to Latest Package Versions*",
"diff the revisions if a resolve moves" — none of them have a subject any more.
**If a future dependency reintroduces a `Package.resolved`, all three come back
with it.**

**Verified against the built artefact rather than the manifest.** Symbol scan of
`Payload/Runner.app/Runner` from the build-7 App Store IPA:

| Symbol | `strings` | `nm` |
|---|---|---|
| `UIImagePickerController` | 0 | 0 |
| `PHPhotoLibrary` | 0 | 0 |
| `PHAssetCollection` | 0 | 0 |
| `DKImagePickerController` | 0 | 0 |
| `DKCamera` | 0 | 0 |
| `DKPhotoGallery` | 0 | 0 |
| `SDWebImage` | 0 | 0 |
| `SwiftyGif` | 0 | 0 |
| `TOCropViewController` | 0 | 0 |
| `AVCaptureDevice` | 0 | 0 |

Compare the same scan on build 5, recorded in `PIPELINE.md`:
`DKImagePickerController` 115, `SDWebImage` 90, `DKPhotoGallery` 87, `DKCamera`
23, `UIImagePickerController` 6.

A zero count only means something if the scan can find anything, so the control
is stated too: `UIDocumentPickerViewController` and `FileSelectorPlugin` both
appear **4** times in the same binary. The scan was also run across the entire
`Payload/` tree, not just the main executable — 0 files contain any of the five
names — and `otool -L` shows no photo, camera or asset framework linked.

**This also closes the real-world consequence SEC-1 and SEC-5 jointly caused.**
The two findings were recorded as independent and were the same fact: SEC-1
removed the purpose strings on the grounds that no call site touches those APIs,
which is true of the Dart code and irrelevant to Apple's scan of the linked
binary. Uploads 5 and 6 were both rejected with **ITMS-90683**. The absence of
`NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription` in
`ios/Runner/Info.plist` is now a property of the binary and is reproducible with
the command recorded in `docs/PRODUCT_SPEC.md` § Permissions → iOS.

One correction worth keeping from that episode: a purpose string does **not**
affect the privacy nutrition label, which is about data *collection*. "Data Not
Collected" was publishable either way. The defect SEC-1 correctly identified was
the *wording* — "upload document images for analysis" described a server-side
pipeline that does not exist.

---

### SEC-6 — `.gitignore` gaps ahead of the public repo push · Medium · FIXED

**Affected component:** `.gitignore`

The repo is not yet under git, and stage 7 pushes it to the public `mksoft-ltd`
org. The two things that would have been catastrophic were **already correctly
ignored** — `android/key.properties` and `android/app/keystore/` — and it is worth
being explicit that no credential was found exposed. This app is already live on
Play, so `android/app/keystore/release.jks` is the only key that can ever ship an
update to it; publishing it would let anyone sign an artifact Play accepts as
ByeByeJob.

What was missing was everything around them:

- **no bare `*.jks` / `*.keystore` / `key.properties` backstop** — the existing
  rules are path-anchored, so a keystore generated anywhere else was not covered;
- **no Apple credential patterns** at all (`*.p8`, `*.p12`, `*.mobileprovision`,
  `*.cer`, `.env`), which arrive with fastlane at stage 7;
- **`/android/local.properties`** — present on disk, holding absolute SDK and
  Flutter paths plus the generated `flutter.*` build keys;
- **`ios/Flutter/Generated.xcconfig`** — present, generated per build, says "do
  not check into version control" in its own header, and see SEC-7 for what it
  was carrying;
- **`ios/Pods/`, `ios/.symlinks/`, `.gradle/`**, and the desktop ephemeral dirs.

**Fix applied.** All of the above added, in commented blocks explaining why each
matters rather than as a bare list. `Package.resolved` is deliberately **not**
ignored — SEC-5 depended on it being committed. (Since the stage-7 fix round
there is no `Package.resolved`: the iOS graph has no remote Swift Package left
to pin. The `.gitignore` rule stays as written so that if one ever reappears it
is tracked from the first build rather than after someone notices.)

---

### SEC-7 — `Generated.xcconfig` left configured for the screenshot harness · Low · RESET

**Affected component:** `ios/Flutter/Generated.xcconfig`

At the start of this audit the file read:

```
FLUTTER_TARGET=integration_test/screenshots_test.dart
DART_DEFINES=U0NSRUVOU0hPVF9NT0RFPXRydWU=,...
```

The base64 decodes to `SCREENSHOT_MODE=true`. The file was left that way by the
last screenshot run and is not regenerated by an Xcode build — only by
`flutter build` / `flutter run`.

**The paid unlock was never at risk, and that is worth stating precisely.**
`AppInfo.screenshotMode` is `!kReleaseMode && bool.fromEnvironment(...)`
(`app_info.dart:43`). Both operands are compile-time constants, so a release
build folds it to `false` and tree-shakes the seeding branches regardless of the
define. `test/screenshot_mode_release_guard_test.dart` pins this. The guard is
correct and doing its job.

The live risk was the **other** line: an Xcode *Archive* taken from that state
would have built `integration_test/screenshots_test.dart` as the app entry point
— shipping the test harness instead of the app.

**Status:** reset to `FLUTTER_TARGET=lib/main.dart` with the define gone, by the
`flutter build ios --release --no-codesign` run performed during this audit, and
now git-ignored under SEC-6. **Stage 7 must build via `flutter build ipa`, never
an Xcode Archive against whatever the last screenshot run left behind.**

---

### SEC-8 — Release build type has no R8 / minify / resource shrinking · Low · OPEN, stage 7

**Affected component:** `android/app/build.gradle.kts:50-54`

```kotlin
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
    }
}
```

The house pattern (house-facts §7, template `wheel_of_choices`) also expects
`isMinifyEnabled = true`, `isShrinkResources = true` and proguard rules.
Confirmed absent on evidence rather than by reading: the release APK I built
carries `Lcom/froggyeye/byebyejob/MainActivity;` as a readable class name, so R8
did not run.

**Why this stays Low.** There is nothing in the binary worth hiding — no API key,
no secret, no token, no endpoint. Reverse engineering yields the statutory rate
tables, which are published by GOV.UK and the IRS. The Pro flag is trivially
patchable either way; obfuscation is not an entitlement control.

**Not applied here, deliberately.** Enabling R8 without proguard rules and a
verified device run risks breaking `in_app_purchase` reflection paths on an app
that is **already live**, and a broken billing path on an update is far worse
than unobfuscated class names. Stage 7 should adopt the house pattern with a real
signed build and an on-device purchase test, or record the deviation.
**Signing configuration was not touched by this audit.**

---

### SEC-9 — Pro entitlement is an unverified local flag · Medium · ACCEPTED (house norm)

**Affected component:** `lib/providers/entitlement_provider.dart` (`_grant`,
line 132; `init`, line 89)

Entitlement is `_box.put('pro_unlocked', 'true')` in the Hive `settings` box,
granted on any `purchased` or `restored` event. There is no receipt validation,
no signature check, no server, and no downgrade path once set.

**This is the documented house design and is graded accordingly.** Blast radius
is one £4.99 non-consumable on a device the attacker already controls; no
credential, token, PII or backend is reachable, and with no server there is
nowhere to verify a receipt. It is not worse than `sleepy_clock` or
`passport_photo_app`. Grading it High would fail the gate on a deliberate
founder decision.

The implementation is also better than the pattern usually is, and the good parts
are worth keeping through any refactor:

- `PurchaseService.buy()` returns `StartPurchaseResult` — deliberately narrower
  than the outcome type — so no caller can mistake "the sheet is up" for "the
  purchase went through" (`purchase_service.dart:19-26`);
- unknown products are still completed so the queue cannot stall (line 186);
- `displayPrice` has **no hardcoded fallback**, so a failed product query shows
  "Unlock Pro" rather than quoting a price in the wrong currency;
- restore is reachable in two places without hitting a lock first.

**Hardening if it is ever wanted** (all optional, none blocking): a keystore- or
keychain-backed HMAC over the flag; carrying `verificationData` through the
existing service seam; a cold-start re-check that only ever *downgrades* when the
store positively answers, never on a timeout or an offline launch.

---

### SEC-10 — Hive `settings` box is unencrypted at rest · Low · ACCEPTED

**Affected component:** `lib/main.dart:18`, `Hive.openBox<String>('settings')`

The box holds `onboarding_completed`, `selected_country`, `pro_unlocked` and the
reminders JSON. The reminders payload is user-typed free text —
`Reminder.title` and `Reminder.description` against types like
`settlementDeadline` and `noticePeriodEnd` — so it can carry real detail about
someone's situation. It is stored in plaintext in app-private storage.

Accepted at Low: the file is app-private, backup and device transfer are both
off, and the OS provides full-disk encryption. `Hive.openBox(encryptionCipher:)`
with a key in Keystore/Keychain is the upgrade path if the founder ever wants
defence against a device-compromise threat model, but it is disproportionate for
this product today and adds a real key-loss failure mode.

---

### SEC-11 — `integration_test` links into the release iOS binary · Low · OPEN, stage 7

**Affected component:**
`ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift`

Verified after a `--release` build: `integration_test` is still listed as both a
package dependency and a linked product. It is a `dev_dependencies` entry that
Flutter's generated SPM package does not filter by build mode.

Low: it is dead weight and a slightly larger debug surface, not an exposure — the
harness opens nothing on its own in a release build. Stage 7 should check whether
it is present in the final IPA and, if Apple raises it, the workaround is
building with the plugin temporarily removed. Worth knowing about before a
rejection makes it urgent.

---

## Verified clean

Things checked that produced no finding, recorded so later stages do not redo
them or assume the opposite.

**Merged RELEASE manifest** — parsed from
`build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`
after a real `flutter build apk --release`, not the debug manifest and not by
grepping source:

- Exactly the **four expected permissions**, none of them runtime/dangerous:
  `INTERNET`, `ACCESS_NETWORK_STATE`, `com.android.vending.BILLING` (all from
  `in_app_purchase`) and the AndroidX
  `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. No `POST_NOTIFICATIONS`, no
  `VIBRATE`, no exact-alarm, no media or storage permission.
- `android:allowBackup="false"` with **both** `@xml/backup_rules` and
  `@xml/data_extraction_rules` wired.
- No `android:usesCleartextTraffic` and no `android:debuggable`.
- **Exported components:** only `MainActivity` (launcher, as expected) and
  AndroidX `ProfileInstallReceiver`, and the latter is guarded by
  `android.permission.DUMP`. `share_plus`'s `ShareFileProvider` is
  `exported="false"` and works by URI grant. Nothing unexpected is exposed.

**Backup rules genuinely cover the Hive box** — this was the specific claim to
verify rather than trust, and the obvious reasoning for it is wrong in a way
worth writing down.

`Hive.initFlutter()` resolves through `path_provider` to Flutter's
`PathUtils.getDataDirectory()`, which is
`context.getDir("flutter", MODE_PRIVATE)` — i.e. **`<dataDir>/app_flutter/`**, a
*sibling* of `files/`, not a child of it (verified in
`/opt/homebrew/share/flutter/engine/src/flutter/shell/platform/android/io/flutter/util/PathUtils.java:22-29`).
So the Hive box sits in the backup **`root`** domain, **not** the `file` domain.
A rules file that excluded only `domain="file"` would look correct and would
miss every Hive box in the app.

This one is safe because **both** files exclude all five domain roots — `root`,
`file`, `database`, `sharedpref`, `external` — and `<exclude domain="root"/>`
prunes the entire subtree (`BackupAgent.fullBackupFileTree()` compares canonical
paths and `continue`s before enqueuing children on a hit). `pro_unlocked` and
every stored reminder are therefore excluded on both API generations.

Credit where it is due, precisely: `allowBackup="false"` is the **cloud-backup**
control, and the `<device-transfer>` block in `data_extraction_rules.xml` is what
covers **device-to-device** on API 31+ — `allowBackup` does not. Both are
present, so the entitlement cannot ride a restore or a phone-to-phone transfer
onto a device signed into a different store account.

**No egress from app code** — grepped for `HttpClient`, `package:http`,
`package:dio`, `Socket`, `WebSocket` and bare `.get(Uri`/`.post(Uri` across
`lib/`: nothing. `http 1.6.0` appears in `pubspec.lock` only as a transitive
build-tooling dependency and is never imported by app code. The only outbound
calls are `launchUrl` at three sites (`source_link.dart:53`,
`legal_screen.dart:177` mailto, `paywall_screen.dart:408` privacy policy) and the
store billing client.

**No secrets anywhere.** No API key, token, password or credential in `lib/`, in
the assets, or in either plist. `key.properties` holds real signing secrets and is
correctly git-ignored; its `storeFile=keystore/release.jks` resolves inside the
ignored `android/app/keystore/` directory.

**Logging is clean.** Every `debugPrint` in `lib/` (10 sites, all in
`purchase_service.dart` bar one in `reminders_screen.dart`) logs an exception or a
`notFoundIDs` list. **No salary, date, document name, calculation or purchase
token is logged**, and there are no bare `print()` calls.

**The screenshot seeder does not touch real user data.** `ScreenshotSeed.apply`
writes exactly one key, `onboarding_completed`, and returns early unless
`screenshotMode`. It does not persist the demo salary over anything the user
entered — a failure mode worth checking because it is common in this harness
pattern.

**Supply chain (Dart).** 26 direct and 113 transitive packages, all mainstream
pub.dev entries at current versions. `pdf 3.11.3`, `share_plus 10.1.4`,
`hive_flutter 1.1.0`, `in_app_purchase 3.3.0` are all sane. Nothing unexpected,
no abandoned or typosquat-looking package. The iOS-native side is the exception
and is SEC-5. (Since the stage-7 fix round it is no longer an exception: the
iOS graph has **no remote Swift Package dependency at all**. The Dart graph
gained `file_selector`'s six first-party federated packages plus `http` and
`web`, none of which compile into a mobile binary.)

**Pod privacy manifests.** Every `PrivacyInfo.xcprivacy` in the transitive iOS
graph — SDWebImage, DKImagePickerController, DKPhotoGallery, SwiftyGif — declares
`NSPrivacyCollectedDataTypes` **empty**, `NSPrivacyTracking` **false** and no
tracking domains. They declare only `FileTimestamp` as a required-reason API.
This is the check that sank a "No data collected" claim on `passport_photo_app`,
where ML Kit declared Device ID and analytics collection. **It does not sink it
here** — the label is supportable on binary evidence.

---

## Privacy label recommendation

### Apple — App Privacy: **"Data Not Collected"**

Supportable on evidence, and cleaner than the Android answer. StoreKit is
first-party Apple, so the purchase involves no third-party SDK telemetry at all,
and every bundled pod's privacy manifest declares zero collected data types and
no tracking. Answer **No** to tracking; declare no data types; no ATT prompt is
needed and none should be added.

`ITSAppUsesNonExemptEncryption` is already `false` in `Info.plist`, which is
correct — the app uses no encryption beyond system HTTPS.

### Google Play — Data safety: **"No data collected", "No data shared"**

Also supportable, but it rests on a **carve-out rather than an empty binary**, and
whoever fills the form should know that.

The release AAB contains Play Billing's `datatransport`/Firelog telemetry — the
merged manifest shows `TransportBackendDiscovery`, `JobInfoSchedulerService` and
`AlarmManagerSchedulerBroadcastReceiver`, pulled in transitively under
`in_app_purchase`. It is live code, not a declared-but-dead shell; searching the
dex for its endpoint finds nothing only because `transport-backend-cct` stores
that string character-interleaved on purpose.

It is nonetheless correctly excluded from the declaration, for reasons that
differ in kind from an analytics SDK:

1. Play's Data safety scope **excludes data Google Play itself collects to
   process a purchase**. This is the store client, not a developer-chosen feature
   SDK.
2. **No vendor privacy manifest declares collection** — checked, all empty. That
   is precisely what made the ML Kit case on a sibling app indefensible.
3. Nothing the user types is in scope of it at any point.

**Two conditions the metadata must respect** (stage 5 and stage 6 own these):

- **No store text, screenshot caption or privacy-policy line may claim the app
  never uses the internet.** "Works offline", "no account needed", "your data
  stays on your device" are all accurate and safe. "Never touches the internet"
  is not, and it is what turns the carve-out into a misrepresentation. Stage 2
  already encoded this constraint in `screens.js`; it applies to the long
  description too.
- Declare the in-app purchase and keep the free/Pro split honest: the calculator
  is free, four features are gated.

Both stores: the privacy-policy URL must be live and byte-identical to what is
filed. `AppInfo.privacyPolicyUrl` still points at
`https://mksoft-ltd.github.io/byebyejob/privacy_policy.html`, which **does not
exist until stage 7 pushes the repo**. The policy content is now correct
(SEC-4) — the hosting is not yet done.

**One store-copy correction carried from earlier stages, restated because it is
a privacy claim:** nothing in the app schedules a notification, so no metadata
may promise reminders, alerts or notifications. Reminders are an in-app list of
dates.

---

## Gate

Run after every fix in this audit:

- `flutter analyze` — **0 issues**
- `flutter test` — **260 passing, 0 failing**
- `flutter build apk --release` — **OK** (used to produce the merged release
  manifest parsed above)
- `flutter build ios --release --no-codesign` — **OK** (also reset SEC-7)

## Files changed by this audit

| File | Change |
|---|---|
| `ios/Runner/Info.plist` | SEC-1: removed both `NS*UsageDescription` keys |
| `docs/PRODUCT_SPEC.md` | SEC-1: rewrote § Permissions → iOS with the real state and the condition |
| `lib/services/pdf_export_service.dart` | SEC-2: added `clearCache()`, swept before each export |
| `lib/main.dart` | SEC-2: un-awaited startup sweep |
| `privacy_policy.md`, `assets/legal/privacy_policy.md` | SEC-4: added In-App Purchases section, corrected date, kept identical |
| `.gitignore` | SEC-6: credentials, keystore backstops, generated iOS/Android state |
| `ios/Podfile` | SEC-5: `PICKER_MEDIA`/`PICKER_AUDIO` off for the CocoaPods path, with a comment stating plainly that SPM ignores them — **both flags deleted in the stage-7 fix round** along with `file_picker` itself, so nothing is left looking load-bearing that never was |

Signing configuration was not modified.

---

Verdict: PASS
