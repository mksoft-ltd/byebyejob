import 'dart:io';

import 'package:byebyejob/core/constants/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the version shown in-app matches pubspec', () {
    // AppInfo.versionName is hand-maintained — the alternative is a
    // package_info_plus dependency for one string on one screen. This is what
    // stops a release bumping pubspec and leaving Legal & About claiming the
    // previous version.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match =
        RegExp(r'^version:\s*(\d+\.\d+\.\d+)\+\d+', multiLine: true)
            .firstMatch(pubspec);

    expect(match, isNotNull, reason: 'could not parse version: from pubspec');
    expect(
      AppInfo.versionName,
      match!.group(1),
      reason: 'Bump AppInfo.versionName to match the pubspec version line.',
    );
  });

  test('the Pro product id follows the house convention', () {
    // com.froggyeye.<appname>.<product>, and it has to be byte-identical to
    // the product created in App Store Connect and the Play Console — a typo
    // here surfaces as "product not found" and a paywall with no price.
    expect(AppInfo.proProductId, 'com.froggyeye.byebyejob.pro');
  });

  test('the privacy policy URL is the hosted one, not a placeholder', () {
    expect(AppInfo.privacyPolicyUrl, startsWith('https://'));
    expect(AppInfo.privacyPolicyUrl, contains('byebyejob'));
  });
}
