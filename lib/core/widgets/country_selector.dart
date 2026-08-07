import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/country.dart';
import '../../providers/country_provider.dart';
import '../constants/app_colors.dart';

class CountrySelector extends ConsumerWidget {
  const CountrySelector({super.key, this.onChanged});

  final void Function(Country)? onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCountry = ref.watch(countryProvider);

    return SegmentedButton<Country>(
      segments: Country.values.map((country) {
        return ButtonSegment<Country>(
          value: country,
          label: Text(
            country == Country.uk ? 'UK' : 'US',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          icon: Text(
            country == Country.uk ? '🇬🇧' : '🇺🇸',
            style: const TextStyle(fontSize: 18),
          ),
        );
      }).toList(),
      selected: {selectedCountry},
      onSelectionChanged: (newSelection) {
        final country = newSelection.first;
        ref.read(countryProvider.notifier).setCountry(country);
        onChanged?.call(country);
      },
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary.withValues(alpha: 0.1);
          }
          return Colors.transparent;
        }),
      ),
    );
  }
}

class CountryToggle extends ConsumerWidget {
  const CountryToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCountry = ref.watch(countryProvider);

    return IconButton(
      onPressed: () {
        final newCountry =
            selectedCountry == Country.uk ? Country.us : Country.uk;
        ref.read(countryProvider.notifier).setCountry(newCountry);
      },
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedCountry == Country.uk ? '🇬🇧' : '🇺🇸',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 4),
            Text(
              selectedCountry == Country.uk ? 'UK' : 'US',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      tooltip: 'Switch to ${selectedCountry == Country.uk ? 'US' : 'UK'}',
    );
  }
}
