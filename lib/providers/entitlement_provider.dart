import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_info.dart';
import '../services/grandfather_service.dart';
import '../services/purchase_service.dart';
import 'country_provider.dart';

const _proUnlockedKey = 'pro_unlocked';

/// How the Pro flag was earned. Written beside [_proUnlockedKey] so a support
/// question, or a future release that has to reason about the paid→free
/// conversion, can tell the two apart.
const _proSourceKey = 'pro_source';

/// Set to `'true'` once the receipt has given a settled answer, so the check
/// runs once per install rather than on every launch.
const _grandfatherCheckedKey = 'grandfather_checked';

/// Values for [_proSourceKey].
const String proSourcePurchase = 'purchase';
const String proSourceGrandfatheredPaidV1 = 'grandfathered_paid_v1';

class EntitlementState {
  const EntitlementState({
    this.isPro = false,
    this.isBusy = false,
    this.isPending = false,
    this.price,
    this.storeAvailable = false,
    this.errorMessage,
  });

  /// True once ByeByeJob Pro has been bought or restored.
  final bool isPro;

  /// A purchase or restore is in flight.
  final bool isBusy;

  /// The store has taken the payment on but has not settled it yet.
  ///
  /// Play does this for slow payment methods — cash at a kiosk, some carrier
  /// billing — and the purchase can sit here for days. Without somewhere to say
  /// so, [isBusy] alone leaves the paywall on a spinner the user cannot get out
  /// of and cannot explain.
  final bool isPending;

  /// The storefront's localised price, or null until the store answers.
  ///
  /// Null is a real state the paywall has to render, not a placeholder to paper
  /// over: inventing a price here would quote users an amount and a currency
  /// they will never be charged.
  final String? price;

  final bool storeAvailable;

  /// Something to tell the user about a purchase that failed after the store
  /// sheet was already up, which is too late to report as a return value. The
  /// paywall shows it, then calls [EntitlementNotifier.acknowledgeError].
  final String? errorMessage;

  EntitlementState copyWith({
    bool? isPro,
    bool? isBusy,
    bool? isPending,
    String? price,
    bool? storeAvailable,
    String? errorMessage,
    bool clearError = false,
  }) {
    return EntitlementState(
      isPro: isPro ?? this.isPro,
      isBusy: isBusy ?? this.isBusy,
      isPending: isPending ?? this.isPending,
      price: price ?? this.price,
      storeAvailable: storeAvailable ?? this.storeAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Owns the Pro flag.
///
/// The store is the source of truth; the local flag is only a cache so the app
/// works offline and does not have to hit the store on every launch. Every
/// gated feature asks this provider — no screen decides for itself whether the
/// user has paid.
class EntitlementNotifier extends StateNotifier<EntitlementState> {
  EntitlementNotifier(
    this._box, {
    PurchaseService? service,
    GrandfatherService? grandfather,
  })  : _service = service ?? PurchaseService(),
        _grandfather = grandfather ?? GrandfatherService(),
        super(EntitlementState(
          isPro: AppInfo.screenshotMode && !AppInfo.screenshotLocked,
        ));

  final Box<String> _box;
  final PurchaseService _service;
  final GrandfatherService _grandfather;
  StreamSubscription<PurchaseResult>? _subscription;

  /// True while [restore] is awaiting the store itself.
  ///
  /// [PurchaseService.restore] watches the same stream and returns the terminal
  /// outcome to its caller, so the listener below must keep out of the way or
  /// the user would be told about the same failure twice.
  bool _restoring = false;
  bool _disposed = false;

  static const String _genericFailure = 'The purchase could not be completed.';

  Future<void> init() async {
    // SCREENSHOT_LOCKED wins over both the screenshot grant and any stored
    // flag: the paywall capture run needs a genuinely locked app.
    final unlocked = !AppInfo.screenshotLocked &&
        (AppInfo.screenshotMode || _box.get(_proUnlockedKey) == 'true');
    if (_disposed) return;
    state = state.copyWith(isPro: unlocked);

    // Before anything touches the store: does this user already own the
    // features, from back when the app was a paid download? Silent, on-device,
    // and it cannot fail loudly — see [_checkGrandfathered].
    if (!unlocked && !AppInfo.screenshotLocked) {
      await _checkGrandfathered(force: false);
    }
    if (_disposed) return;

    // Every terminal outcome of a started purchase arrives here, not as the
    // return value of purchase(): by the time the store answers, that future
    // has long since completed.
    _subscription = _service.results.listen(_onStoreResult);

    await _service.init();
    if (_disposed) return;
    state = state.copyWith(
      storeAvailable: _service.storeAvailable,
      price: _service.displayPrice,
    );
  }

  void _onStoreResult(PurchaseResult result) {
    switch (result.outcome) {
      case PurchaseOutcome.granted:
        _grant();
      case PurchaseOutcome.pending:
        // Still in flight, so stay busy — but say why, or the paywall is a
        // spinner with no end and no explanation. Play can hold a purchase here
        // for days.
        if (_disposed) return;
        state = state.copyWith(isBusy: true, isPending: true, clearError: true);
      case PurchaseOutcome.cancelled:
        // Backing out of the payment sheet is not an error — it just has to
        // give the buttons back.
        if (_disposed) return;
        state = state.copyWith(
          isBusy: false,
          isPending: false,
          clearError: true,
        );
      case PurchaseOutcome.failed:
      case PurchaseOutcome.nothingToRestore:
        // Only speak up when the user is actually waiting on us: a store error
        // with nothing in flight has nothing to do with anything they did.
        if (_restoring || !state.isBusy) return;
        if (_disposed) return;
        state = state.copyWith(
          isBusy: false,
          isPending: false,
          errorMessage: result.message ?? _genericFailure,
        );
    }
  }

  /// Grants Pro to anyone whose App Store receipt says they bought ByeByeJob
  /// while it was a paid app (see [GrandfatherService]).
  ///
  /// Nothing here is allowed to reach the user. It never throws, never blocks a
  /// screen and never puts the paywall into a busy state — the worst case is
  /// that the entitlement is simply not granted and the check runs again next
  /// launch. [force] is for Restore, where the user has explicitly asked and a
  /// cached "not eligible" should not stop us looking again.
  Future<void> _checkGrandfathered({required bool force}) async {
    if (!force && _box.get(_grandfatherCheckedKey) == 'true') return;

    GrandfatherOutcome outcome;
    try {
      outcome = await _grandfather.evaluate();
    } catch (e) {
      debugPrint('grandfather check failed: $e');
      return;
    }
    switch (outcome) {
      case GrandfatherOutcome.grant:
        _box.put(_grandfatherCheckedKey, 'true');
        _grant(source: proSourceGrandfatheredPaidV1);
      case GrandfatherOutcome.notEligible:
        // A settled answer: never ask again.
        _box.put(_grandfatherCheckedKey, 'true');
      case GrandfatherOutcome.notApplicable:
        // Android, or anywhere else with no App Store receipt. Answering this
        // again next launch is a boolean; writing it would put a storage write
        // on every launch path that builds this provider, for nothing.
        break;
      case GrandfatherOutcome.undetermined:
        // Deliberately not cached. Leaving the question open costs one file
        // read next launch; caching it would deny a real buyer forever over a
        // receipt that happened to be missing once.
        break;
    }
  }

  void _grant({String source = proSourcePurchase}) {
    _box.put(_proUnlockedKey, 'true');
    _box.put(_proSourceKey, source);
    if (_disposed) return;
    state = state.copyWith(
      isPro: true,
      isBusy: false,
      isPending: false,
      clearError: true,
    );
  }

  /// Starts a purchase. Everything after the sheet comes up is reported through
  /// [EntitlementState.isPro] or [EntitlementState.errorMessage].
  Future<void> purchase() async {
    if (state.isPro || state.isBusy) return;
    state = state.copyWith(isBusy: true, clearError: true);

    final start = await _service.buy();
    if (_disposed) return;
    if (start.status == PurchaseStart.failed) {
      state = state.copyWith(
        isBusy: false,
        isPending: false,
        errorMessage: start.message ?? _genericFailure,
      );
    }
    // Otherwise stay busy: the sheet is up and the store will answer on the
    // results stream.
  }

  /// Returns a message to show the user, or null when the restore succeeded.
  Future<String?> restore() async {
    if (state.isBusy) return null;
    state = state.copyWith(isBusy: true, clearError: true);
    _restoring = true;
    try {
      final result = await _service.restore();
      if (result.outcome == PurchaseOutcome.granted) {
        _grant();
        return null;
      }
      // The store found no *in-app purchase* to restore — which is exactly what
      // it will say to someone who bought the paid app in 2026 and has never
      // bought Pro, because there is no IAP transaction on their account to
      // find. Their entitlement lives in the app receipt instead, and
      // `restorePurchases()` has just made StoreKit refresh it, so this is the
      // best moment in the app's life to look again. Runs even if the silent
      // launch check already cached an answer.
      await _checkGrandfathered(force: true);
      if (state.isPro) return null;

      if (!_disposed) state = state.copyWith(isBusy: false);
      return result.message ?? 'No previous purchase was found on this account.';
    } finally {
      _restoring = false;
    }
  }

  /// Called by the paywall once it has shown the error, so the same message can
  /// be raised again if it happens again.
  void acknowledgeError() {
    if (state.errorMessage == null || _disposed) return;
    state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    // The service is not ours to close — [purchaseServiceProvider] owns its
    // lifetime, and a caller that built one by hand owns that one.
    super.dispose();
  }
}

/// Seam for tests and for the screenshot runs: override this rather than the
/// entitlement provider itself, so the state machine under test is the real
/// one and only the store behind it is fake.
final purchaseServiceProvider = Provider<PurchaseService>((ref) {
  final service = PurchaseService();
  ref.onDispose(service.dispose);
  return service;
});

final entitlementProvider =
    StateNotifierProvider<EntitlementNotifier, EntitlementState>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return EntitlementNotifier(box, service: ref.watch(purchaseServiceProvider))
    ..init();
});

/// The one question most screens actually ask. Watching this instead of the
/// whole state keeps a gated screen from rebuilding every time the store
/// answers with a price or a spinner flips.
final isProProvider = Provider<bool>(
  (ref) => ref.watch(entitlementProvider.select((s) => s.isPro)),
);
