import 'dart:async';

import 'package:byebyejob/core/constants/app_info.dart';
import 'package:byebyejob/features/paywall/screens/paywall_screen.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:byebyejob/providers/entitlement_provider.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_box.dart';

/// The paywall, which is also the in-app purchase review screenshot both
/// consoles ask for.
///
/// The rule this file exists to hold: **every price the user sees comes from
/// `ProductDetails` and nowhere else**. A literal "£4.99" in a string ships to
/// every storefront in the world unchanged, quotes an amount and a currency
/// most users will never be charged, and is a documented Play rejection. The
/// honest answer when the store has not replied is a button that says "Unlock
/// Pro" and no number at all.
class _FakeStore extends PurchaseService {
  _FakeStore({this.price});

  final _controller = StreamController<PurchaseResult>.broadcast();

  /// What the storefront said, or null if it has not answered.
  final String? price;

  StartPurchaseResult buyResult =
      const StartPurchaseResult(PurchaseStart.started);
  PurchaseResult restoreResult = const PurchaseResult(
    PurchaseOutcome.nothingToRestore,
    'No previous purchase was found on this account.',
  );
  int buyCalls = 0;

  @override
  Stream<PurchaseResult> get results => _controller.stream;

  @override
  bool get storeAvailable => true;

  @override
  String? get displayPrice => price;

  @override
  Future<void> init() async {}

  @override
  Future<StartPurchaseResult> buy() async {
    buyCalls++;
    return buyResult;
  }

  @override
  Future<PurchaseResult> restore() async => restoreResult;

  void emit(PurchaseResult result) => _controller.add(result);

  @override
  Future<void> dispose() async => _controller.close();
}

/// Anything that looks like money: a currency symbol, or a bare decimal
/// amount. Deliberately broad — a false positive is a one-line fix, a missed
/// hardcoded price is a store rejection.
final _looksLikeMoney = RegExp(r'[£$€¥]|\d+[.,]\d{2}');

void main() {
  late MemoryBox box;
  late _FakeStore store;

  setUp(() {
    box = MemoryBox();
    store = _FakeStore();
  });

  tearDown(() async => store.dispose());

  Future<void> pump(WidgetTester tester, {bool pro = false}) async {
    // The paywall is a ListView, so anything below the viewport is never built
    // and `find.text` cannot see it. A surface tall enough for the whole
    // screen keeps these tests about what the paywall says rather than about
    // where the fold happens to fall.
    //
    // Wide, too: flutter_test renders every glyph one em wide, so text
    // measures roughly twice its real width. A phone-width surface would
    // report overflows that no real device has.
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    if (pro) box.put('pro_unlocked', 'true');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsBoxProvider.overrideWithValue(box),
          purchaseServiceProvider.overrideWithValue(store),
        ],
        child: const MaterialApp(home: PaywallScreen()),
      ),
    );
    await tester.pump();
  }

  /// Every string currently rendered anywhere on screen.
  List<String> visibleText(WidgetTester tester) => tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
      .toList();

  group('the price comes from the store, or not at all', () {
    testWidgets('a store that has not answered shows no figure anywhere',
        (tester) async {
      store = _FakeStore(price: null);
      await pump(tester);

      expect(find.text('Unlock Pro'), findsOneWidget);

      final offenders = visibleText(tester)
          .where((s) => _looksLikeMoney.hasMatch(s))
          .toList();
      expect(offenders, isEmpty,
          reason: 'the store has not given a price, so nothing on this screen '
              'may quote one. Found: $offenders');
    });

    testWidgets("the store's own localised string is shown verbatim",
        (tester) async {
      store = _FakeStore(price: '£4.99');
      await pump(tester);

      expect(find.text('Unlock Pro — £4.99'), findsOneWidget);
    });

    testWidgets('a non-sterling storefront is quoted in its own currency',
        (tester) async {
      // The whole reason the price is not a literal. A US buyer must see
      // dollars, and nothing on the screen may contradict that.
      store = _FakeStore(price: r'$5.99');
      await pump(tester);

      expect(find.text(r'Unlock Pro — $5.99'), findsOneWidget);
      expect(
        visibleText(tester).where((s) => s.contains('£')),
        isEmpty,
        reason: 'a pound sign on a US storefront is the exact defect this '
            'screen was written to avoid',
      );
    });

    testWidgets('no static copy on the screen carries a price', (tester) async {
      // Separate from the button test: the hero, the reassurance card and the
      // small print all ship in one English string to every storefront.
      store = _FakeStore(price: '£4.99');
      await pump(tester);

      final withoutTheButton = visibleText(tester)
          .where((s) => !s.startsWith('Unlock Pro'))
          .where((s) => _looksLikeMoney.hasMatch(s))
          .toList();
      expect(withoutTheButton, isEmpty,
          reason: 'only the store-supplied button label may name a price. '
              'Found: $withoutTheButton');
    });
  });

  group('what the offer says', () {
    testWidgets('it is a one-time purchase, stated plainly', (tester) async {
      await pump(tester);

      // Apple 3.1.2 and Play both care that a non-consumable is not sold as
      // something recurring. The screen says so three times over, and the
      // small print names the store that bills it.
      expect(find.text('One payment. No subscription.'), findsOneWidget);
      expect(find.textContaining('nothing to cancel'), findsOneWidget);
      expect(find.textContaining('one-time purchase billed through'),
          findsOneWidget);
      expect(find.textContaining('no subscription to cancel'), findsOneWidget);
    });

    testWidgets('the calculator is shown as free, not as a Pro feature',
        (tester) async {
      // If this ever flips, the app is charging people who have just lost
      // their job for the reason they downloaded it.
      await pump(tester);

      expect(find.text('Redundancy and severance calculator'), findsOneWidget);
      expect(find.text('Tax and National Insurance breakdown'), findsOneWidget);
      expect(find.text('Eligibility and red-flag checks'), findsOneWidget);
    });

    testWidgets('the four Pro features are listed', (tester) async {
      await pump(tester);

      for (final feature in const [
        'Export your calculation as a PDF',
        'Letter and email templates',
        'Compare an offer against statutory',
        'Plain-English clause explainer',
      ]) {
        expect(find.text(feature), findsOneWidget);
      }
    });

    testWidgets('the free and Pro columns are both labelled', (tester) async {
      // Two unlabelled columns of ticks say nothing about what the money buys,
      // and this screen doubles as the IAP review screenshot.
      await pump(tester);

      expect(find.text('Free'), findsOneWidget);
      expect(find.text('Pro'), findsOneWidget);
    });

    testWidgets('there is a privacy policy link, for Apple 5.1.1(i)',
        (tester) async {
      await pump(tester);

      expect(find.text('Privacy Policy'), findsOneWidget);
    });

    testWidgets('no countdown, no struck-through price, nothing pre-ticked',
        (tester) async {
      await pump(tester);

      expect(find.byType(Checkbox), findsNothing);
      expect(find.byType(Switch), findsNothing);
      final struckThrough = tester.widgetList<Text>(find.byType(Text)).where(
          (t) => t.style?.decoration == TextDecoration.lineThrough);
      expect(struckThrough, isEmpty,
          reason: 'a "was" price is a dark pattern and this app does not use '
              'them');
    });
  });

  group('buying', () {
    testWidgets('the button starts a purchase', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Unlock Pro'));
      await tester.pump();

      expect(store.buyCalls, 1);
    });

    testWidgets('while the sheet is up the button shows a spinner and is dead',
        (tester) async {
      await pump(tester);
      await tester.tap(find.text('Unlock Pro'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull,
          reason: 'a second tap would put a second payment sheet up');
    });

    testWidgets('the store granting the purchase flips the screen to owned',
        (tester) async {
      await pump(tester);
      await tester.tap(find.text('Unlock Pro'));
      await tester.pump();

      store.emit(const PurchaseResult(PurchaseOutcome.granted));
      await tester.pump();

      expect(find.text('Pro is active'), findsOneWidget);
      expect(find.textContaining('Unlock Pro'), findsNothing);
      expect(box.get('pro_unlocked'), 'true',
          reason: 'the unlock has to survive the next launch without asking '
              'the store again');
    });

    testWidgets('a declined purchase is reported in a snackbar', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Unlock Pro'));
      await tester.pump();

      store.emit(const PurchaseResult(
        PurchaseOutcome.failed,
        'The purchase did not go through. You have not been charged.',
      ));
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('not been charged'), findsOneWidget);
      // And the button comes back, rather than leaving a dead screen.
      expect(find.text('Unlock Pro'), findsOneWidget);
    });

    testWidgets('backing out of the sheet is silent', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Unlock Pro'));
      await tester.pump();

      store.emit(const PurchaseResult(PurchaseOutcome.cancelled));
      await tester.pump();
      await tester.pump();

      expect(find.byType(SnackBar), findsNothing,
          reason: 'changing your mind is not an error to apologise for');
      expect(find.text('Unlock Pro'), findsOneWidget);
    });

    testWidgets('an unreachable store explains itself and names that store',
        (tester) async {
      store = _FakeStore()
        ..buyResult = const StartPurchaseResult(
          PurchaseStart.failed,
          'Google Play is not reachable right now. Please try again later.',
        );
      await pump(tester);

      await tester.tap(find.text('Unlock Pro'));
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('not reachable'), findsOneWidget);
    });
  });

  group('restoring', () {
    testWidgets('restore is reachable without hitting a lock first',
        (tester) async {
      // Both stores require a restore path for a non-consumable, and it has to
      // be findable by someone who has already paid on another device.
      await pump(tester);

      expect(find.text('Restore purchase'), findsOneWidget);
    });

    testWidgets('nothing to restore says so', (tester) async {
      await pump(tester);

      await tester.tap(find.text('Restore purchase'));
      await tester.pump();
      await tester.pump();

      expect(find.textContaining('No previous purchase'), findsOneWidget);
    });

    testWidgets('a successful restore unlocks and confirms', (tester) async {
      store = _FakeStore()
        ..restoreResult = const PurchaseResult(PurchaseOutcome.granted);
      await pump(tester);

      await tester.tap(find.text('Restore purchase'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Pro is active'), findsOneWidget);
      expect(find.textContaining('has been restored'), findsOneWidget);
      expect(box.get('pro_unlocked'), 'true');
    });
  });

  group('already owned', () {
    testWidgets('shows a thank-you rather than the offer again', (tester) async {
      await pump(tester, pro: true);

      expect(find.text('Pro is active'), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing,
          reason: 'nobody should be able to buy this twice');
      expect(find.text('Restore purchase'), findsNothing);
    });

    testWidgets('the privacy link stays, since it is required either way',
        (tester) async {
      await pump(tester, pro: true);

      expect(find.text('Privacy Policy'), findsOneWidget);
    });

    testWidgets('it names what was unlocked', (tester) async {
      await pump(tester, pro: true);

      expect(find.textContaining('PDF export'), findsOneWidget);
    });
  });

  group('the screen identifies itself', () {
    testWidgets('the title is the product name the stores were given',
        (tester) async {
      await pump(tester);

      expect(find.text(AppInfo.proDisplayName), findsOneWidget);
    });

    testWidgets('it can be closed', (tester) async {
      // It is pushed over the app, not a route the user is trapped on.
      await pump(tester);

      expect(find.byIcon(Icons.close), findsOneWidget);
    });
  });
}
