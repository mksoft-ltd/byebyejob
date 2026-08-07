import 'dart:async';

import 'package:byebyejob/core/constants/statutory_rates.dart';
import 'package:byebyejob/core/widgets/country_selector.dart';
import 'package:byebyejob/core/widgets/pro_gate.dart';
import 'package:byebyejob/features/calculator/screens/calculator_screen.dart';
import 'package:byebyejob/features/calculator/widgets/uk_calculator_form.dart';
import 'package:byebyejob/features/calculator/widgets/us_calculator_form.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:byebyejob/providers/entitlement_provider.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_box.dart';

/// The free calculator, end to end through the widget tree.
///
/// The engine arithmetic is pinned in `calculation_service_uk_test.dart` and
/// its US twin. This file is about the wiring in between: that typing a salary
/// reaches the engine, that the answer is rendered, that the country toggle
/// swaps the form, and that none of it asks for money.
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

  Future<void> pump(WidgetTester tester) async {
    // Tall, so the results section below the form is actually built; wide,
    // because flutter_test draws every glyph one em across and a phone-width
    // surface would report overflows a real device does not have.
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsBoxProvider.overrideWithValue(box),
          purchaseServiceProvider.overrideWithValue(store),
        ],
        child: const MaterialApp(home: CalculatorScreen()),
      ),
    );
    await tester.pump();
  }

  /// Types into the field carrying [label] and lets the form react.
  Future<void> enter(WidgetTester tester, String label, String value) async {
    await tester.enterText(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(TextFormField),
      ).first,
      value,
    );
    await tester.pump();
  }

  group('the form the user lands on', () {
    testWidgets('opens on the UK form, since that is the default country',
        (tester) async {
      await pump(tester);

      expect(find.byType(UKCalculatorForm), findsOneWidget);
      expect(find.byType(USCalculatorForm), findsNothing);
    });

    testWidgets('opens on the US form when that is what was last chosen',
        (tester) async {
      // The country is persisted, so someone who set US last week should not
      // be handed a UK form on the next launch.
      box.put('selected_country', 'us');

      await pump(tester);

      expect(find.byType(USCalculatorForm), findsOneWidget);
      expect(find.byType(UKCalculatorForm), findsNothing);
    });

    testWidgets('says which week\'s pay cap it is applying', (tester) async {
      // The figure someone would check the answer against. Silently applying
      // last year's cap is the defect the whole rates refresh was about.
      await pump(tester);

      expect(
        find.textContaining(
            StatutoryRates.ukWeeklyPayCap.toStringAsFixed(0)),
        findsWidgets,
      );
    });

    testWidgets('nothing on the calculator asks for money', (tester) async {
      // The one screen that must stay free, checked from the outside: no
      // teaser, no Pro badge, no lock, before a calculation exists.
      await pump(tester);

      expect(find.byType(ProTeaser), findsNothing);
      expect(find.byType(ProBadge), findsNothing);
      expect(find.text('Unlock with Pro'), findsNothing);
    });
  });

  group('a UK calculation', () {
    /// Fills in the minimum the form needs and presses Calculate.
    Future<void> calculate(WidgetTester tester, {String salary = '46800'}) async {
      await enter(tester, 'Annual Salary', salary);
      await tester.tap(find.text('Calculate'));
      await tester.pump();
      await tester.pump();
    }

    testWidgets('typing a salary fills the weekly pay for you', (tester) async {
      await pump(tester);

      await enter(tester, 'Annual Salary', '52000');

      final weekly = tester.widget<TextFormField>(
        find.ancestor(
          of: find.text('Weekly Pay'),
          matching: find.byType(TextFormField),
        ).first,
      );
      expect(weekly.controller?.text, '1000.00');
    });

    testWidgets('without dates it asks for them rather than guessing',
        (tester) async {
      // Service length and age decide the whole payment. Producing a number
      // from a blank form would be worse than refusing.
      await pump(tester);
      await calculate(tester);

      expect(find.text('Your Estimate'), findsNothing);
    });
  });

  group('a result that no longer matches the form', () {
    /// Sets a `_DateField` through the picker's keyboard-entry mode.
    ///
    /// The app ships no localisation delegates, so Material's default en_US
    /// mm/dd/yyyy is what the field parses.
    Future<void> pickDate(
      WidgetTester tester,
      String label,
      DateTime date,
    ) async {
      // The InkWell, not the label inside it: the label is a Text laid out by
      // InputDecorator and its centre does not hit-test to the tap target.
      await tester.tap(
        find.ancestor(of: find.text(label), matching: find.byType(InkWell)).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(of: find.byType(Dialog), matching: find.byType(TextField)).first,
        '${date.month}/${date.day}/${date.year}',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    /// A worked UK result on screen.
    Future<void> calculated(WidgetTester tester) async {
      await pump(tester);
      await pickDate(tester, 'Date of Birth', DateTime(1979, 8, 2));
      await pickDate(tester, 'Employment Start Date', DateTime(2015, 3, 17));
      await enter(tester, 'Annual Salary', '46800');
      await tester.tap(find.text('Calculate'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Your Estimated Amount'), findsOneWidget,
          reason: 'the fixture is only useful if a result really rendered');
    }

    testWidgets('editing the salary takes the stale figures off screen',
        (tester) async {
      // The defect: the results section kept rendering the previous answer
      // while the form above it said something else, with nothing to say it was
      // out of date. The Pro export button holds that same superseded
      // CalculationResult, so the PDF the user sends to HR carries figures
      // their own screen has already contradicted.
      await calculated(tester);

      await enter(tester, 'Annual Salary', '90000');

      expect(find.text('Your Estimated Amount'), findsNothing,
          reason: 'the answer on screen was computed from a salary the form no '
              'longer holds');
    });

    testWidgets('so does editing the weekly pay', (tester) async {
      await calculated(tester);

      await enter(tester, 'Weekly Pay', '600');

      expect(find.text('Your Estimated Amount'), findsNothing);
    });

    testWidgets('so does changing a date', (tester) async {
      await calculated(tester);

      await pickDate(tester, 'Date of Birth', DateTime(1990, 1, 1));

      expect(find.text('Your Estimated Amount'), findsNothing);
    });

    testWidgets('the export button goes with them', (tester) async {
      // The concrete harm: a Pro user tapping Export after an edit would get a
      // PDF of the old numbers. No result on screen, no export button.
      await calculated(tester);

      await enter(tester, 'Annual Salary', '90000');

      expect(find.textContaining('Export'), findsNothing);
    });
  });

  group('switching country', () {
    /// Taps the US segment of the selector.
    ///
    /// Scoped to the CountrySelector: the app bar carries a CountryToggle with
    /// the same "US" label, and a bare find.text would match both.
    Future<void> tapUS(WidgetTester tester) async {
      await tester.tap(find.descendant(
        of: find.byType(CountrySelector),
        matching: find.text('US'),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('the selector swaps the form', (tester) async {
      await pump(tester);
      expect(find.byType(UKCalculatorForm), findsOneWidget);

      await tapUS(tester);

      expect(find.byType(USCalculatorForm), findsOneWidget);
      expect(find.byType(UKCalculatorForm), findsNothing);
    });

    testWidgets('the choice is written through so it survives a restart',
        (tester) async {
      await pump(tester);

      await tapUS(tester);

      expect(box.get('selected_country'), 'us');
    });

    testWidgets('the US form talks about severance, not redundancy',
        (tester) async {
      // Two different legal regimes. Calling a US layoff "redundancy" is the
      // kind of thing that makes a user distrust every figure underneath it.
      box.put('selected_country', 'us');
      await pump(tester);

      expect(find.textContaining('Severance'), findsWidgets);
    });

    testWidgets('the currency follows the country', (tester) async {
      box.put('selected_country', 'us');
      await pump(tester);

      expect(Country.us.currencySymbol, r'$');
      final poundPrefixed = tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .where((f) => f.toString().contains('£'));
      expect(poundPrefixed, isEmpty,
          reason: 'a pound prefix on the US severance form would be wrong '
              'about the currency the user is paid in');
    });
  });
}
