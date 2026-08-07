// The store screenshot set, in marketing order. This is the machine-readable
// twin of ../screenshot_specs.md — change both together.
//
// `run` names the capture run the raw has to come from, because the entitlement
// is pinned per-run by --dart-define=SCREENSHOT_LOCKED. `state` is everything
// beyond that: the navigation the capture performs and what has to be on
// screen when it fires. The demo seed (--dart-define=SCREENSHOT_MODE=true)
// already skips onboarding, fills the UK calculator with a worked case and
// unlocks Pro; see lib/core/utils/screenshot_seed.dart.
//
// Four copy rules that are easy to undo by accident:
//   1. Never advise. The app estimates from published statutory rates and says
//      so on every results surface. No headline may read as "what you should
//      accept" or as legal advice. See store_assets/BRAND.md, Tone of voice.
//   2. Never promise alerts. /more/reminders lists dates; nothing schedules a
//      notification and the plugin has been removed. No "remind", "alert",
//      "notify" or "never miss a deadline" — docs/PRODUCT_SPEC.md, Gaps 1.
//   3. No currency figures in headline or subhead copy. One rendered set ships
//      to every storefront, so a price baked into an image is wrong in all but
//      one of them. Figures *inside* a capture are fine — they are the app's
//      own output, and the seed keeps them ordinary on purpose.
//   4. No "never touches the internet" absolutes. The binary carries Play
//      Billing / StoreKit and url_launcher opens GOV.UK, ACAS, DOL and IRS
//      pages. "No ads. No account. Your figures stay on your phone." is the
//      strongest wording that is actually true.
window.BBJ_SCREENS = [
  {
    slug: '01_result',
    screen: 'Calculator — UK result',
    run: 'pro',
    // Copy rule 1, and the reason it is written down. This card read "What the
    // law says you're owed" until stage 6 (H-4). That asserts a determination of
    // legal entitlement, directly above a screen whose own disclaimer calls the
    // figure an estimate for guidance only — and one rendered set ships to both
    // storefronts, so it also sat over an en-US description opening "Nothing in
    // US law says your employer owes you a payout at all". The headline now
    // describes the calculation, and is true under either regime.
    headline: 'Every figure, line by line',
    accent: 'line by line',
    sub: 'Redundancy pay, notice and tax — each with the rule behind it.',
    state:
      'The UK calculator with the seeded case already run, scrolled so Net ' +
      'Total sits 12px below the app bar. In frame: Net Total, Gross Total, ' +
      'the Breakdown heading and the Statutory Redundancy Pay row — pinned by ' +
      'expectInFrame in the harness. The Notice Pay row is NOT pinned: with ' +
      'the app bar and bottom nav excluded the visible band is 752pt on the ' +
      'Android emulator and 746pt on the 6.9" iPhone, and a five-element span ' +
      'is 746pt, so pinning it passed on one device and failed on the other by ' +
      'a single point. See §4a. Seed values: 11 years’ ' +
      'service, age 47, £900/week (lib/core/utils/screenshot_seed.dart), ' +
      'chosen to be unremarkable so no screenshot promises a payout the app ' +
      'cannot produce. The guidance-not-advice line is NOT in this frame — it ' +
      'is 1,177px below the total on a 393x852 screen and is carried by 02 ' +
      'instead. See screenshot_specs.md §4a.',
  },
  {
    // The slug is historical: this card framed the tax breakdown until the
    // page was measured on a real device. Renaming it would mean changing
    // integration_test/screenshots_test.dart and render.sh in lockstep, and a
    // mismatch silently renders a "capture missing" card, so it stays.
    slug: '02_breakdown',
    screen: 'Calculator — official sources and the guidance line',
    run: 'pro',
    headline: 'Not our numbers. The law’s.',
    accent: 'The law’s.',
    sub: 'Every figure links to GOV.UK or ACAS. Check it yourself.',
    state:
      'The same result, scrolled to the very bottom. In frame: the "Official ' +
      'Sources" heading, the GOV.UK link, the ACAS link and the ' +
      'guidance-not-advice line — all four pinned by expectInFrame. The band-' +
      'by-band tax rows are NOT in this frame; they sit ~1,200px above the ' +
      'sources and cannot share a screen with them. Card 01 already shows ' +
      'Gross Total and Net Total together, which is what carries the tax story ' +
      'for the set. See screenshot_specs.md §4a.',
  },
  {
    slug: '03_comparison',
    screen: 'Offer comparison — results',
    run: 'pro',
    headline: 'Check the offer against the floor',
    accent: 'against the floor',
    sub: 'Your employer’s offer next to the statutory minimum, item by item. Part of Pro.',
    state:
      'The comparison results with an offer entered that lands *below* ' +
      'statutory on at least one line, so both the positive and the negative ' +
      'colours appear and the total difference row has something to say. Each ' +
      'row states its direction in words as well as in colour — that is a ' +
      'deliberate accessibility property (BRAND.md) and the capture must not ' +
      'be cropped to the colour swatches alone.',
  },
  {
    slug: '04_checklist',
    screen: 'Guided checklist',
    run: 'pro',
    // Was "Know what to do next" (stage 6, M-6). Milder than H-4 — it described
    // a procedural checklist rather than a legal position — but it is the same
    // verb doing the same work as the live v1.0 listing's "KNOW YOUR RIGHTS",
    // on a set whose own rule 1 forbids the pattern. Renamed to state what the
    // screen is instead of what the user will know.
    headline: 'The steps, in order',
    accent: 'in order',
    sub: 'A stage-by-stage checklist for the weeks ahead.',
    state:
      'The checklist with the first stage partly ticked, so both the completed ' +
      'and the outstanding states are visible along with the progress ' +
      'indicator. Do NOT capture /more/reminders for this slot, and do not let ' +
      'any reminder wording reach the frame: nothing in the app schedules a ' +
      'notification, so a shot of a dated list next to the phrase "what to do ' +
      'next" would read as a promise of alerts. See copy rule 2.',
  },
  {
    slug: '05_us',
    screen: 'Calculator — US severance, or the WARN Act check',
    run: 'pro',
    headline: 'US layoffs too, including WARN',
    accent: 'including WARN',
    sub: 'Federal tax and FICA on severance, plus a WARN Act check.',
    state:
      'The country toggle switched to US, the severance form filled and run, ' +
      'scrolled so the estimated-liability note sits 120px from the top. The ' +
      'REQUIRED element is that note — the figure is an estimated annual tax ' +
      'liability, and employers withhold severance at the flat 22% ' +
      'supplemental rate, so it will not match a payslip. The federal bracket ' +
      'rows and FICA line are wanted in the same frame and normally fit, but ' +
      'the note is what the card must not lose. Same page-length caution as ' +
      '01 and 02 applies: see screenshot_specs.md §4a before adding a second ' +
      'must-have element to any results shot.',
  },
  {
    slug: '06_pro',
    screen: 'ByeByeJob Pro (paywall)',
    run: 'locked',
    headline: 'One payment. No subscription.',
    accent: 'No subscription.',
    sub: 'The calculator is free and stays free. No ads, no account.',
    state:
      'The paywall in its PRE-PURCHASE state: the free-vs-Pro table with the ' +
      'calculator, the tax breakdown, the eligibility and red-flag checks and ' +
      'the checklist already ticked in the free column, the "One payment. No ' +
      'subscription." card, the buy button and the privacy-policy link in the ' +
      'footer. Needs the locked run. The button MUST read "Unlock Pro" with no ' +
      'figure — one image ships to every storefront, so a baked-in £4.99 is a ' +
      'wrong price everywhere but the UK. This is also the review screenshot ' +
      'both consoles want against com.froggyeye.byebyejob.pro.',
  },
];

// Canvas sizes, one per store target. The stores auto-scale down from these.
//
// `device` is the width of the phone bezel on the 1080-unit artboard. It is
// per-platform because the capture is scaled to the frame's *width* and the
// surplus height is clipped (see screenshot.css) — so this width is what
// decides how much of the screen survives. Too narrow and the device stops
// bleeding off the bottom and floats; too wide and the bottom of the app is
// cut off.
//
// iPad: decided at stage 6 (H-6). KEEP the device family, shoot NO new set, and
// do NOT clear the six iPad screenshots the live listing carries from v1.0.
// TARGETED_DEVICE_FAMILY is "1,2" in all three Runner configurations and the app
// is already live with iPad installs possible, so dropping the family would
// strand those users and read to Apple as a capability regression on an update.
// Shooting a fresh 2064x2752 set would make the listing worse, not better: there
// is not one LayoutBuilder, ConstrainedBox or maxWidth anywhere in lib/, so
// honest iPad captures would show stretched phone layouts. App Store Connect
// retains existing screenshots across a version update, so submission is not
// blocked. Constrain content to a max width and shoot an iPad set in v1.2.
window.BBJ_PLATFORMS = {
  ios69: { w: 1320, h: 2868, label: 'iPhone 6.9"', raw: 'ios', device: 940 },
  ios67: { w: 1290, h: 2796, label: 'iPhone 6.7"', raw: 'ios', device: 940 },
  android: { w: 1080, h: 1920, label: 'Play phone', raw: 'android', device: 830 },
};
