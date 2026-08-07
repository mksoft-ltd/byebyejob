import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/country_selector.dart';
import '../../../providers/country_provider.dart';
import '../../../models/country.dart';
import '../widgets/uk_calculator_form.dart';
import '../widgets/us_calculator_form.dart';

class CalculatorScreen extends ConsumerWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final country = ref.watch(countryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.calculatorTitle),
        actions: const [
          CountryToggle(),
          SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Country selector
            Center(child: CountrySelector()),
            const SizedBox(height: 24),

            // Calculator form based on country
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: country == Country.uk
                  ? const UKCalculatorForm(key: ValueKey('uk'))
                  : const USCalculatorForm(key: ValueKey('us')),
            ),
          ],
        ),
      ),
    );
  }
}
