import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase_storekit/store_kit_wrappers.dart';

import '../core/constants/app_info.dart';
import 'app_receipt.dart';

/// What the receipt says about whether this user bought ByeByeJob while it was
/// a paid app.
enum GrandfatherOutcome {
  /// They did. Grant Pro permanently.
  grant,

  /// The receipt was read and says they first downloaded a free build. A
  /// settled answer, so it can be cached and never asked again.
  notEligible,

  /// Not an App Store install, so the question does not arise. Nothing was
  /// read and nothing is worth remembering — re-deciding it next launch costs
  /// one boolean, and *writing* it would put a storage write on the launch
  /// path of every Android device for no reason.
  notApplicable,

  /// No answer. Nothing is granted, and the question stays open so the next
  /// launch can ask again — a receipt that is missing today (an Xcode build, a
  /// device that has not synced) can be there tomorrow, and caching "no" on a
  /// transient failure would lock a real buyer out permanently.
  undetermined,
}

/// The App Store receipt, as a seam the tests can fake.
abstract class AppReceiptReader {
  Future<String?> readBase64Receipt();
}

/// Reads the receipt already on disk through the `in_app_purchase` plugin's
/// own StoreKit addition.
///
/// This calls `SKReceiptManager.retrieveReceiptData`, which reads
/// `Bundle.main.appStoreReceiptURL` and returns it base64-encoded. It is a file
/// read: no network, no sign-in sheet, nothing the user can see. The refresh
/// request (`SKRequestMaker.startRefreshReceiptRequest`) is deliberately **not**
/// used here — it can put an App Store credentials prompt on screen, and a
/// silent background check has no business doing that.
class StoreKitReceiptReader implements AppReceiptReader {
  const StoreKitReceiptReader();

  @override
  Future<String?> readBase64Receipt() async {
    final data = await SKReceiptManager.retrieveReceiptData();
    return data.isEmpty ? null : data;
  }
}

/// Grandfathers the customers who bought ByeByeJob before it went free.
///
/// Versions up to 1.0.0+4 were a paid download that included the letter
/// templates, the offer comparison and the clause explainer with nothing
/// gating them. 1.1.0+5 makes the app free and puts those three behind the Pro
/// unlock. Apple's guidelines 3.1.1 and 3.1.2(a) do not allow taking back
/// functionality somebody has already paid for, so anyone whose receipt says
/// they first downloaded a paid build keeps all of it, for free, automatically.
///
/// Apple only. Google Play sold zero units of the paid app, and Play has no
/// receipt equivalent that would answer this question anyway.
///
/// **Sandbox and TestFlight get nothing**, by design. StoreKit reports
/// `original_application_version` as `"1.0"` for every sandbox receipt, and
/// App Review runs against sandbox — granting on that string would show the
/// reviewer an app with Pro already active, no buy button and no way to
/// exercise the in-app purchase the review notes ask them to test.
/// [AppReceipt.buildNumberOf] refuses dotted values for exactly this reason,
/// and it costs the real buyer nothing: their receipt carries the bare `"4"`
/// that 1.0.0+4 shipped with.
class GrandfatherService {
  GrandfatherService({AppReceiptReader? receiptReader, bool? isIOS})
      : _reader = receiptReader ?? const StoreKitReceiptReader(),
        _isIOS = isIOS ?? (!kIsWeb && Platform.isIOS);

  final AppReceiptReader _reader;
  final bool _isIOS;

  Future<GrandfatherOutcome> evaluate() async {
    // Not iOS: the receipt is never read, and no store call is made at all.
    if (!_isIOS) return GrandfatherOutcome.notApplicable;

    String? receipt;
    try {
      receipt = await _reader.readBase64Receipt();
    } catch (e) {
      // No receipt on disk yet is the normal case for a debug build and a
      // legitimate transient one on device. Never a crash, never a spinner.
      debugPrint('grandfather: could not read the receipt: $e');
      return GrandfatherOutcome.undetermined;
    }
    if (receipt == null || receipt.isEmpty) {
      return GrandfatherOutcome.undetermined;
    }

    final version = AppReceipt.originalAppVersionFromBase64(receipt);
    if (version == null) return GrandfatherOutcome.undetermined;

    final build = AppReceipt.buildNumberOf(version);
    if (build == null) return GrandfatherOutcome.undetermined;

    return build < AppInfo.firstFreeBuildNumber
        ? GrandfatherOutcome.grant
        : GrandfatherOutcome.notEligible;
  }
}
