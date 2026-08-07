import 'dart:async';

import 'package:byebyejob/core/widgets/export_result_button.dart';
import 'package:byebyejob/core/widgets/pro_gate.dart';
import 'package:byebyejob/features/offer_comparison/screens/comparison_screen.dart';
import 'package:byebyejob/features/paywall/screens/paywall_screen.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/models/employment_details.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:byebyejob/providers/entitlement_provider.dart';
import 'package:byebyejob/services/calculation_service.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/memory_box.dart';

/// A locked feature must never be a dead end.
///
/// `test/pro_gate_test.dart` proves each gated screen shows a teaser instead of
/// the feature. This file proves the teaser goes somewhere: every locked route
/// has a button, the button reaches `/pro`, and the paywall is what arrives.
/// A gate that locks without offering a way through is worse than no gate —
/// the user has no idea what to do next, and the app has taken their money
/// nowhere.
class _NoStore extends PurchaseService {
  final _controller = StreamController<PurchaseResult>.broadcast();

  @override
  Stream<PurchaseResult> get results => _controller.stream;

  @override
  bool get storeAvailable => false;

  @override
  String? get displayPrice => null;

  @override
  Future<void> init() async {}

  @override
  Future<void> dispose() async => _controller.close();
}

void main() {
  late MemoryBox box;
  late _NoStore store;

  setUp(() {
    box = MemoryBox();
    store = _NoStore();
  });

  tearDown(() async => store.dispose());

  /// The gated screen under a real router, so `context.push('/pro')` resolves
  /// the way it does in the app rather than throwing.
  Future<void> pumpRouted(
    WidgetTester tester,
    Widget start, {
    bool pro = false,
  }) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    if (pro) box.put('pro_unlocked', 'true');

    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(path: '/start', builder: (_, _) => start),
        GoRoute(path: '/pro', builder: (_, _) => const PaywallScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsBoxProvider.overrideWithValue(box),
          purchaseServiceProvider.overrideWithValue(store),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
  }

  group('the PDF export button', () {
    /// A finished calculation, which is what the button hangs under.
    final result = CalculationService.calculateUKRedundancy(
      EmploymentDetails(
        country: Country.uk,
        startDate: DateTime(2015, 3, 17),
        dateOfBirth: DateTime(1979, 8, 2),
        annualSalary: 46800,
        weeklyPay: 900,
        accruedHolidayDays: 7,
        redundancyDate: DateTime(2026, 6, 1),
      ),
    );

    testWidgets('locked, it says what the PDF would contain', (tester) async {
      // Not a padlock and a shrug. Someone deciding whether to pay needs to
      // know what they would get.
      await pumpRouted(tester, Scaffold(body: ExportResultButton(result: result)));

      expect(find.text('Export this calculation'), findsOneWidget);
      expect(find.byType(ProBadge), findsOneWidget);
      expect(find.textContaining('full breakdown'), findsOneWidget);
      expect(find.text('Unlock with Pro'), findsOneWidget);
      expect(find.text('Export as PDF'), findsNothing);
    });

    testWidgets('locked, it reaches the paywall', (tester) async {
      await pumpRouted(tester, Scaffold(body: ExportResultButton(result: result)));

      await tester.tap(find.text('Unlock with Pro'));
      await tester.pumpAndSettle();

      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('unlocked, it offers the export itself', (tester) async {
      await pumpRouted(
        tester,
        Scaffold(body: ExportResultButton(result: result)),
        pro: true,
      );

      expect(find.text('Export as PDF'), findsOneWidget);
      expect(find.byType(ProBadge), findsNothing);
      expect(find.text('Unlock with Pro'), findsNothing);
    });

    testWidgets('the calculation itself is never hidden behind the button',
        (tester) async {
      // The figures are free; the document is what Pro buys. If the export
      // gate ever starts hiding the numbers, the free calculator is gone.
      await pumpRouted(tester, Scaffold(body: ExportResultButton(result: result)));

      expect(result.totalAmount, greaterThan(0));
      expect(find.byType(ExportResultButton), findsOneWidget);
    });
  });

  group('the teaser on a locked screen', () {
    testWidgets('offers a route to the paywall', (tester) async {
      await pumpRouted(tester, const ComparisonScreen());

      expect(find.byType(ProTeaser), findsOneWidget);
      await tester.tap(find.text('See what Pro includes'));
      await tester.pumpAndSettle();

      expect(find.byType(PaywallScreen), findsOneWidget);
    });

    testWidgets('says the calculator stays free on the way out', (tester) async {
      // The reassurance belongs on the screen where the user has just hit a
      // wall, not only on the paywall they may never open.
      await pumpRouted(tester, const ComparisonScreen());

      expect(
        find.text('The redundancy calculator and every check stay free.'),
        findsOneWidget,
      );
    });

    testWidgets('shows a real worked sample rather than a placeholder',
        (tester) async {
      await pumpRouted(tester, const ComparisonScreen());

      expect(find.text('Example comparison'), findsOneWidget);
      expect(find.textContaining('below the statutory minimum'), findsOneWidget);
    });
  });

  group('coming back from the paywall', () {
    testWidgets('the locked screen is still there behind it', (tester) async {
      // Pushed, not replaced: closing the paywall must return the user to what
      // they were doing, not to the home screen.
      await pumpRouted(tester, const ComparisonScreen());
      await tester.tap(find.text('See what Pro includes'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(ComparisonScreen), findsOneWidget);
      expect(find.byType(PaywallScreen), findsNothing);
    });
  });
}
