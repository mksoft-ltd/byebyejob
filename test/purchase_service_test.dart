import 'dart:async';

import 'package:byebyejob/core/constants/app_info.dart';
import 'package:byebyejob/services/purchase_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:mocktail/mocktail.dart';

/// [PurchaseService] against a mocked `in_app_purchase` plugin.
///
/// `test/entitlement_provider_test.dart` fakes this service wholesale to test
/// the state machine above it. This file is the layer below: the translation
/// from the plugin's `PurchaseDetails` stream into the app's own outcomes, and
/// the failure paths where the store is missing, silent or angry.
///
/// The part that matters commercially is [_completes]: a purchase that is
/// never completed is refunded by both stores after a few days, so the user
/// pays, gets Pro, and then loses it. Every terminal status has to be finished,
/// including ones for products this app does not sell.
class _MockIap extends Mock implements InAppPurchase {}

PurchaseDetails _purchase(
  PurchaseStatus status, {
  String productId = AppInfo.proProductId,
  bool pendingCompletePurchase = true,
  IAPError? error,
}) {
  return PurchaseDetails(
    productID: productId,
    purchaseID: 'txn-1',
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: '',
      source: 'test',
    ),
    transactionDate: '0',
    status: status,
  )
    ..pendingCompletePurchase = pendingCompletePurchase
    ..error = error;
}

ProductDetails _product({String price = '£4.99'}) => ProductDetails(
      id: AppInfo.proProductId,
      title: 'ByeByeJob Pro',
      description: 'One-time unlock',
      price: price,
      rawPrice: 4.99,
      currencyCode: 'GBP',
      currencySymbol: '£',
    );

void main() {
  setUpAll(() {
    registerFallbackValue(
      PurchaseParam(productDetails: _product()),
    );
    registerFallbackValue(_purchase(PurchaseStatus.purchased));
  });

  late _MockIap iap;
  late StreamController<List<PurchaseDetails>> stream;
  late PurchaseService service;

  setUp(() {
    iap = _MockIap();
    stream = StreamController<List<PurchaseDetails>>.broadcast();
    when(() => iap.purchaseStream).thenAnswer((_) => stream.stream);
    when(() => iap.isAvailable()).thenAnswer((_) async => true);
    when(() => iap.queryProductDetails(any())).thenAnswer(
      (_) async => ProductDetailsResponse(
        productDetails: [_product()],
        notFoundIDs: const [],
      ),
    );
    when(() => iap.buyNonConsumable(purchaseParam: any(named: 'purchaseParam')))
        .thenAnswer((_) async => true);
    when(() => iap.restorePurchases()).thenAnswer((_) async {});
    when(() => iap.completePurchase(any())).thenAnswer((_) async {});
    service = PurchaseService(iap: iap);
  });

  tearDown(() async {
    await service.dispose();
    await stream.close();
  });

  group('init', () {
    test('picks up the product and its store-formatted price', () async {
      await service.init();

      expect(service.storeAvailable, isTrue);
      expect(service.product?.id, AppInfo.proProductId);
      expect(service.displayPrice, '£4.99');
    });

    test('queries for exactly the product id the stores were told about',
        () async {
      await service.init();

      final captured = verify(() => iap.queryProductDetails(captureAny()))
          .captured
          .single as Set<String>;
      expect(captured, {AppInfo.proProductId});
    });

    test('an unavailable store leaves the app running with Pro unbuyable',
        () async {
      when(() => iap.isAvailable()).thenAnswer((_) async => false);

      await service.init();

      expect(service.storeAvailable, isFalse);
      expect(service.displayPrice, isNull);
      verifyNever(() => iap.queryProductDetails(any()));
    });

    test('an availability check that throws is survivable', () async {
      // A device with Play Services disabled throws rather than returning
      // false. Taking the provider tree down on launch over it would make the
      // free calculator unreachable.
      when(() => iap.isAvailable()).thenThrow(Exception('no billing service'));

      await service.init();

      expect(service.storeAvailable, isFalse);
    });

    test('a product query that throws leaves the price null, not a guess',
        () async {
      when(() => iap.queryProductDetails(any()))
          .thenThrow(Exception('network'));

      await service.init();

      expect(service.product, isNull);
      expect(service.displayPrice, isNull,
          reason: 'a hardcoded fallback price would be the wrong currency for '
              'most of the world and Play rejects apps that quote one');
    });

    test('a product the console does not have leaves the price null', () async {
      // The live failure this models: the AAB ships before the IAP product is
      // created in the console, so the store answers with notFoundIDs.
      when(() => iap.queryProductDetails(any())).thenAnswer(
        (_) async => ProductDetailsResponse(
          productDetails: const [],
          notFoundIDs: [AppInfo.proProductId],
        ),
      );

      await service.init();

      expect(service.storeAvailable, isTrue);
      expect(service.displayPrice, isNull);
    });

    test('init twice does not stack a second stream listener', () async {
      await service.init();
      await service.init();

      final results = <PurchaseResult>[];
      service.results.listen(results.add);
      stream.add([_purchase(PurchaseStatus.purchased)]);
      await pumpEventQueue();

      expect(results, hasLength(1),
          reason: 'a duplicated subscription would grant, and complete, twice');
    });
  });

  group('the store answering on the purchase stream', () {
    late List<PurchaseResult> results;

    setUp(() async {
      await service.init();
      results = <PurchaseResult>[];
      service.results.listen(results.add);
    });

    test('purchased becomes granted', () async {
      stream.add([_purchase(PurchaseStatus.purchased)]);
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.granted);
    });

    test('restored becomes granted', () async {
      // Same outcome as a fresh purchase on purpose: the app has no notion of
      // "owned but not paid for now".
      stream.add([_purchase(PurchaseStatus.restored)]);
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.granted);
    });

    test('pending stays pending and does not grant', () async {
      // Play's slow payment methods sit here for hours. Granting on pending
      // would give Pro away to a payment that may never clear.
      stream.add([_purchase(PurchaseStatus.pending)]);
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.pending);
    });

    test('canceled becomes cancelled, with nothing to apologise for', () async {
      stream.add([_purchase(PurchaseStatus.canceled)]);
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.cancelled);
      expect(results.single.message, isNull);
    });

    test('error becomes failed, and says no money changed hands', () async {
      stream.add([
        _purchase(
          PurchaseStatus.error,
          error: IAPError(source: 'test', code: 'declined', message: 'nope'),
        )
      ]);
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.failed);
      expect(results.single.message, contains('not been charged'));
    });

    test('a batch of purchases is reported in order', () async {
      // The stream delivers lists, and a restore can carry several at once.
      stream.add([
        _purchase(PurchaseStatus.pending),
        _purchase(PurchaseStatus.purchased),
      ]);
      await pumpEventQueue();

      expect(results.map((r) => r.outcome),
          [PurchaseOutcome.pending, PurchaseOutcome.granted]);
    });

    test('a stream error is reported rather than killing the subscription',
        () async {
      stream.addError(Exception('store connection dropped'));
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.failed);
      expect(results.single.message, contains('try again'));

      // Still listening: a dropped connection must not make Pro permanently
      // unbuyable until the app restarts.
      stream.add([_purchase(PurchaseStatus.purchased)]);
      await pumpEventQueue();
      expect(results.last.outcome, PurchaseOutcome.granted);
    });
  });

  group('completing purchases', () {
    setUp(() async => service.init());

    for (final status in PurchaseStatus.values) {
      test('a ${status.name} purchase is completed so the queue moves on',
          () async {
        // Not finishing a purchase gets it auto-refunded by both stores after
        // a few days: the user pays, gets Pro, then silently loses it.
        stream.add([_purchase(status)]);
        await pumpEventQueue();

        verify(() => iap.completePurchase(any())).called(1);
      });
    }

    test('a purchase for some other product is still completed', () async {
      // Nothing else is sold today, but an orphaned transaction from a
      // renamed product would otherwise stall the queue forever and block the
      // real one behind it.
      final results = <PurchaseResult>[];
      service.results.listen(results.add);

      stream.add([
        _purchase(PurchaseStatus.purchased, productId: 'com.example.other')
      ]);
      await pumpEventQueue();

      verify(() => iap.completePurchase(any())).called(1);
      expect(results, isEmpty,
          reason: 'someone else\'s product must not unlock this app');
    });

    test('a purchase not flagged for completion is left alone', () async {
      stream.add([
        _purchase(PurchaseStatus.purchased, pendingCompletePurchase: false)
      ]);
      await pumpEventQueue();

      verifyNever(() => iap.completePurchase(any()));
    });

    test('a completePurchase that throws does not swallow the grant', () async {
      when(() => iap.completePurchase(any())).thenThrow(Exception('boom'));
      final results = <PurchaseResult>[];
      service.results.listen(results.add);

      stream.add([_purchase(PurchaseStatus.purchased)]);
      await pumpEventQueue();

      expect(results.single.outcome, PurchaseOutcome.granted,
          reason: 'the user paid; a bookkeeping failure afterwards is not '
              'their problem');
    });
  });

  group('buy', () {
    test('puts the sheet up and says only that much', () async {
      await service.init();

      final start = await service.buy();

      expect(start.status, PurchaseStart.started);
      expect(start.message, isNull);
      verify(() => iap.buyNonConsumable(
          purchaseParam: any(named: 'purchaseParam'))).called(1);
    });

    test('buys the Pro product, not whatever was cached', () async {
      await service.init();
      await service.buy();

      final param = verify(() =>
              iap.buyNonConsumable(purchaseParam: captureAny(named: 'purchaseParam')))
          .captured
          .single as PurchaseParam;
      expect(param.productDetails.id, AppInfo.proProductId);
    });

    test('with no product it names the right store and refuses', () async {
      when(() => iap.isAvailable()).thenAnswer((_) async => false);
      await service.init();

      final start = await service.buy();

      expect(start.status, PurchaseStart.failed);
      // Whichever store is billing this user. Naming the other one puts a
      // competitor's brand in front of a reviewer.
      expect(start.message, contains('Google Play'));
      expect(start.message, isNot(contains('App Store')));
    });

    test('a store that recovers between init and the tap is retried', () async {
      when(() => iap.isAvailable()).thenAnswer((_) async => false);
      await service.init();
      expect(service.storeAvailable, isFalse);

      // Connectivity comes back before the user taps.
      when(() => iap.isAvailable()).thenAnswer((_) async => true);
      final start = await service.buy();

      expect(start.status, PurchaseStart.started,
          reason: 'a transient failure at launch must not lock the user out '
              'of buying for the rest of the session');
    });

    test('a throwing buyNonConsumable is reported, not raised', () async {
      await service.init();
      when(() => iap.buyNonConsumable(
          purchaseParam: any(named: 'purchaseParam'))).thenThrow(
        Exception('billing unavailable'),
      );

      final start = await service.buy();

      expect(start.status, PurchaseStart.failed);
      expect(start.message, contains('Could not start the purchase'));
    });
  });

  group('restore', () {
    test('a restored purchase resolves as granted', () async {
      await service.init();
      when(() => iap.restorePurchases()).thenAnswer((_) async {
        stream.add([_purchase(PurchaseStatus.restored)]);
      });

      final result = await service.restore();

      expect(result.outcome, PurchaseOutcome.granted);
    });

    test('a store error during restore is reported', () async {
      await service.init();
      when(() => iap.restorePurchases()).thenThrow(Exception('offline'));

      final result = await service.restore();

      expect(result.outcome, PurchaseOutcome.failed);
      expect(result.message, contains('restore'));
    });

    test('a pending answer does not end the wait', () async {
      // Only a terminal outcome resolves a restore; settling on `pending`
      // would tell someone their purchase was not found while it was still
      // being looked for.
      await service.init();
      when(() => iap.restorePurchases()).thenAnswer((_) async {
        stream.add([_purchase(PurchaseStatus.pending)]);
        Future<void>.delayed(const Duration(milliseconds: 20), () {
          if (!stream.isClosed) {
            stream.add([_purchase(PurchaseStatus.restored)]);
          }
        });
      });

      final result = await service.restore();

      expect(result.outcome, PurchaseOutcome.granted);
    });

    test('a silent store eventually says there was nothing to restore',
        () async {
      // The 12-second timeout. Without it, a store that simply never answers
      // leaves the user on a spinner forever — the most common shape of
      // "restore is broken" report there is.
      //
      // This one really waits. A fake clock cannot drive it: `restore` cancels
      // its stream subscription on the way out, and a broadcast subscription's
      // cancellation completes on the real event loop, which `FakeAsync` does
      // not turn. Twelve seconds of wall clock is the price of the assertion
      // being about the shipped timeout rather than about a mock of it.
      await service.init();
      when(() => iap.restorePurchases()).thenAnswer((_) async {});

      final started = DateTime.now();
      final result = await service.restore();
      final waited = DateTime.now().difference(started);

      expect(result.outcome, PurchaseOutcome.nothingToRestore);
      expect(result.message, contains('No previous purchase'));
      expect(waited, greaterThan(const Duration(seconds: 10)),
          reason: 'giving up early would report "nothing to restore" to '
              'someone whose purchase is merely slow to come back');
    }, timeout: const Timeout(Duration(seconds: 40)));
  });

  group('dispose', () {
    test('cancels the subscription and closes the results stream', () async {
      await service.init();
      await service.dispose();

      expect(() => stream.add([_purchase(PurchaseStatus.purchased)]),
          returnsNormally,
          reason: 'a disposed service must not still be writing to a closed '
              'controller');
    });
  });
}
