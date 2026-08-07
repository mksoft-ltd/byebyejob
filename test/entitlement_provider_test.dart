import 'dart:async';
import 'dart:io';

import 'package:byebyejob/providers/entitlement_provider.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// A store that never talks to a store.
///
/// The real service's terminal outcomes arrive on a stream, minutes after the
/// call that started them returned. That asynchrony is where paywall bugs
/// live, so the fake reproduces it rather than returning outcomes directly.
class _FakeStore extends PurchaseService {
  _FakeStore();

  final _controller = StreamController<PurchaseResult>.broadcast();
  int buyCalls = 0;
  int restoreCalls = 0;

  /// What `buy()` reports synchronously — the sheet came up, or it did not.
  StartPurchaseResult buyResult = const StartPurchaseResult(
    PurchaseStart.started,
  );

  /// What the store eventually says about a restore.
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
  Future<StartPurchaseResult> buy() async {
    buyCalls++;
    return buyResult;
  }

  @override
  Future<PurchaseResult> restore() async {
    restoreCalls++;
    return restoreResult;
  }

  /// The store answering, some time after the sheet went up.
  void emit(PurchaseResult result) => _controller.add(result);

  @override
  Future<void> dispose() async => _controller.close();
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

  EntitlementNotifier build(_FakeStore store) =>
      EntitlementNotifier(box, service: store);

  test('starts locked when nothing has been bought', () async {
    final notifier = build(_FakeStore());
    await notifier.init();

    expect(notifier.state.isPro, isFalse);
    expect(notifier.state.price, '£4.99');
    notifier.dispose();
  });

  test('a stored flag survives a restart', () async {
    await box.put('pro_unlocked', 'true');

    final notifier = build(_FakeStore());
    await notifier.init();

    expect(notifier.state.isPro, isTrue);
    notifier.dispose();
  });

  test('buy() alone does not unlock — only the store saying so does', () async {
    // The regression this guards: treating the return of buy() as success
    // would hand out Pro the moment the payment sheet appeared, before the
    // user had paid or even decided.
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();

    await notifier.purchase();

    expect(store.buyCalls, 1);
    expect(notifier.state.isPro, isFalse,
        reason: 'the sheet is up; nobody has paid yet');
    expect(notifier.state.isBusy, isTrue);
    expect(box.get('pro_unlocked'), isNull);

    store.emit(const PurchaseResult(PurchaseOutcome.granted));
    await pumpEventQueue();

    expect(notifier.state.isPro, isTrue);
    expect(notifier.state.isBusy, isFalse);
    expect(box.get('pro_unlocked'), 'true');
    notifier.dispose();
  });

  test('backing out of the sheet gives the buttons back without an error',
      () async {
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();
    await notifier.purchase();

    store.emit(const PurchaseResult(PurchaseOutcome.cancelled));
    await pumpEventQueue();

    expect(notifier.state.isBusy, isFalse,
        reason: 'a cancelled purchase must not leave the paywall spinning');
    expect(notifier.state.isPro, isFalse);
    expect(notifier.state.errorMessage, isNull,
        reason: 'changing your mind is not an error to apologise for');
    notifier.dispose();
  });

  test('a declined card surfaces a message and stops the spinner', () async {
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();
    await notifier.purchase();

    store.emit(const PurchaseResult(
      PurchaseOutcome.failed,
      'The purchase did not go through. You have not been charged.',
    ));
    await pumpEventQueue();

    expect(notifier.state.isBusy, isFalse);
    expect(notifier.state.isPro, isFalse);
    expect(notifier.state.errorMessage, contains('not been charged'));

    notifier.acknowledgeError();
    expect(notifier.state.errorMessage, isNull);
    notifier.dispose();
  });

  test('a store error with nothing in flight stays quiet', () async {
    // Nobody tapped anything. Interrupting the user to report a store problem
    // they did not cause is noise.
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();

    store.emit(const PurchaseResult(PurchaseOutcome.failed, 'boom'));
    await pumpEventQueue();

    expect(notifier.state.errorMessage, isNull);
    expect(notifier.state.isBusy, isFalse);
    notifier.dispose();
  });

  test('a failed purchase to start reports why without going busy', () async {
    final store = _FakeStore()
      ..buyResult = const StartPurchaseResult(
        PurchaseStart.failed,
        'Google Play is not reachable right now. Please try again later.',
      );
    final notifier = build(store);
    await notifier.init();

    await notifier.purchase();

    expect(notifier.state.isBusy, isFalse);
    expect(notifier.state.errorMessage, contains('not reachable'));
    notifier.dispose();
  });

  test('restore grants Pro and persists it', () async {
    final store = _FakeStore()
      ..restoreResult = const PurchaseResult(PurchaseOutcome.granted);
    final notifier = build(store);
    await notifier.init();

    final message = await notifier.restore();

    expect(message, isNull, reason: 'null means it worked');
    expect(notifier.state.isPro, isTrue);
    expect(box.get('pro_unlocked'), 'true');
    notifier.dispose();
  });

  test('restore with nothing to restore says so and clears busy', () async {
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();

    final message = await notifier.restore();

    expect(message, contains('No previous purchase'));
    expect(notifier.state.isPro, isFalse);
    expect(notifier.state.isBusy, isFalse);
    notifier.dispose();
  });

  test('a restore failure is reported once, not twice', () async {
    // restore() returns the outcome to its caller AND the same result crosses
    // the listener. Without the _restoring guard the user gets the message
    // twice: once as a snackbar from the button, once from the error banner.
    final store = _FakeStore()
      ..restoreResult = const PurchaseResult(
        PurchaseOutcome.failed,
        'Could not reach the store to restore your purchase.',
      );
    final notifier = build(store);
    await notifier.init();

    final message = await notifier.restore();
    await pumpEventQueue();

    expect(message, contains('Could not reach the store'));
    expect(notifier.state.errorMessage, isNull,
        reason: 'the caller already has the message to show');
    notifier.dispose();
  });

  test('a pending purchase says so instead of spinning silently', () async {
    // Play parks slow payment methods — cash at a kiosk, some carrier billing —
    // in PENDING, sometimes for days. Before this the paywall showed a bare
    // spinner with the buy and restore buttons both disabled, so the screen was
    // a dead end whose only honest reading was that the app had hung after
    // taking the money.
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();
    await notifier.purchase();

    store.emit(const PurchaseResult(PurchaseOutcome.pending));
    await pumpEventQueue();

    expect(notifier.state.isPending, isTrue);
    expect(notifier.state.isBusy, isTrue,
        reason: 'something really is still in flight');
    expect(notifier.state.isPro, isFalse,
        reason: 'pending is not paid — granting here would be giving Pro away');
    expect(box.get('pro_unlocked'), isNull);
    notifier.dispose();
  });

  test('a pending purchase that later clears unlocks and stops pending',
      () async {
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();
    await notifier.purchase();

    store.emit(const PurchaseResult(PurchaseOutcome.pending));
    await pumpEventQueue();
    store.emit(const PurchaseResult(PurchaseOutcome.granted));
    await pumpEventQueue();

    expect(notifier.state.isPro, isTrue);
    expect(notifier.state.isPending, isFalse);
    expect(notifier.state.isBusy, isFalse);
    notifier.dispose();
  });

  test('a pending purchase the user then abandons clears pending', () async {
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();
    await notifier.purchase();

    store.emit(const PurchaseResult(PurchaseOutcome.pending));
    await pumpEventQueue();
    store.emit(const PurchaseResult(PurchaseOutcome.cancelled));
    await pumpEventQueue();

    expect(notifier.state.isPending, isFalse);
    expect(notifier.state.isBusy, isFalse);
    notifier.dispose();
  });

  test('purchasing while already Pro is a no-op', () async {
    await box.put('pro_unlocked', 'true');
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();

    await notifier.purchase();

    expect(store.buyCalls, 0);
    notifier.dispose();
  });

  test('a second purchase tap while one is in flight is ignored', () async {
    final store = _FakeStore();
    final notifier = build(store);
    await notifier.init();

    await notifier.purchase();
    await notifier.purchase();

    expect(store.buyCalls, 1);
    notifier.dispose();
  });
}
