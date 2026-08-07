import 'dart:io';

import 'package:byebyejob/core/constants/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the one thing that would turn the screenshot harness into a revenue
/// leak: `SCREENSHOT_MODE` grants Pro, so a release build made with the define
/// set would give the in-app purchase away to everyone who downloaded it.
///
/// `AppInfo.screenshotMode` is `!kReleaseMode && bool.fromEnvironment(...)`.
/// Both operands are compile-time constants, so in a release build the whole
/// expression folds to `false` and every seeding branch behind it is
/// tree-shaken out. This test checks the source still says that, because the
/// protection is entirely in that one `!kReleaseMode &&` and it is an easy
/// thing to "simplify" away during a refactor.
void main() {
  final source = File('lib/core/constants/app_info.dart').readAsStringSync();

  test('screenshotMode is gated on !kReleaseMode', () {
    expect(
      source,
      contains('static const bool screenshotMode = !kReleaseMode &&'),
      reason: 'Removing the !kReleaseMode term would let a release build '
          'compiled with --dart-define=SCREENSHOT_MODE=true unlock Pro for '
          'every user. It must stay, and it must stay a compile-time constant '
          'so release builds fold it to false and tree-shake the demo seed.',
    );
  });

  test('screenshotLocked can only narrow the screenshot grant', () {
    expect(
      source,
      contains('static const bool screenshotLocked = screenshotMode &&'),
      reason: 'screenshotLocked must inherit its guard from screenshotMode. '
          'Reading the SCREENSHOT_LOCKED define on its own would make it '
          'live in release builds.',
    );
  });

  test('the define is off in this test run', () {
    // Tests compile in debug, so the !kReleaseMode term is true here; this
    // asserts nobody has flipped the default to on.
    expect(AppInfo.screenshotMode, isFalse);
    expect(AppInfo.screenshotLocked, isFalse);
  });

  test('the demo seed is only ever read behind the flag', () {
    // ScreenshotSeed.apply() is called unconditionally from main(); the guard
    // lives inside it. If that early return goes, a normal launch starts
    // writing demo state over the user's own settings.
    final seed =
        File('lib/core/utils/screenshot_seed.dart').readAsStringSync();
    expect(
      seed,
      contains('if (!AppInfo.screenshotMode) return;'),
      reason: 'ScreenshotSeed.apply is called on every launch. Its guard is '
          'what stops it seeding demo state into a real install.',
    );
  });
}
