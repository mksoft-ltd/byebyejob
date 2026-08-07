# Play Console — Data safety and app content answers (ByeByeJob)

Console-only forms; `supply` cannot upload them. Answer exactly as below.

App: **ByeByeJob** · `com.froggyeye.byebyejob` · v1.1.0 (**versionCode 5**) ·
Play app id `4974591102219120942` · Froggy Eye Ltd.

**This is an update to a live listing, and two things about it change the
answers from last time.** The live production release is versionCode 4
(`1.0.0+4`), which had **no billing permission at all**. This release adds Play
Billing, so the Data safety form, the in-app-purchase declaration and the IARC
digital-goods question all move. The listing also converts from **paid to free**
— see §10, which is a one-way door.

Verified against **built artefacts**, not grepped from source: the release
merged manifest at
`build/app/intermediates/merged_manifests/release/processReleaseManifest/AndroidManifest.xml`
was parsed on 2026-08-07, and the stage-4b security audit
(`docs/audits/security.md`) read the release dex and every bundled privacy
manifest on 2026-08-06.

Release merged manifest, in full — **four permissions, none of them a runtime
(dangerous) permission, and the app declares none of its own**:

| Permission | Contributed by |
|---|---|
| `com.android.vending.BILLING` | `in_app_purchase` |
| `android.permission.INTERNET` | `in_app_purchase` |
| `android.permission.ACCESS_NETWORK_STATE` | `in_app_purchase` |
| `com.froggyeye.byebyejob.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX core (signature-level, internal) |

No camera, microphone, location, contacts, calendar, storage, media,
notification or exact-alarm permission of any kind.
`android:versionCode="5"`, `android:versionName="1.1.0"`,
`android:allowBackup="false"`, with `backup_rules.xml` and
`data_extraction_rules.xml` both excluding `domain="root"` — which covers
`app_flutter/`, where the Hive box and every attached document live.

**`POST_NOTIFICATIONS` and `VIBRATE` were present until 2026-08-06** and are
gone. `flutter_local_notifications` was declared in `pubspec.yaml` and never
imported, so it contributed a runtime permission with nothing to justify it. The
dependency was removed. **Nothing in this app schedules a notification**, which
is load-bearing for §5 and §9.

---

## 1. Data safety — overview answers

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | **Not applicable** — the form stops asking once "collect or share" is No. If a console variant asks anyway, answer **Yes**: the only traffic is the Play Billing client's own, and it is TLS. |
| Do you provide a way for users to request that their data is deleted? | **Not applicable**, same reason. Free-text answer below if one is offered. |
| Does your app comply with the Families policy? | Not applicable — target audience is 18+, not opted into Designed for Families (§7) |
| Privacy policy URL | `https://mksoft-ltd.github.io/byebyejob/privacy_policy.html` |

**Deletion answer, in the free-text box if one is offered:** "The app has no
account and no backend, and holds no user record. Everything the user enters —
employment dates, salary, calculations, checklist progress, saved key dates and
any documents they attach — is written to the app's own storage on the device.
Documents and key dates can be deleted individually in the app, and uninstalling
removes everything. None of it is excluded from deletion because none of it
exists anywhere else: it is excluded from Android cloud backup and from
device-to-device transfer, so no copy travels off the phone."

### 1.1 Why "No data collected" is right — and the condition attached

This app handles **more sensitive material than anything else in the
portfolio**: somebody's salary, their employment dates, and the actual PDF of
their settlement agreement. The answer is still "No data collected", and the
reason is the distinction Play's form is actually asking about — *collection*
means transmitted off the device, not stored on it.

**Nothing this app's own code writes ever leaves the device.** The stage-4b
audit searched `lib/` for `package:http`, `package:dio`, `Socket`, `WebSocket`
and bare `.get(Uri`/`.post(Uri`: **there is no HTTP client anywhere in the app**.
The only outbound calls are three `launchUrl` sites (a source link, a mailto,
and the privacy policy) which hand a URL to the user's browser, plus the store
billing client. Attached documents are copied into an app-private directory and
are never read by anything but the app. The clause explainer matches pasted text
against a list compiled into the binary — there is no server behind it.

**The Android answer nonetheless rests on a scope carve-out, not on an empty
binary, and whoever files this form should know that.** The release AAB contains
Play Billing's `datatransport`/Firelog telemetry — the merged manifest carries
`TransportBackendDiscovery`, `JobInfoSchedulerService` and
`AlarmManagerSchedulerBroadcastReceiver`, pulled in transitively under
`in_app_purchase`. It is live code, not a dead shell; a dex grep for its endpoint
finds nothing only because `transport-backend-cct` stores that string
character-interleaved on purpose. **Any future audit that greps for hostnames and
concludes "no telemetry" has been fooled by the interleaving.**

It is correctly excluded, for reasons that differ in kind from an analytics SDK:

1. **Who chose it, and what for.** Play Billing is Google's store client and the
   only sanctioned way to sell anything on Android. Play's Data safety guidance
   places data Google Play collects to process a purchase outside the
   developer's declaration.
2. **What the vendor declares.** Every `PrivacyInfo.xcprivacy` in the bundle
   declares `NSPrivacyCollectedDataTypes` **empty** and `NSPrivacyTracking`
   **false**. Nothing any vendor signed contradicts the label. (This is exactly
   what sank the claim on the sibling `passport_photo_app`, where ML Kit's own
   manifest declared Device ID and analytics collection.)
3. **What triggers it.** It is billing-library diagnostics tied to the store
   connection and the purchase path — Google's diagnostics about its own client,
   not observations of the user by ByeByeJob. Nothing the user types is in scope
   of it at any point.

**The condition, quoted from `docs/audits/security.md`:**

> "because the Play answer rests on a scope carve-out rather than on an empty
> binary, **no store text may claim the app never uses the internet.**"

**Checked against the copy that ships with this release**, which was written
after that condition:

- The strongest privacy line in either long description is
  *"No ads. No account. Your figures stay on your phone."* — all three true.
- Both long descriptions then say out loud: *"The one thing the app talks to is
  the store — to show the Pro unlock's price in your own currency, and to
  complete or restore a purchase."*
- `privacy_policy.md` §In-app purchases says *"This is the one part of the App
  that uses the network"*, and §External links says government pages open in the
  user's own browser.
- Neither short description, nor any screenshot headline
  (`store_assets/screenshot_specs.md` §3 rule 4), claims offline-only operation.

**If anyone later edits the listing to say "never touches the internet", "fully
offline" or "nothing leaves your device, ever", this Data safety answer stops
being defensible.** An inaccurate Data safety form is a suspension-class
violation, not a rejection-and-resubmit one.

---

## 2. Data types — tick NOTHING

Leave every data type unticked. For the record:

- **Personal info** (name, email, user IDs, address, phone) — there is no
  account, no sign-in, no profile and no backend. The app never asks for a name
  or an email.
- **Financial info.** This is the one that looks alarming and is not. The user
  types a **salary**, a weekly pay figure and an employer's offer, and the app
  computes tax on them — but those figures are held in the app's own Hive box on
  the device and are never transmitted. The Pro unlock is processed by Google
  Play Billing; the app never sees or stores a payment detail and is told exactly
  one thing by the store: whether this Play account owns the unlock. Play's own
  billing transaction is not developer data collection and is not declared here.
- **Files and docs.** The user can attach a redundancy letter or a settlement
  agreement. `file_picker` reaches storage through the system document picker
  (`ACTION_OPEN_DOCUMENT`), which grants per-file access with **no storage or
  media permission** — none appears in the merged manifest. The chosen file is
  copied into an app-private directory, the picker's cache copy is deleted, and
  nothing reads it afterwards but the app. Not collected, not shared.
- **Photos and videos**, **Audio files**, **Location** (precise or approximate),
  **Contacts**, **Calendar**, **Messages**, **Health and fitness** — no such
  permission in the merged manifest and no such API called.
- **App activity, App info and performance, Web browsing, Search history,
  Installed apps, Device or other IDs** — no analytics SDK, no crash reporter, no
  advertising SDK, no advertising ID, and no HTTP client of the app's own.
  `INTERNET` and `ACCESS_NETWORK_STATE` arrive under Play Billing and are not
  declared by this app.
- **Crash logs: No.** There is no crash-reporting SDK in the build.

Locally stored, never transmitted — one Hive box named `settings`:
`onboarding_completed`, `selected_country`, `pro_unlocked` (an offline
entitlement *cache*; the store remains the source of truth), and the JSON
indexes `reminders` (saved key dates) and `documents`. The attached files
themselves live in `getApplicationDocumentsDirectory()/documents`. Calculations
are not persisted at all — they are recomputed from the form each time.

---

## 3. Advertising ID declaration

| Question | Answer |
|---|---|
| Does your app use an advertising ID? | **No** |

No advertising SDK, no `com.google.android.gms.permission.AD_ID` permission, no
`google_mobile_ads` dependency. Answering this correctly is what lets Play's
pre-review checks pass without a query.

---

## 4. App access (login) declaration

| Question | Answer |
|---|---|
| Is any functionality restricted by a login? | **No — all functionality is available without special access** |
| Demo credentials needed | None |

There is no sign-in, registration or backend anywhere in the app. The Pro unlock
is an in-app purchase, not an account. Every screen is reachable from a fresh
install; four features show a faded preview and a route to the paywall rather
than a login wall.

---

## 5. Permission declarations — **file none of them**

Play's separate declaration forms are triggered by specific permissions. **None
of those permissions is in this app's merged manifest**, so none of the forms
applies and none must be filed. Documented here so that a later reviewer does not
have to re-derive it:

| Declaration form | Trigger permission | Present? | Therefore |
|---|---|---|---|
| Exact alarm | `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` | **No** | Do not file. Nothing in the app schedules anything. |
| Full-screen intent | `USE_FULL_SCREEN_INTENT` | **No** | Do not file. |
| Photo and video permissions | `READ_MEDIA_IMAGES` / `READ_MEDIA_VIDEO` | **No** | Do not file. Attaching a document goes through the **system document picker** (`ACTION_OPEN_DOCUMENT`), which grants access to one user-chosen file and needs no broad media permission. This is the trap that caught a sibling app; it does not apply here. |
| All files access | `MANAGE_EXTERNAL_STORAGE` | **No** | Do not file. |
| Location | any location permission | **No** | Do not file. |

**Do not file a declaration "to be safe."** Filing a permission declaration for
a permission the binary does not hold is a contradiction between the form and the
APK, and Play's automated checks read the APK.

One consequence worth stating for §9: because there is no notification
permission, **the app cannot and does not alert anyone about a deadline.** The
key-dates screen is a list. No store text, screenshot or changelog in this
release says *remind*, *alert*, *notify* or *never miss a deadline*.

---

## 6. Content rating (IARC questionnaire)

Content rating is about *content*, not audience — an adult-targeted app is
routinely rated for everyone.

| Question | Answer |
|---|---|
| App category | **All other app types** (**not** "Game") |
| Violence, blood, or scary content | **No** |
| Sexual content or nudity | **No** |
| Profanity or crude humour | **No** |
| Controlled substances (drugs, alcohol, tobacco) | **No** |
| Real-money gambling, or simulated gambling | **No** |
| User-generated content, sharing, or user interaction | **No** — nothing is uploaded, published or shared with other users; no chat, comments, profiles or social features. The user can export a PDF through the OS share sheet, which is the device's own feature, not a service this app runs. |
| Does the app share the user's location with other users? | **No** |
| **Does the app allow users to purchase digital goods?** | **Yes** — one non-consumable unlock, `com.froggyeye.byebyejob.pro`. **This answer changes from the live rating**, which was filed against a build with no billing. |
| Does the app contain ads? | **No** |
| Miscellaneous: does the app collect/transmit personal or sensitive user data? | **No** — see §1–§2 |

Expected outcome: **PEGI 3 / ESRB Everyone / USK 0**. Nothing here should branch
the questionnaire. A low content rating alongside an 18+ target audience (§7) is
normal and not a contradiction: the content is unobjectionable, the subject
matter is adult.

IARC terms must be accepted in the console; the founder has approved this on
previous runs — **re-confirm per app before accepting.**

---

## 7. Target audience and content

| Question | Answer |
|---|---|
| Target age groups | **18 and over** only |
| Does the app appeal to children? | **No** |
| Designed for Families | **Do not opt in** |
| Ads shown to children | Not applicable — no ads |

Unlike the `sleepy_clock` case, this is not a close call, and the reasoning is
short:

- **The subject matter is employment law and personal tax.** Statutory
  redundancy pay, notice periods, settlement agreements, the WARN Act, income
  tax and National Insurance. It is only useful to someone in employment, which
  in both target markets means an adult.
- **The user is a person who has just been told they are losing their job.**
  Nothing in the product is aimed at, or comprehensible to, a child.
- **Nothing in it is built to appeal to a child**, and each of these is checkable
  in the build: no characters, mascots, game mechanics, rewards, collectibles or
  saturated primary colours. `store_assets/BRAND.md` requires the opposite tone —
  it calls for "the calmest thing on their phone" and bans anything that reads as
  pleased about the situation.
- **The store copy addresses an adult throughout** — and here, unlike the sibling
  app, that genuinely is corroboration rather than a distraction, because there
  is no child-facing keyword anywhere in the title, short description or long
  description in either locale.

The one thing that will draw a second look is the **name**: "ByeByeJob" is
jaunty for the subject. It is an established brand on two live store records and
a founder decision (`docs/ASO.md` §2.5), and it is not evidence of a child
audience — no reviewer has ever read a pun as a children's-app signal.

---

## 8. Other app content declarations

| Declaration | Answer |
|---|---|
| Ads | **No, my app does not contain ads** |
| In-app purchases | **Yes** — one non-consumable, `com.froggyeye.byebyejob.pro` ("ByeByeJob Pro"), £4.99 GBP / $4.99 USD set explicitly, Google Play Billing. **New in this release.** |
| Government app | **No** — Froggy Eye Ltd is a private publisher with no government affiliation, and the listing claims none |
| **Financial features** | **None of the above** — see below |
| Health apps | **No** — no medical, wellness or fitness claim of any kind |
| News app | **No** — no news feed, no editorial content, no articles. The app contains statutory figures and explanations of them, refreshed annually when the law changes, which is reference material rather than news. |
| COVID-19 contact tracing or status | **No** |
| Data safety | See §1–§2 |
| Photo and video permissions | **Not applicable — do not file** (§5) |

### The "Financial features" answer, written out because Finance is the category

Moving the Play category to **Finance** (`docs/ASO.md` §3) is likely to surface
the Financial features declaration. **The correct answer is "none of the
above"**, and the reasoning that supports it is:

The declaration enumerates *financial products and services* — lending and
personal loans, debt management, digital funds transfer or money movement,
banking, insurance, investments and securities, cryptocurrency exchange or
wallets, tax preparation and filing, and aggregation of any of those. **ByeByeJob
does none of them.**

What it actually does is **arithmetic on figures the user types in**, against
published statutory rates:

- It **holds no money**, moves no money, and connects to no bank, card, wallet or
  payment account. The only payment anywhere in the app is its own in-app
  purchase, taken by Google Play.
- It **is not a tax preparation or filing service.** It estimates a tax liability
  so a person can sanity-check an offer. It does not prepare a return, does not
  file anything with HMRC or the IRS, is not registered to, and says on the
  result itself that the US figure is an estimated annual liability that will not
  match a payslip because employers withhold at the flat supplemental rate.
- It **gives no advice and makes no recommendation.** Every results surface, and
  the exported PDF, carry a guidance-not-advice line. It never tells the user
  whether to accept an offer.
- It **offers no product, brokerage, referral or lead generation.** There is no
  third party in the app at all — no lender, insurer, adviser or claims firm, and
  no advertising through which one could appear.

A useful comparison: a payslip calculator or a mortgage-repayment calculator sits
in Finance without being a financial product, and this is the same shape. The
statutory-figure provenance is auditable in `assets/data/SOURCES.md`, which
records the source URL and effective date for every number in the app.

**If Play pushes back on the category**, the concession to offer is reverting the
Play primary category to **Business** — a console-only change. Do **not** offer
to remove the tax estimate: it is the entire US value proposition.

### Store settings

| Field | Value |
|---|---|
| App or game | **App** |
| Category | **Finance** (changed from Business — `docs/ASO.md` §3) |
| Email address | `info@froggyeye.com` |
| Website | `https://froggyeye.com` |
| Phone | Optional — omit unless the console requires it |
| External marketing | Leave the default |

### Countries and regions

**Founder decision, flagged and not taken** — `docs/ASO.md` §8. The listing is
currently live in **172 countries** and the app models exactly two legal regimes
(UK rest-of-UK, and US federal). The growth recommendation is to prune to **GB +
US** on a reversibility argument: territory availability swings both ways on both
stores, unlike the price change in §10, and a one-star "doesn't cover Ireland" is
expensive in a category where every rival sits at zero ratings. If the founder
prefers breadth, keep 172 and accept that the two-country limitation is stated in
the long description rather than enforced by availability.

---

## 9. Play Console reviewer notes

```
ByeByeJob works out what somebody facing redundancy (UK) or a layoff (US) is
owed, and what to do next. It is an UPDATE to a live listing and two things
about this release are deliberate:

1. PAID TO FREE. Versions up to 1.0.0 (versionCode 4) were a paid download at
   £3.59/$3.99. From 1.1.0 the app is free with one optional in-app purchase.
   The live Play release sold **zero** units (Play Console, lifetime installs
   0), so no Play buyer is disadvantaged. The App Store sold **one** unit; that
   customer is grandfathered into Pro automatically from the App Store
   receipt's `original_application_version` — an iOS-only path, because Play
   has no receipt equivalent and, with zero units, nothing to grandfather.
2. THE LISTING TEXT IS REPLACED, not edited - title, short and long description
   in both en-GB and en-US, and the category moves from Business to Finance.
   The old copy made claims this build does not support (for example "deadline
   reminders" - nothing in the app schedules a notification). The new copy
   matches what the app does.

WHAT IS FREE, AND WHAT THE PURCHASE UNLOCKS
The whole calculator is free and stays free: UK statutory redundancy pay, US
severance estimation, income tax and National Insurance or federal tax and
FICA, notice pay, holiday/PTO, the eligibility check, the federal WARN Act
check, the red-flag questions, the guided checklist, meeting preparation, saved
key dates and document storage. There is no time limit, no usage cap and no
trial - test/pro_gate_test.dart pins that the calculator is not gated.
ByeByeJob Pro (com.froggyeye.byebyejob.pro, one-time non-consumable) unlocks
exactly four things: PDF export of a calculation, the letter and email
templates, offer comparison, and the plain-English clause explainer. Each
locked screen shows real output of the feature behind a fade and a route to the
paywall, never a blank wall. The paywall is at More > Legal & About >
"ByeByeJob Pro" and states "one payment, no subscription"; Restore Purchase is
on it and reachable on every launch. The displayed price comes from Play
Billing; no price is hardcoded, so before the product is live the button reads
"Unlock Pro" with no figure.

NO ACCOUNT
No sign-in, registration, profile or backend anywhere. Every feature works from
a fresh install, so no demo credentials are needed.

EVERYTHING IS ON THE DEVICE
Salary, employment dates, calculations, checklist progress, saved key dates and
any documents attached are written to the app's own storage and are never
transmitted. There is no HTTP client anywhere in the app's code. Attached files
are copied into an app-private directory through the system document picker, so
no storage or media permission is held. The clause explainer matches pasted
text against a list compiled into the binary - it is not a language model and
nothing pasted leaves the phone. Data is excluded from cloud backup and from
device-to-device transfer (allowBackup=false plus both rule files), partly
because it is somebody's redundancy paperwork and partly so a restore cannot
carry the Pro unlock onto an account that never bought it.

PERMISSIONS
Four, none of them runtime and none declared by us: INTERNET,
ACCESS_NETWORK_STATE and com.android.vending.BILLING all arrive under Play
Billing, plus AndroidX's internal DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION.
POST_NOTIFICATIONS and VIBRATE were removed in this release along with an
unused dependency. NOTHING SCHEDULES A NOTIFICATION and no store text promises
one.

WHERE THE NUMBERS COME FROM
Every statutory figure is sourced and dated in assets/data/SOURCES.md and links
out to the page it came from - GOV.UK, ACAS, the US Department of Labor or the
IRS. UK figures are the 2026/27 limits in force from 6 April 2026 (SI 2026/310);
US figures are tax year 2026 (Rev. Proc. 2025-32) plus the SSA wage base; the
federal WARN Act is unchanged since 1989. A unit test fails once the next
uprating is due, so the app cannot quietly go stale. Froggy Eye Ltd has no
government affiliation and claims none; those links exist so a user can check
our arithmetic against the source.

WHAT IT DOES NOT CLAIM
It is a calculator, not legal, tax or financial advice, and says so on every
results screen and in the exported PDF. It holds no money, moves no money and
connects to no bank. The listing states its limits plainly: UK income tax is
rest-of-UK, Northern Ireland's own statutory limits are not modelled, US
results are federal only with state tax typed in by the user and state
mini-WARN laws not modelled. No user-generated content is published or shared,
no chat, no social features, no ads.

Contact: Froggy Eye Ltd - info@froggyeye.com
```

---

## 10. The paid-to-free switch is irreversible on Play — read before clicking

> *"You can change your app from paid to free. Once your app has been offered
> for free, the app can't be changed to paid."*
> — [Play Console Help, Set up your app's prices](https://support.google.com/googleplay/android-developer/answer/6334373)

Charging for this app again would mean a new package name, i.e. a new app. It is
still clearly the right move — seven months live at £3.59 produced **0 installs**,
so the paid model has already been tested and returned zero, and nobody is
disadvantaged. But stage 7 should click it knowing it is permanent.

Order of operations at the console, from `docs/MONETIZATION.md` §5:

1. Upload the 1.1.0+5 AAB **first** — Play needs a build carrying
   `com.android.vending.BILLING` before the in-app product can be created.
2. Create `com.froggyeye.byebyejob.pro`, non-consumable, £4.99 GB / $4.99 US as
   explicit per-territory prices.
3. Convert the app from paid to free.
4. Attach the IAP review screenshot — shot `06_pro`, produced by the
   `SCREENSHOT_LOCKED=true` run.
5. Change the category to Finance.
6. Re-run the content rating questionnaire (§6) — the digital-goods answer has
   changed.

---

*Written 2026-08-07 · release-manager · permissions and version re-verified
against the release merged manifest the same day; privacy findings from
`docs/audits/security.md` (2026-08-06).*
