import 'dart:io' show Platform;

import 'package:byebyejob/app.dart';
import 'package:byebyejob/core/constants/app_info.dart';
import 'package:byebyejob/core/constants/app_strings.dart';
import 'package:byebyejob/core/router/app_router.dart';
import 'package:byebyejob/core/utils/screenshot_seed.dart';
import 'package:byebyejob/features/calculator/widgets/uk_calculator_form.dart';
import 'package:byebyejob/features/calculator/widgets/us_calculator_form.dart';
import 'package:byebyejob/features/documents/screens/documents_screen.dart';
import 'package:byebyejob/features/paywall/screens/paywall_screen.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:byebyejob/services/document_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:integration_test/integration_test.dart';

/// Capture exactly one slug and stop, e.g. `--dart-define=SCREENSHOT_ONLY=05_us`.
///
/// **The iOS simulator requires this, one run per slug.** `binding.takeScreenshot`
/// does not work there at all (it returns the launch storyboard layer), so the
/// driver is configured to photograph the simulator from the host with
/// `xcrun simctl` instead. But the driver delivers its `onScreenshot` callbacks
/// *after* the test body has finished, so every host-side grab photographs
/// whichever screen the run happened to end on. Taken in one pass, all five
/// shots of the `pro` run came back byte-identical — five copies of `05_us`,
/// under a green run and a "screenshot: ..." line per slug.
///
/// So on iOS the only ordering that makes a host grab correct is to make the
/// wanted screen the last one: one slug per run. Android needs none of this —
/// it captures in-process off the Flutter surface and a single pass is right.
const _onlySlug = String.fromEnvironment('SCREENSHOT_ONLY');

/// Drives the app through the six store screenshots.
///
/// Run it with `flutter drive`, never `flutter test` — see
/// `test_driver/integration_test.dart` for the exact commands.
/// `binding.takeScreenshot` hands its bytes to a driver, so without one the
/// run passes and writes nothing.
///
/// Everything in the shots is pinned by compile-time defines, so a set
/// captured in August is the same as one captured in December:
///
/// - `SCREENSHOT_MODE=true` skips onboarding, seeds the UK calculator with the
///   demo case (11 years, aged 47, £46,800 / £900 a week) and grants Pro.
/// - `SCREENSHOT_LOCKED=true` takes the Pro grant back for the paywall shot.
///   Without it, `06_pro` photographs the "Pro is active" panel, which is
///   useless as store creative *and* useless as the IAP review screenshot both
///   consoles require against `com.froggyeye.byebyejob.pro`.
///
/// Which run this is decides which shots are taken:
///
/// | run | defines | shots |
/// |---|---|---|
/// | pro | `SCREENSHOT_MODE=true` | `01_result`, `02_breakdown`, `03_comparison`, `04_checklist`, `05_us` |
/// | locked | `+ SCREENSHOT_LOCKED=true` | `06_pro` |
///
/// Slugs are marketing priority, not capture order — they are filenames. They
/// come from stage 2 and are hard-coded in
/// `store_assets/screenshots/screens.js` and `render.sh`, so renaming one here
/// renders a "capture missing" card there instead of a screenshot.
/// `store_assets/screenshot_specs.md` is the prose twin of that list and the
/// authority on what each shot must contain; change all three together.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// True once this run has taken the one shot it was asked for.
  bool stopAfter(String slug) => _onlySlug.isNotEmpty && _onlySlug == slug;

  setUpAll(() async {
    // Android has to render into an image before it can be captured; on iOS
    // the plugin grabs the screen directly.
    if (Platform.isAndroid) {
      await binding.convertFlutterSurfaceToImage();
    }
  });

  /// Real time for layout, route transitions and the seeded calculation to
  /// land.
  ///
  /// Deliberately not `pumpAndSettle` everywhere: several screens animate on a
  /// timer (the country switcher's AnimatedSwitcher, the checklist progress
  /// bar), and settling is not a reliable signal that the frame worth
  /// photographing has arrived.
  Future<void> settle(WidgetTester tester, {int cycles = 12}) async {
    for (var i = 0; i < cycles; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
  }

  /// Brings the app up exactly as `main()` does, and hands back the container
  /// so the harness can drive routing and country directly.
  ///
  /// Navigating through the router rather than tapping the bottom bar is
  /// deliberate: the shots are of screens, and a capture run that fails because
  /// a nav icon moved tells us nothing about whether the screen is right.
  Future<ProviderContainer> launch(WidgetTester tester) async {
    await Hive.initFlutter();
    final settingsBox = await Hive.openBox<String>('settings');
    // A previous run on this device may have left state behind; the shots have
    // to be identical every time.
    await settingsBox.clear();
    ScreenshotSeed.apply(settingsBox);

    // Both overrides `main()` installs. Nothing captured today goes to the
    // Documents tab, but the store has to be here for the day one does — its
    // provider throws unless overridden, exactly like the settings box.
    final container = ProviderContainer(
      overrides: [
        settingsBoxProvider.overrideWithValue(settingsBox),
        documentStoreProvider.overrideWithValue(await DocumentStore.open()),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const RedundancyToolkitApp(),
      ),
    );
    await settle(tester);
    return container;
  }

  Future<void> go(
    WidgetTester tester,
    ProviderContainer container,
    String location,
  ) async {
    container.read(routerProvider).go(location);
    await settle(tester);
  }

  /// The band of the screen the user can actually see.
  ///
  /// The app bar and the bottom navigation bar are opaque and are painted over
  /// the scroll view, so the screen rectangle is not the visible rectangle.
  /// This mattered: `01_result` was scrolled with `topAt: 24`, which put the
  /// "Gross Total" and "Net Total" card titles — the two elements the card
  /// exists for — *behind* the app bar, and sliced the two hero figures in
  /// half at the top edge. A bounds check against the screen passed it, and
  /// the run reported green with an unusable lead screenshot.
  Rect visibleBand(WidgetTester tester) {
    final screen = tester.getRect(find.byType(MaterialApp));
    final appBar = find.byType(AppBar);
    final nav = find.byType(BottomNavigationBar);
    return Rect.fromLTRB(
      screen.left,
      appBar.evaluate().isEmpty
          ? screen.top
          : tester.getRect(appBar.first).bottom,
      screen.right,
      nav.evaluate().isEmpty ? screen.bottom : tester.getRect(nav.first).top,
    );
  }

  ScrollableState scrollerOf(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable).first);

  /// Scrolls so that [what] sits exactly [topAt] logical pixels from the top of
  /// the screen.
  ///
  /// Deliberately a computed jump rather than `scrollUntilVisible`. That helper
  /// only guarantees the widget is *somewhere* on screen, which for these tall
  /// results pages usually means clinging to the bottom edge with the rows the
  /// shot was chosen for still below the fold. A screenshot set has to be
  /// identical every run, and "somewhere on screen" is not identical.
  Future<void> scrollSoThat(
    WidgetTester tester,
    Finder what, {
    double topAt = 24,
  }) async {
    expect(what, findsWidgets,
        reason: 'cannot scroll to something that is not in the tree');
    final position = scrollerOf(tester).position;
    // Measured from the bottom of the app bar, not the top of the screen —
    // every call site means "this far below the chrome", and the screen-
    // relative reading silently parked elements behind the app bar.
    final delta =
        tester.getRect(what.first).top - (visibleBand(tester).top + topAt);
    position.jumpTo(
      (position.pixels + delta).clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      ),
    );
    await settle(tester, cycles: 4);
  }

  Future<void> scrollToBottom(WidgetTester tester) async {
    final position = scrollerOf(tester).position;
    position.jumpTo(position.maxScrollExtent);
    await settle(tester, cycles: 4);
  }

  /// Takes the shot, after giving the platform time to present the frame.
  ///
  /// `binding.takeScreenshot` grabs the *native* surface, not the widget tree.
  /// On iOS that surface lags the tree by more than a pump: two captures taken
  /// at different scroll offsets came back byte-identical (same md5), because
  /// the second one photographed the frame the first had already taken. The
  /// widget assertions passed either way, which is what makes this worth a
  /// helper rather than a comment — the harness would otherwise report a green
  /// run and hand stage 7 six copies of one image.
  ///
  /// So: pump, then wait in real time, then pump again, and only then open the
  /// shutter.
  Future<void> shutter(WidgetTester tester, String slug) async {
    await settle(tester, cycles: 6);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await binding.takeScreenshot(slug);
  }

  /// Asserts [what] is fully inside the frame before the shutter goes.
  ///
  /// The whole failure mode this guards is a capture that looks plausible in a
  /// thumbnail and is missing the one element the card was chosen for — the
  /// source link, the disclaimer, the free column.
  void expectInFrame(WidgetTester tester, String description, Finder what) {
    expect(what, findsWidgets, reason: '$description is not on screen at all');
    final visible = visibleBand(tester);
    final rect = tester.getRect(what.first);
    expect(
      rect.top >= visible.top && rect.bottom <= visible.bottom,
      isTrue,
      reason: '$description is not in the visible band ($rect vs $visible) — '
          'either off screen, or behind the app bar or the bottom navigation '
          'bar, so this capture is not usable as store creative',
    );
  }

  testWidgets('captures the shots this run is configured for', (tester) async {
    expect(
      AppInfo.screenshotMode,
      isTrue,
      reason: 'run this with --dart-define=SCREENSHOT_MODE=true, or the shots '
          'are of an empty form behind the onboarding modal',
    );

    final container = await launch(tester);

    if (AppInfo.screenshotLocked) {
      // ---- run: locked -> 06_pro ---------------------------------------
      // The seeded state grants Pro, which would photograph the thank-you
      // panel instead of the offer.
      await go(tester, container, '/pro');

      expect(find.byType(PaywallScreen), findsOneWidget);
      expect(find.text('Pro is active'), findsNothing,
          reason: 'SCREENSHOT_LOCKED did not take the entitlement back. This '
              'has to be the pre-purchase paywall or it is worthless as store '
              'creative and rejected as the IAP review screenshot');

      // The free column, the reassurance card and the buy button all have to
      // be in one frame: two unlabelled columns of ticks say nothing about
      // what the money buys, and the free column is the whole promise.
      final buyButton = find.textContaining('Unlock Pro');
      await scrollSoThat(tester, find.text('Free'), topAt: 90);

      for (final entry in {
        'the Free column header': find.text('Free'),
        'the Pro column header': find.text('Pro'),
        'the calculator row (free)':
            find.text('Redundancy and severance calculator'),
        'the reassurance card': find.text('One payment. No subscription.'),
        'the buy button': buyButton,
      }.entries) {
        expectInFrame(tester, entry.key, entry.value);
      }

      // Copy rule 3: one rendered set ships to every storefront, so the button
      // must not carry a figure baked into the image.
      expect(find.text('Unlock Pro'), findsOneWidget,
          reason: 'the button is quoting a price. On a simulator with no '
              'store the query returns nothing, which is exactly the state '
              'this shot wants — a figure here means the run picked up a live '
              'storefront and the image would be wrong in every other one');

      await shutter(tester, '06_pro');
      return;
    }

    // ---- run: pro -> 01, 02, 03, 04, 05 --------------------------------

    // 01_result — the UK calculator with the seeded case already run.
    //
    // Framing note, measured on a 393x852 screen: the results page is 2,058
    // logical pixels of scroll. The net total sits at y=1429 and the guidance
    // disclaimer at y=2555, so spec §4 shot 01 — total, breakdown rows *and*
    // the guidance line in one frame — spans 1,177px and cannot fit on any
    // phone the app ships to. The number wins here and the guidance line is
    // carried by 02 instead, which is the card whose whole job is provenance.
    // Flagged for stage 2 in docs/TEST_PLAN.md; do not "fix" it by deleting
    // the assertion.
    await go(tester, container, '/calculator');
    expect(find.byType(UKCalculatorForm), findsOneWidget);
    expect(find.text(AppStrings.yourEstimate), findsOneWidget,
        reason: 'the seeded calculation did not run, so this is a shot of an '
            'empty form');

    // The Notice Pay row used to be pinned here too and is deliberately not
    // any more. Measured with the chrome excluded, the visible band is 752
    // points on the 411x914 Android emulator and 746 on the 440x956 iPhone
    // 17 Pro Max, and the five-element span is 746 — so the same shot passed
    // on Android and failed on iOS by a single point. That is screenshot_specs
    // §4a arriving from a new direction: a results shot pins the elements it
    // genuinely needs, and the fifth was never one of them. Notice Pay still
    // lands in or just under the fold, which reads as more-below rather than
    // as a missing row.
    await scrollSoThat(tester, find.text('Net Total'), topAt: 12);
    for (final entry in {
      'the net total': find.text('Net Total'),
      'the gross total': find.text('Gross Total'),
      'the breakdown heading': find.text(AppStrings.breakdown),
      'the statutory redundancy row': find.text('Statutory Redundancy Pay'),
    }.entries) {
      expectInFrame(tester, entry.key, entry.value);
    }
    await shutter(tester, '01_result');
    if (stopAfter('01_result')) return;

    // 02_breakdown — the same result, scrolled to the official sources.
    //
    // Spec §4 shot 02 asks for the band-by-band tax rows *and* a source link.
    // Those are 1,200px apart on the same page, so they cannot share a frame
    // either. The spec says the source link is "the entire point of this
    // card", so that is what is framed, together with the guidance line.
    await scrollToBottom(tester);
    for (final entry in {
      'the official sources heading': find.text('Official Sources'),
      'the GOV.UK redundancy source': find.textContaining('GOV.UK'),
      'the ACAS source': find.textContaining('ACAS'),
      'the guidance-not-advice line':
          find.textContaining('estimate for guidance only'),
    }.entries) {
      expectInFrame(tester, entry.key, entry.value);
    }
    await shutter(tester, '02_breakdown');
    if (stopAfter('02_breakdown')) return;

    // 03_comparison — an offer that falls short on one line.
    await go(tester, container, '/offer-comparison');
    expect(find.text('Enter Your Offer'), findsOneWidget,
        reason: 'the comparison screen is still locked, so Pro was not granted '
            'by the seed');
    await _fillComparison(tester, settle);
    await scrollSoThat(tester, find.text('Comparison Results'), topAt: 60);
    for (final entry in {
      'the comparison heading': find.text('Comparison Results'),
      'the offer total': find.text('Your Offer'),
      'the statutory minimum': find.text('Statutory Min'),
    }.entries) {
      expectInFrame(tester, entry.key, entry.value);
    }
    await shutter(tester, '03_comparison');
    if (stopAfter('03_comparison')) return;

    // 04_checklist — first stage partly ticked, so both states show.
    // Deliberately not /more/reminders: a dated list beside "what to do next"
    // reads as a promise of alerts and nothing in this app schedules one.
    await go(tester, container, '/more/checklist');
    expect(find.text(AppStrings.progress), findsOneWidget);
    await _tickFirstItems(tester, settle);
    expectInFrame(tester, 'the progress indicator', find.text(AppStrings.progress));
    await shutter(tester, '04_checklist');
    if (stopAfter('04_checklist')) return;

    // 05_us — the severance estimator with a result and the WARN-aware notes.
    //
    // Seeded by the form itself, exactly as the UK one is. It used to be filled
    // here by hand — six fields and two date pickers driven through the real
    // widget tree on a real device — and the run never reached a result.
    container.read(countryProvider.notifier).setCountry(Country.us);
    await go(tester, container, '/calculator');
    expect(find.byType(USCalculatorForm), findsOneWidget);
    expect(find.text(AppStrings.yourEstimate), findsOneWidget,
        reason: 'the US form did not produce a result, so this is a shot of an '
            'empty form. ScreenshotSeed seeds it in USCalculatorForm.initState '
            'and calculates after the first frame');
    // The honesty line: bracket maths is an annual liability, payroll
    // withholds at the flat 22% supplemental rate, so the two will not match.
    await scrollSoThat(
        tester, find.textContaining('estimated tax liability'), topAt: 120);
    expectInFrame(tester, 'the estimated-liability note',
        find.textContaining('estimated tax liability'));
    await shutter(tester, '05_us');
  });
}

/// Fills the offer-comparison form with an offer that is short on redundancy
/// pay, so the shot has both a positive and a negative line to show.
///
/// The employment details drive the statutory side, and the offer is set just
/// under what they produce.
Future<void> _fillComparison(
  WidgetTester tester,
  Future<void> Function(WidgetTester, {int cycles}) settle,
) async {
  await _enterAmount(tester, 'Redundancy/Severance Pay', '6800');
  await _enterAmount(tester, 'Pay in Lieu of Notice', '4200');
  await _enterAmount(tester, 'Holiday/PTO Pay', '950');
  await _enterAmount(tester, 'Annual Salary', '46800');

  await _pickDate(tester, 'Date of Birth', ScreenshotSeed.dateOfBirth, settle);
  await _pickDate(
      tester, 'Employment Start Date', ScreenshotSeed.startDate, settle);

  // Both date dialogs are dismissed with the soft keyboard still up, because
  // the harness types the date rather than driving the calendar grid. Tapping
  // Compare straight after lands on the modal barrier in _RenderTheater while
  // the route is still animating out — the tap is swallowed, no result is
  // built, and the only symptom is a hit-test *warning* on stdout followed two
  // helpers later by "Comparison Results is not in the tree". Put the keyboard
  // away, let the route finish, and confirm the button is really hittable.
  FocusManager.instance.primaryFocus?.unfocus();
  await settle(tester);

  final compare = find.text(AppStrings.compare);
  await tester.ensureVisible(compare);
  await settle(tester, cycles: 4);
  await tester.tap(compare);
  await settle(tester);

  // _compare() validates and bails via a SnackBar rather than throwing, so a
  // rejected form reads downstream as "Comparison Results is not in the tree",
  // which sends whoever is fixing it to the results widget instead of to the
  // field that is actually empty. Surface the app's own message here.
  final complaint = find.descendant(
    of: find.byType(SnackBar),
    matching: find.byType(Text),
  );
  if (complaint.evaluate().isNotEmpty) {
    fail('the Compare button refused the form: '
        '"${tester.widget<Text>(complaint.first).data}"');
  }

  expect(
    find.text('Comparison Results'),
    findsOneWidget,
    reason: 'Compare was tapped, the form was not rejected, and no result was '
        'built — so the tap never reached the button. Check stdout for a '
        '"would not hit test" warning: something is still absorbing pointers '
        'over it, which on this screen means a date dialog mid-dismissal',
  );
}

/// Ticks the first two checklist rows so the done and outstanding states, and
/// a part-filled progress bar, are all in the same frame.
Future<void> _tickFirstItems(
  WidgetTester tester,
  Future<void> Function(WidgetTester, {int cycles}) settle,
) async {
  final rows = find.descendant(
    of: find.byType(ListView),
    matching: find.byType(InkWell),
  );
  final count = rows.evaluate().length;
  for (var i = 0; i < 2 && i < count; i++) {
    await tester.tap(rows.at(i));
    await settle(tester, cycles: 3);
  }
}

Future<void> _enterAmount(
    WidgetTester tester, String label, String value) async {
  final field = find
      .ancestor(of: find.text(label), matching: find.byType(TextFormField))
      .first;
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump(const Duration(milliseconds: 120));
}

/// Sets a date field by typing, not by tapping around a calendar.
///
/// The calendar would need a decade of taps to reach a 1979 date of birth, and
/// every one of them is a hit-test that can miss. The picker's keyboard entry
/// mode takes the date as text. The app ships no localisation delegates, so
/// Material's default `en_US` mm/dd/yyyy format is what the field parses.
Future<void> _pickDate(
  WidgetTester tester,
  String label,
  DateTime date,
  Future<void> Function(WidgetTester, {int cycles}) settle,
) async {
  final field = find.text(label);
  await tester.ensureVisible(field);
  await tester.tap(field);
  await settle(tester, cycles: 4);

  // Switch the dialog from calendar to keyboard entry.
  final toggle = find.byIcon(Icons.edit_outlined);
  if (toggle.evaluate().isNotEmpty) {
    await tester.tap(toggle.first);
    await settle(tester, cycles: 3);
  }

  final input = find.descendant(
    of: find.byType(Dialog),
    matching: find.byType(TextField),
  );
  await tester.enterText(
    input.first,
    '${date.month}/${date.day}/${date.year}',
  );
  await settle(tester, cycles: 2);

  await tester.tap(find.text('OK'));
  await settle(tester, cycles: 4);

  // Fail here rather than forty lines later. A date that did not land shows up
  // downstream as "the calculation produced no result", which sends whoever is
  // fixing it to the calculator instead of to this dialog.
  expect(
    find.descendant(
      of: find.ancestor(
          of: find.text(label), matching: find.byType(InputDecorator)),
      matching: find.text('Select date'),
    ),
    findsNothing,
    reason: '"$label" is still empty after picking $date. The picker takes '
        'dates in the Material default en_US mm/dd/yyyy format; if the app '
        'has since gained localisation delegates, this needs the matching '
        'locale format',
  );
}
