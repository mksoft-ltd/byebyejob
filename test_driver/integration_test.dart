import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Driver for the screenshot run, so the captured bytes land on disk.
///
/// `binding.takeScreenshot` only hands its bytes to a driver. Running the same
/// target under `flutter test` passes and writes nothing at all, silently — it
/// has to be `flutter drive`.
///
/// `store_assets/screenshots/render.sh` reads raws from
/// `raw/<ios|android>/<slug>.png`, so point `SCREENSHOT_DIR` at the right one;
/// that is also what stops a second device's set overwriting the first.
///
/// Two runs make the full set of six — see `store_assets/screenshot_specs.md`
/// §1, which is the authority on which slug comes from which run:
///
/// ```
/// cd <repo root>
/// D=--driver=test_driver/integration_test.dart
/// T=--target=integration_test/screenshots_test.dart
///
/// # 01_result, 02_breakdown, 03_comparison, 04_checklist, 05_us
/// SCREENSHOT_DIR=store_assets/screenshots/raw/ios flutter drive $D $T \
///   --dart-define=SCREENSHOT_MODE=true -d <device>
///
/// # 06_pro — the pre-purchase paywall, which is also the IAP review shot
/// SCREENSHOT_DIR=store_assets/screenshots/raw/ios flutter drive $D $T \
///   --dart-define=SCREENSHOT_MODE=true \
///   --dart-define=SCREENSHOT_LOCKED=true -d <device>
/// ```
/// Set this to a booted simulator UDID to capture through `xcrun simctl`
/// instead of through the bytes the device sends back.
///
/// **On the iOS simulator, `binding.takeScreenshot` does not work.** Verified
/// on an iPhone 15 Pro simulator, Flutter 3.44.4, 2026-08-06: six captures
/// taken at six different screens all came back byte-identical
/// (md5 `656a3845c227878910f6c9e53c53cf53`, 72,684 bytes), and the image is the
/// **launch screen** — the splash logo on the pale background, not the app.
/// The widget assertions in the target all passed, so the app really was on
/// the right screens; the grab returns the launch storyboard layer.
/// `convertFlutterSurfaceToImage`, which fixes this on Android, is Android-only.
///
/// A green run therefore proves nothing about iOS captures, which is why the
/// slug is written from the host instead when this is set. `simctl` photographs
/// the simulator's real screen at native resolution (1179 x 2556 for a 15 Pro),
/// which is what the framing step wants anyway.
const _simulatorUdidVar = 'SCREENSHOT_SIMULATOR_UDID';

/// Must be set to the same slug as the target's `--dart-define=SCREENSHOT_ONLY`
/// whenever that is used, because the target stopping early is only half of it.
///
/// A `SCREENSHOT_ONLY=03_comparison` run still *takes* `01_result` and
/// `02_breakdown` on the way past, and every one of those callbacks arrives
/// here after the test body has finished — so in simulator mode all three get
/// written with a photograph of the comparison screen, silently replacing two
/// correct files from earlier runs with duplicates. Filtering here is what
/// makes one-slug-per-run actually produce six different images.
const _onlySlugVar = 'SCREENSHOT_ONLY';

Future<void> main() async {
  final directory = Directory(
    Platform.environment['SCREENSHOT_DIR'] ?? 'store_assets/screenshots/raw',
  );
  final simulatorUdid = Platform.environment[_simulatorUdidVar];
  final onlySlug = Platform.environment[_onlySlugVar];

  await integrationDriver(
    onScreenshot:
        (String name, List<int> bytes, [Map<String, Object?>? args]) async {
      if (onlySlug != null && onlySlug.isNotEmpty && name != onlySlug) {
        stdout.writeln('skipped: $name (this run only writes $onlySlug)');
        return true;
      }
      await directory.create(recursive: true);
      final file = File('${directory.path}/$name.png');

      if (simulatorUdid != null && simulatorUdid.isNotEmpty) {
        final result = await Process.run(
          'xcrun',
          ['simctl', 'io', simulatorUdid, 'screenshot', file.path],
        );
        if (result.exitCode != 0) {
          stderr.writeln('simctl screenshot failed for $name: ${result.stderr}');
          return false;
        }
        stdout.writeln(
            'screenshot: ${file.path} (${await file.length()} bytes, simctl)');
        return true;
      }

      await file.writeAsBytes(bytes);
      stdout.writeln('screenshot: ${file.path} (${bytes.length} bytes)');
      return true;
    },
  );
}
