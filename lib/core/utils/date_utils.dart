import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _fullFormat = DateFormat('d MMMM yyyy');
  static final DateFormat _shortFormat = DateFormat('d MMM yyyy');
  static final DateFormat _monthYear = DateFormat('MMMM yyyy');

  static String formatFull(DateTime date) => _fullFormat.format(date);
  static String formatShort(DateTime date) => _shortFormat.format(date);
  static String formatMonthYear(DateTime date) => _monthYear.format(date);

  /// Calculate complete years between two dates
  static int yearsBetween(DateTime from, DateTime to) {
    int years = to.year - from.year;
    if (to.month < from.month ||
        (to.month == from.month && to.day < from.day)) {
      years--;
    }
    return years < 0 ? 0 : years;
  }

  /// Calculate complete months between two dates
  static int monthsBetween(DateTime from, DateTime to) {
    int months = (to.year - from.year) * 12 + to.month - from.month;
    if (to.day < from.day) {
      months--;
    }
    return months < 0 ? 0 : months;
  }

  /// Calculate age at a specific date
  static int ageAt(DateTime birthDate, DateTime atDate) {
    return yearsBetween(birthDate, atDate);
  }

  /// Calculate service duration description
  static String serviceDuration(DateTime startDate, DateTime endDate) {
    final years = yearsBetween(startDate, endDate);
    final remainingMonths = monthsBetween(startDate, endDate) % 12;

    if (years == 0) {
      return '$remainingMonths month${remainingMonths == 1 ? '' : 's'}';
    } else if (remainingMonths == 0) {
      return '$years year${years == 1 ? '' : 's'}';
    } else {
      return '$years year${years == 1 ? '' : 's'}, '
          '$remainingMonths month${remainingMonths == 1 ? '' : 's'}';
    }
  }

  /// Check if date is in the past
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Check if date is within X days from now
  static bool isWithinDays(DateTime date, int days) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    return difference >= 0 && difference <= days;
  }

  /// Get days until date
  static int daysUntil(DateTime date) {
    return date.difference(DateTime.now()).inDays;
  }
}
