import 'dart:async';
import 'dart:io';

import 'package:byebyejob/providers/entitlement_provider.dart';
import 'package:byebyejob/services/grandfather_service.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'support/fake_receipt.dart';

/// [EntitlementNotifier] against the paid→free grandfather path.
///
/// The store half of the state machine is covered by
/// `test/entitlement_provider_test.dart`; this file is only about the customer
/// who bought ByeByeJob for £3.99 in January 2026 and must not lose the letter
/// templates, the offer comparison or the clause explainer when the app goes
/// free (Apple 3.1.1 / 3.1.2(a), audit finding C-1).
class _SilentStore extends PurchaseService {
  final _controller = StreamController<PurchaseResult>.broadcast();
  int restoreCalls = 0;

  PurchaseResult restoreResult = const PurchaseResult(
    PurchaseOutcome.nothingToRestore,
    'No previous purchase was found on this account.',
  );

  @override
  Stream<PurchaseResult> get results => _controller.stream;

  @override
  bool get storeAvailable => true;

  @override
  String? get displayPrice => '£4.99';

  @override
  Future<void> init() async {}

  @override
  Future<PurchaseResult> restore() async {
    restoreCalls++;
    return restoreResult;
  }

  @override
  Future<void> dispose() async => _controller.close();
}

class _FakeReceiptReader implements AppReceiptReader {
  _FakeReceiptReader(this.receipt);
  _FakeReceiptReader.throwing() : receipt = null, _throws = true;

  final String? receipt;
  bool _throws = false;
  int reads = 0;

  @override
  Future<String?> readBase64Receipt() async {
    reads++;
    if (_throws) throw Exception('no receipt on this device');
    return receipt;
  }
}

void main() {
  late Directory tempDir;
  late Box<String> box;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('byebyejob_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('settings_test');
  });

  tearDown(() async {
    await box.deleteFromDisk();
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  EntitlementNotifier build(
    _SilentStore store,
    _FakeReceiptReader reader, {
    bool isIOS = true,
  }) {
    return EntitlementNotifier(
      box,
      service: store,
      grandfather: GrandfatherService(receiptReader: reader, isIOS: isIOS),
    );
  }

  test('a build 4 buyer is granted Pro silently on launch', () async {
    final store = _SilentStore();
    final notifier = build(store, _FakeReceiptReader(
      FakeReceipt.base64Receipt('4'),
    ));

    await notifier.init();

    expect(notifier.state.isPro, isTrue);
    expect(notifier.state.isBusy, isFalse,
        reason: 'a silent check must never put the paywall on a spinner');
    expect(notifier.state.errorMessage, isNull);
    notifier.dispose();
  });

  test('the grant is persisted and tagged as a grandfather, not a purchase',
      () async {
    final notifier = build(
      _SilentStore(),
      _FakeReceiptReader(FakeReceipt.base64Receipt('4')),
    );

    await notifier.init();

    expect(box.get('pro_unlocked'), 'true');
    expect(box.get('pro_source'), proSourceGrandfatheredPaidV1);
    expect(box.get('pro_source'), isNot(proSourcePurchase));
    notifier.dispose();
  });

  test('a purchase is tagged as a purchase', () async {
    final store = _SilentStore();
    final notifier = build(store, _FakeReceiptReader(
      FakeReceipt.base64Receipt('5'),
    ));
    await notifier.init();

    store._controller.add(const PurchaseResult(PurchaseOutcome.granted));
    await pumpEventQueue();

    expect(box.get('pro_source'), proSourcePurchase);
    notifier.dispose();
  });

  test('the receipt is read once, then never again', () async {
    final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));

    final first = build(_SilentStore(), reader);
    await first.init();
    first.dispose();

    // Second launch: Pro is already cached, so there is nothing to ask about.
    final second = build(_SilentStore(), reader);
    await second.init();

    expect(second.state.isPro, isTrue);
    expect(reader.reads, 1);
    second.dispose();
  });

  test('a free user is checked once and then left alone', () async {
    final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('5'));

    final first = build(_SilentStore(), reader);
    await first.init();
    first.dispose();

    final second = build(_SilentStore(), reader);
    await second.init();

    expect(second.state.isPro, isFalse);
    expect(reader.reads, 1, reason: 'a settled "no" is cached');
    expect(box.get('grandfather_checked'), 'true');
    second.dispose();
  });

  test('an unreadable receipt leaves the question open for the next launch',
      () async {
    // The opposite failure — caching "no" on a receipt that simply was not
    // there yet — would strand the one buyer this exists for permanently.
    final failing = _FakeReceiptReader.throwing();
    final first = build(_SilentStore(), failing);
    await first.init();

    expect(first.state.isPro, isFalse);
    expect(box.get('grandfather_checked'), isNull);
    first.dispose();

    final working = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));
    final second = build(_SilentStore(), working);
    await second.init();

    expect(second.state.isPro, isTrue);
    expect(working.reads, 1);
    second.dispose();
  });

  test('a malformed receipt grants nothing and does not crash launch',
      () async {
    final notifier = build(
      _SilentStore(),
      _FakeReceiptReader(FakeReceipt.base64Garbage()),
    );

    await notifier.init();

    expect(notifier.state.isPro, isFalse);
    expect(notifier.state.errorMessage, isNull);
    expect(box.get('pro_unlocked'), isNull);
    notifier.dispose();
  });

  test('on Android nothing is read and nothing is granted', () async {
    final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));
    final notifier = build(_SilentStore(), reader, isIOS: false);

    await notifier.init();

    expect(notifier.state.isPro, isFalse);
    expect(reader.reads, 0);
    // And it writes nothing. Every widget test in this suite builds this
    // provider, and a storage write on that path hung `pro_gate_test.dart`
    // outright: a real Hive write started under the fake clock never
    // finalises. There is also nothing worth remembering — the answer is a
    // platform check.
    expect(box.get('grandfather_checked'), isNull);
    expect(box.isEmpty, isTrue);
    notifier.dispose();
  });

  test('an existing purchase is never overwritten by the receipt check',
      () async {
    await box.put('pro_unlocked', 'true');
    await box.put('pro_source', proSourcePurchase);
    final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));

    final notifier = build(_SilentStore(), reader);
    await notifier.init();

    expect(notifier.state.isPro, isTrue);
    expect(box.get('pro_source'), proSourcePurchase);
    expect(reader.reads, 0, reason: 'already Pro — there is nothing to ask');
    notifier.dispose();
  });

  group('Restore', () {
    test('rescues the buyer when the silent check has already failed',
        () async {
      // Restore is the manual fallback. StoreKit finds no *in-app purchase* to
      // restore for a v1.0 buyer — there never was one — so without this the
      // button would tell them there was nothing on their account.
      final failing = _FakeReceiptReader.throwing();
      final notifier = build(_SilentStore(), failing);
      await notifier.init();
      expect(notifier.state.isPro, isFalse);
      notifier.dispose();

      final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));
      final store = _SilentStore();
      final restored = build(store, reader);
      await restored.init();

      final message = await restored.restore();

      expect(message, isNull, reason: 'null means it worked');
      expect(restored.state.isPro, isTrue);
      expect(box.get('pro_source'), proSourceGrandfatheredPaidV1);
      expect(store.restoreCalls, 1,
          reason: 'the store refresh still runs first');
      restored.dispose();
    });

    test('re-asks even after a cached "not eligible"', () async {
      // A user who taps Restore has explicitly asked. Honouring a cached no
      // here would make the button a placebo.
      await box.put('grandfather_checked', 'true');
      final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));
      final notifier = build(_SilentStore(), reader);
      await notifier.init();
      expect(reader.reads, 0, reason: 'launch honoured the cache');

      final message = await notifier.restore();

      expect(reader.reads, 1);
      expect(message, isNull);
      expect(notifier.state.isPro, isTrue);
      notifier.dispose();
    });

    test('still reports nothing to restore for someone who never bought',
        () async {
      final notifier = build(
        _SilentStore(),
        _FakeReceiptReader(FakeReceipt.base64Receipt('5')),
      );
      await notifier.init();

      final message = await notifier.restore();

      expect(message, contains('No previous purchase'));
      expect(notifier.state.isPro, isFalse);
      expect(notifier.state.isBusy, isFalse,
          reason: 'the button has to come back');
      notifier.dispose();
    });
  });
}
