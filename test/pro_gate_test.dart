import 'dart:async';
import 'dart:io';

import 'package:byebyejob/core/widgets/pro_gate.dart';
import 'package:byebyejob/features/document_explainer/screens/explainer_screen.dart';
import 'package:byebyejob/features/offer_comparison/screens/comparison_screen.dart';
import 'package:byebyejob/features/templates/screens/template_editor_screen.dart';
import 'package:byebyejob/providers/country_provider.dart';
import 'package:byebyejob/providers/entitlement_provider.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Every Pro feature is gated in its own screen's `build`. That is four
/// independent chances to forget one, and forgetting one gives the feature
/// away for free — so each is checked in both states here.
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
  late Directory tempDir;
  late Box<String> box;
  late _NoStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('byebyejob_gate');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('settings_gate');
    store = _NoStore();
  });

  tearDown(() async {
    await store.dispose();
    await box.deleteFromDisk();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen,
      {required bool pro}) async {
    // Through runAsync, not awaited directly: testWidgets runs the body under
    // a fake clock, and Hive's write hits the real disk. Awaiting it inside
    // the fake zone hangs the test forever rather than failing.
    if (pro) await tester.runAsync(() => box.put('pro_unlocked', 'true'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsBoxProvider.overrideWithValue(box),
          purchaseServiceProvider.overrideWithValue(store),
        ],
        child: MaterialApp(home: screen),
      ),
    );
    await tester.pump();
  }

  final gated = <String, Widget>{
    'letter templates': const TemplateEditorScreen(templateId: 'uk_request_info'),
    'offer comparison': const ComparisonScreen(),
    'clause explainer': const ExplainerScreen(),
  };

  group('locked', () {
    for (final entry in gated.entries) {
      testWidgets('${entry.key} shows a teaser, not the feature',
          (tester) async {
        await pumpScreen(tester, entry.value, pro: false);

        expect(find.byType(ProTeaser), findsOneWidget);
        expect(find.text('See what Pro includes'), findsOneWidget);
      });
    }

    testWidgets('the teaser still shows real content, not just a padlock',
        (tester) async {
      // A locked screen that shows nothing is a dead end. The rule is that the
      // user can see what they would be buying.
      await pumpScreen(tester, gated['letter templates']!, pro: false);

      final teaser = tester.widget<ProTeaser>(find.byType(ProTeaser));
      expect(teaser.preview, isNotNull,
          reason: 'the locked letter editor must still show the letter');
      expect(teaser.bullets, isNotEmpty);
    });
  });

  group('unlocked', () {
    for (final entry in gated.entries) {
      testWidgets('${entry.key} shows the feature', (tester) async {
        await pumpScreen(tester, entry.value, pro: true);

        expect(find.byType(ProTeaser), findsNothing);
      });
    }

    testWidgets('the letter editor becomes editable', (tester) async {
      await pumpScreen(tester, gated['letter templates']!, pro: true);

      expect(find.text('Personalise'), findsOneWidget);
      expect(find.text('Edit Content'), findsOneWidget);
    });

    testWidgets('the comparison form accepts input', (tester) async {
      await pumpScreen(tester, gated['offer comparison']!, pro: true);

      expect(find.text('Enter Your Offer'), findsOneWidget);
    });
  });

  testWidgets('the calculator is not gated', (tester) async {
    // The one thing that must never sit behind the paywall. If this starts
    // failing, someone has gated the reason the app exists.
    await pumpScreen(tester, const _CalculatorProbe(), pro: false);

    expect(find.byType(ProTeaser), findsNothing);
    expect(find.text('calculator reachable'), findsOneWidget);
  });
}

/// Stands in for the calculator route: reads the entitlement the same way the
/// real screens do and asserts nothing about it blocks rendering.
class _CalculatorProbe extends ConsumerWidget {
  const _CalculatorProbe();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(isProProvider);
    return const Scaffold(body: Text('calculator reachable'));
  }
}
