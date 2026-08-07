import 'package:intl/intl.dart';
import '../../models/country.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double amount, Country country) {
    final formatter = NumberFormat.currency(
      locale: country == Country.uk ? 'en_GB' : 'en_US',
      symbol: country.currencySymbol,
      decimalDigits: 2,
    );
    return formatter.format(amount);
  }

  static String formatCompact(double amount, Country country) {
    final formatter = NumberFormat.compactCurrency(
      locale: country == Country.uk ? 'en_GB' : 'en_US',
      symbol: country.currencySymbol,
    );
    return formatter.format(amount);
  }

  static String formatNoDecimals(double amount, Country country) {
    final formatter = NumberFormat.currency(
      locale: country == Country.uk ? 'en_GB' : 'en_US',
      symbol: country.currencySymbol,
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}
