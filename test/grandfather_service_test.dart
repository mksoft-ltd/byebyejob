import 'package:byebyejob/core/constants/app_info.dart';
import 'package:byebyejob/services/app_receipt.dart';
import 'package:byebyejob/services/grandfather_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_receipt.dart';

/// The receipt layer, faked.
///
/// Counts its calls, because "the check never runs on Android" is a claim about
/// the call not happening, not about its result.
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
  GrandfatherService serviceFor(
    _FakeReceiptReader reader, {
    bool isIOS = true,
  }) =>
      GrandfatherService(receiptReader: reader, isIOS: isIOS);

  group('AppReceipt parsing', () {
    test('reads original_application_version, not application_version', () {
      // The fixture carries both: field 3 is "5" (the build running now) and
      // field 19 is what the user first downloaded. Reading field 3 would deny
      // every legitimate buyer, and would look like it worked.
      expect(
        AppReceipt.originalAppVersionFromBase64(FakeReceipt.base64Receipt('4')),
        '4',
      );
    });

    test('walks past the decoy content type, certificates and signer infos',
        () {
      // Returns the field verbatim, dotted or not. Deciding that "1.0" is not
      // a shippable build is [buildNumberOf]'s job, not the parser's — keeping
      // the two apart is what lets the policy change without touching the DER
      // walk.
      expect(
        AppReceipt.originalAppVersionFromBase64(
          FakeReceipt.base64Receipt('1.0'),
        ),
        '1.0',
      );
    });

    test('a receipt without field 19 gives null rather than a wrong answer',
        () {
      expect(
        AppReceipt.originalAppVersionFromBase64(
          FakeReceipt.base64ReceiptWithoutOriginalVersion(),
        ),
        isNull,
      );
    });

    test('garbage, truncation and non-base64 all return null', () {
      expect(
        AppReceipt.originalAppVersionFromBase64(FakeReceipt.base64Garbage()),
        isNull,
      );
      expect(
        AppReceipt.originalAppVersionFromBase64(FakeReceipt.base64Truncated()),
        isNull,
      );
      expect(AppReceipt.originalAppVersionFromBase64('not base64 at all!'),
          isNull);
      expect(AppReceipt.originalAppVersionFromBase64(''), isNull);
    });

    test('a build number is a bare integer, and nothing else is', () {
      // CFBundleVersion here is $(FLUTTER_BUILD_NUMBER) — the integer after
      // the "+" in pubspec.yaml. It has only ever been 4 and now 5, so a
      // dotted string is not a build this app ever shipped.
      expect(AppReceipt.buildNumberOf('4'), 4);
      expect(AppReceipt.buildNumberOf(' 4 '), 4);
      expect(AppReceipt.buildNumberOf('12'), 12);

      expect(AppReceipt.buildNumberOf('1.0'), isNull,
          reason: 'the sandbox string, not a real build');
      expect(AppReceipt.buildNumberOf('1.0.0'), isNull);
      expect(AppReceipt.buildNumberOf('v4'), isNull);
      expect(AppReceipt.buildNumberOf(''), isNull);
    });
  });

  group('GrandfatherService', () {
    test('grants to a build 4 receipt — they paid £3.99 for these features',
        () async {
      final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));

      expect(await serviceFor(reader).evaluate(), GrandfatherOutcome.grant);
      expect(reader.reads, 1);
    });

    test('grants at every paid build, 1 through 4', () async {
      for (final build in ['1', '2', '3', '4']) {
        final reader = _FakeReceiptReader(FakeReceipt.base64Receipt(build));
        expect(
          await serviceFor(reader).evaluate(),
          GrandfatherOutcome.grant,
          reason: 'build $build predates the free conversion',
        );
      }
    });

    test('does not grant at build 5 — the first free download', () async {
      final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('5'));

      expect(
        await serviceFor(reader).evaluate(),
        GrandfatherOutcome.notEligible,
      );
    });

    test('does not grant to later builds either', () async {
      for (final build in ['6', '12', '100']) {
        final reader = _FakeReceiptReader(FakeReceipt.base64Receipt(build));
        expect(
          await serviceFor(reader).evaluate(),
          GrandfatherOutcome.notEligible,
          reason: 'build $build arrived after the app was free',
        );
      }
    });

    test('the boundary is AppInfo.firstFreeBuildNumber, not a literal', () {
      // If this release had shipped as build 6, the constant and the tests
      // above would have to move together.
      expect(AppInfo.firstFreeBuildNumber, 5);
    });

    test('the sandbox "1.0" string grants nothing — App Review runs on it',
        () async {
      // StoreKit reports "1.0" for every sandbox receipt, App Review included.
      // Granting on it would show the reviewer Pro already active, no buy
      // button, and no way to exercise com.froggyeye.byebyejob.pro — which is
      // exactly what our own review notes ask them to test. Guideline 2.1.
      // It costs the real buyer nothing: 1.0.0+4 shipped CFBundleVersion "4".
      final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('1.0'));

      expect(
        await serviceFor(reader).evaluate(),
        GrandfatherOutcome.undetermined,
      );
    });

    test('no dotted version grants, whatever it looks like', () async {
      for (final version in ['1.0', '1.0.0', '4.0', '0.9']) {
        final reader = _FakeReceiptReader(FakeReceipt.base64Receipt(version));
        expect(
          await serviceFor(reader).evaluate(),
          GrandfatherOutcome.undetermined,
          reason: '"$version" is not a build this app ever shipped',
        );
      }
    });

    test('a malformed receipt grants nothing', () async {
      final reader = _FakeReceiptReader(FakeReceipt.base64Garbage());

      expect(
        await serviceFor(reader).evaluate(),
        GrandfatherOutcome.undetermined,
      );
    });

    test('a receipt missing field 19 grants nothing', () async {
      final reader = _FakeReceiptReader(
        FakeReceipt.base64ReceiptWithoutOriginalVersion(),
      );

      expect(
        await serviceFor(reader).evaluate(),
        GrandfatherOutcome.undetermined,
      );
    });

    test('a reader that throws is caught, not propagated', () async {
      // There is no receipt on a debug build and none on a device that has not
      // synced. This must be a quiet no, never an exception on the launch path.
      final reader = _FakeReceiptReader.throwing();

      expect(
        await serviceFor(reader).evaluate(),
        GrandfatherOutcome.undetermined,
      );
    });

    test('an empty or absent receipt grants nothing', () async {
      expect(
        await serviceFor(_FakeReceiptReader(null)).evaluate(),
        GrandfatherOutcome.undetermined,
      );
      expect(
        await serviceFor(_FakeReceiptReader('')).evaluate(),
        GrandfatherOutcome.undetermined,
      );
    });

    test('on Android the receipt is never read at all', () async {
      // Play sold zero units of the paid app and has no receipt to ask. A
      // StoreKit call there would be a MissingPluginException on every launch.
      final reader = _FakeReceiptReader(FakeReceipt.base64Receipt('4'));

      final outcome = await serviceFor(reader, isIOS: false).evaluate();

      expect(outcome, GrandfatherOutcome.notApplicable);
      expect(reader.reads, 0, reason: 'no StoreKit call may be made on Play');
    });
  });
}
