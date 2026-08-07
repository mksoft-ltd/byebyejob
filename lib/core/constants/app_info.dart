import 'package:flutter/foundation.dart';

/// Identity strings that also appear in store metadata, fastlane files and the
/// privacy policy. Keep them in sync from here.
class AppInfo {
  const AppInfo._();

  static const String appName = 'ByeByeJob';
  static const String publisher = 'Froggy Eye Ltd';
  static const String copyright = '© 2026 Froggy Eye Ltd';

  /// Shown in More → Legal & About. Must be kept in step with the `version:`
  /// line in `pubspec.yaml` — the alternative is a `package_info_plus`
  /// dependency for one string on one screen, which is not worth it, but it
  /// does mean a release that bumps pubspec has to bump this too.
  static const String versionName = '1.1.0';

  /// The first `CFBundleVersion` published as a **free** download.
  ///
  /// Builds 1–4 were the paid app; 1.1.0+**5** is the free one with the Pro
  /// unlock. An App Store receipt whose `original_application_version` is below
  /// this means the user paid for the app, so `GrandfatherService` gives them
  /// Pro. Build strings only ever increase within a version train, so no paid
  /// download can carry 5 or above.
  ///
  /// **This is a historical fact, not the current build number.** It stays 5
  /// when the app ships build 6, 7, 20 — bumping it would hand Pro to every
  /// free user who arrived in between.
  static const int firstFreeBuildNumber = 5;

  static const String supportUrl = 'https://froggyeye.com';
  static const String supportEmail = 'info@froggyeye.com';

  /// Must stay byte-identical to the privacy URL filed with both stores.
  static const String privacyPolicyUrl =
      'https://mksoft-ltd.github.io/byebyejob/privacy_policy.html';

  /// One-time non-consumable unlock. Must match the product created in App
  /// Store Connect and the Play Console.
  static const String proProductId = 'com.froggyeye.byebyejob.pro';

  static const String proDisplayName = 'ByeByeJob Pro';

  /// Screenshot harness: `flutter run --dart-define=SCREENSHOT_MODE=true`
  /// seeds a worked calculation, unlocks Pro and skips onboarding so store
  /// shots are not a blank form behind a modal.
  ///
  /// The `!kReleaseMode` term is load-bearing, not defensive. Seeding also
  /// grants the paid unlock, so without it a release build made with the define
  /// set would give the in-app purchase away. Both operands are compile-time
  /// constants, so a release build folds this to `false` and tree-shakes every
  /// seeding branch behind it; debug and profile — which is what `flutter
  /// drive` uses — are unaffected.
  ///
  /// Guarded by `test/screenshot_mode_release_guard_test.dart`.
  static const bool screenshotMode = !kReleaseMode &&
      bool.fromEnvironment('SCREENSHOT_MODE', defaultValue: false);

  /// Puts the entitlement back to locked *within* screenshot mode, so the
  /// paywall can be captured in the state a buyer actually sees it.
  ///
  /// The store screenshot set has to show the pre-purchase paywall — the
  /// free-vs-Pro table and the "Unlock Pro" button — and that is also the
  /// review screenshot both consoles want against the IAP product. But
  /// [screenshotMode] unlocks Pro so the templates and comparison screens can
  /// be shot as a buyer sees *them*. One capture run per state is the honest
  /// way out.
  ///
  /// Note the `screenshotMode &&`: this flag can only ever *narrow* what the
  /// demo seed grants, and it inherits the `!kReleaseMode` guard, so it cannot
  /// affect a release build.
  static const bool screenshotLocked = screenshotMode &&
      bool.fromEnvironment('SCREENSHOT_LOCKED', defaultValue: false);
}
