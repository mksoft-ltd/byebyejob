import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_info.dart';

/// Demo state for the store screenshot runs.
///
/// Every read of this goes through [AppInfo.screenshotMode], which folds to a
/// compile-time `false` in release, so none of these values can reach a
/// shipped build. See `test/screenshot_mode_release_guard_test.dart`.
///
/// The figures are a deliberately ordinary case rather than an eye-catching
/// one: someone in their forties, eleven years' service, a salary that is not
/// a round number. A screenshot promising a £40,000 payout would set an
/// expectation the app cannot meet.
class ScreenshotSeed {
  const ScreenshotSeed._();

  static const double annualSalary = 46800;
  static const double weeklyPay = 900;
  static const double holidayDays = 7;
  static const int noticeMonths = 3;

  /// The US demo case. Deliberately its own figures rather than the UK ones
  /// converted: US severance is a company formula, not a statutory floor, so
  /// the shot has to show a salaried role with a two-weeks-per-year policy for
  /// the breakdown to read as anything a US user recognises.
  static const double usAnnualSalary = 104000;
  static const double usPtoDays = 8;
  static const double usSeveranceWeeksPerYear = 2;

  /// Eleven complete years of service, ending a fortnight out.
  static DateTime get startDate =>
      DateTime(redundancyDate.year - 11, 3, 17);

  static DateTime get redundancyDate =>
      DateTime.now().add(const Duration(days: 14));

  /// Aged 47 at the redundancy date, so the calculation spans both the 22–40
  /// and the 41+ age bands and the breakdown has something to show.
  static DateTime get dateOfBirth =>
      DateTime(redundancyDate.year - 47, 8, 2);

  /// Puts the app past onboarding so the first screenshot is the app itself.
  ///
  /// Writes to the same Hive box the settings provider reads, before the
  /// provider is built.
  static void apply(Box<String> settingsBox) {
    if (!AppInfo.screenshotMode) return;
    settingsBox.put('onboarding_completed', 'true');
  }
}
