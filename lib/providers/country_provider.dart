import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/country.dart';

const _countryKey = 'selected_country';

class CountryNotifier extends StateNotifier<Country> {
  CountryNotifier(this._box) : super(_loadInitialCountry(_box));

  final Box<String> _box;

  static Country _loadInitialCountry(Box<String> box) {
    final stored = box.get(_countryKey);
    if (stored == 'us') return Country.us;
    return Country.uk; // Default to UK
  }

  void setCountry(Country country) {
    state = country;
    _box.put(_countryKey, country == Country.uk ? 'uk' : 'us');
  }

  void toggle() {
    setCountry(state == Country.uk ? Country.us : Country.uk);
  }
}

final settingsBoxProvider = Provider<Box<String>>((ref) {
  throw UnimplementedError('Must be overridden in main.dart');
});

final countryProvider = StateNotifierProvider<CountryNotifier, Country>((ref) {
  final box = ref.watch(settingsBoxProvider);
  return CountryNotifier(box);
});
