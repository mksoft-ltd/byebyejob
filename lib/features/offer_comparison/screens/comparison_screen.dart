import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/statutory_rates.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/info_card.dart';
import '../../../core/widgets/country_selector.dart';
import '../../../core/widgets/pro_gate.dart';
import '../../../providers/country_provider.dart';
import '../../../providers/entitlement_provider.dart';
import '../../../models/country.dart';
import '../../../models/employment_details.dart';
import '../../../services/calculation_service.dart';

class ComparisonScreen extends ConsumerStatefulWidget {
  const ComparisonScreen({super.key});

  @override
  ConsumerState<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends ConsumerState<ComparisonScreen> {
  // Employer offer inputs
  final _offerRedundancyController = TextEditingController();
  final _offerNoticeController = TextEditingController();
  final _offerHolidayController = TextEditingController();
  final _offerOtherController = TextEditingController();

  // For UK calculation
  DateTime? _startDate;
  DateTime? _dateOfBirth;
  final _salaryController = TextEditingController();
  final _weeklyPayController = TextEditingController();

  bool _showComparison = false;
  _ComparisonResult? _comparisonResult;

  @override
  void dispose() {
    _offerRedundancyController.dispose();
    _offerNoticeController.dispose();
    _offerHolidayController.dispose();
    _offerOtherController.dispose();
    _salaryController.dispose();
    _weeklyPayController.dispose();
    super.dispose();
  }

  void _compare() {
    final country = ref.read(countryProvider);

    // Parse offer amounts
    final offerRedundancy = _parseAmount(_offerRedundancyController.text);
    final offerNotice = _parseAmount(_offerNoticeController.text);
    final offerHoliday = _parseAmount(_offerHolidayController.text);
    final offerOther = _parseAmount(_offerOtherController.text);
    final totalOffer = offerRedundancy + offerNotice + offerHoliday + offerOther;

    if (country == Country.uk) {
      if (_startDate == null || _dateOfBirth == null) {
        _showError('Please enter your employment details');
        return;
      }

      final salary = _parseAmount(_salaryController.text);
      final weeklyPay = _parseAmount(_weeklyPayController.text);

      if (salary == 0) {
        _showError('Please enter your salary');
        return;
      }

      // Calculate statutory minimum
      final details = EmploymentDetails(
        country: Country.uk,
        startDate: _startDate!,
        dateOfBirth: _dateOfBirth,
        annualSalary: salary,
        weeklyPay: weeklyPay > 0 ? weeklyPay : salary / 52,
      );

      final statutory = CalculationService.calculateUKRedundancy(details);
      final statutoryRedundancy = statutory.lineItems
          .where((i) => i.label == 'Statutory Redundancy Pay')
          .fold<double>(0, (sum, i) => sum + i.amount);

      setState(() {
        _comparisonResult = _ComparisonResult(
          offerTotal: totalOffer,
          offerRedundancy: offerRedundancy,
          offerNotice: offerNotice,
          offerHoliday: offerHoliday,
          offerOther: offerOther,
          statutoryRedundancy: statutoryRedundancy,
          statutoryTotal: statutory.totalAmount,
          country: country,
        );
        _showComparison = true;
      });
    } else {
      // US - no statutory minimum, just show the offer
      setState(() {
        _comparisonResult = _ComparisonResult(
          offerTotal: totalOffer,
          offerRedundancy: offerRedundancy,
          offerNotice: offerNotice,
          offerHoliday: offerHoliday,
          offerOther: offerOther,
          statutoryRedundancy: 0,
          statutoryTotal: 0,
          country: country,
        );
        _showComparison = true;
      });
    }
  }

  double _parseAmount(String text) {
    return double.tryParse(text.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  Future<void> _selectDate(
    String title,
    DateTime? initial,
    void Function(DateTime) onSelect,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: title,
    );
    if (picked != null) {
      setState(() => onSelect(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(countryProvider);

    if (!ref.watch(isProProvider)) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.offerComparison)),
        body: ProTeaser(
          title: AppStrings.offerComparison,
          pitch: 'Put the employer\'s offer next to what the law says you are '
              'owed, line by line, so you can see whether it is short before '
              'you sign anything.',
          bullets: const [
            'Your offer against the statutory minimum, item by item',
            'Flags any line that falls below the legal floor',
            'A total difference figure to take into negotiation',
          ],
          preview: _SampleComparison(country: country),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.offerComparison),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: CountrySelector()),
            const SizedBox(height: 24),

            // Your offer section
            Text(
              'Enter Your Offer',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _AmountField(
                      controller: _offerRedundancyController,
                      label: 'Redundancy/Severance Pay',
                      country: country,
                    ),
                    const SizedBox(height: 12),
                    _AmountField(
                      controller: _offerNoticeController,
                      label: 'Pay in Lieu of Notice',
                      country: country,
                    ),
                    const SizedBox(height: 12),
                    _AmountField(
                      controller: _offerHolidayController,
                      label: 'Holiday/PTO Pay',
                      country: country,
                    ),
                    const SizedBox(height: 12),
                    _AmountField(
                      controller: _offerOtherController,
                      label: 'Other (bonus, etc.)',
                      country: country,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // UK: Need employment details to calculate statutory
            if (country == Country.uk) ...[
              Text(
                'Your Employment Details',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Needed to calculate your statutory minimum',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _DateField(
                        label: 'Date of Birth',
                        value: _dateOfBirth,
                        onTap: () => _selectDate(
                          'Your date of birth',
                          _dateOfBirth,
                          (d) => _dateOfBirth = d,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _DateField(
                        label: 'Employment Start Date',
                        value: _startDate,
                        onTap: () => _selectDate(
                          'When did you start?',
                          _startDate,
                          (d) => _startDate = d,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _AmountField(
                        controller: _salaryController,
                        label: 'Annual Salary',
                        country: country,
                        onChanged: (v) {
                          final salary = _parseAmount(v);
                          _weeklyPayController.text =
                              (salary / 52).toStringAsFixed(2);
                        },
                      ),
                      const SizedBox(height: 12),
                      _AmountField(
                        controller: _weeklyPayController,
                        label: 'Weekly Pay',
                        country: country,
                        helper:
                            'Capped at £${StatutoryRates.ukWeeklyPayCap.toStringAsFixed(0)}',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              const InfoCard(
                message: 'The US has no statutory severance minimum. '
                    'Your offer will be displayed for reference.',
                type: InfoCardType.info,
              ),
              const SizedBox(height: 24),
            ],

            // Compare button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _compare,
                child: const Text(AppStrings.compare),
              ),
            ),
            const SizedBox(height: 24),

            // Results
            if (_showComparison && _comparisonResult != null)
              _ComparisonResults(result: _comparisonResult!),
          ],
        ),
      ),
    );
  }
}

class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.label,
    required this.country,
    this.helper,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final Country country;
  final String? helper;
  final void Function(String)? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixText: '${country.currencySymbol} ',
        helperText: helper,
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: onChanged,
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          value != null ? AppDateUtils.formatFull(value!) : 'Select date',
          style: TextStyle(
            color: value != null
                ? AppColors.textPrimary
                : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _ComparisonResult {
  const _ComparisonResult({
    required this.offerTotal,
    required this.offerRedundancy,
    required this.offerNotice,
    required this.offerHoliday,
    required this.offerOther,
    required this.statutoryRedundancy,
    required this.statutoryTotal,
    required this.country,
  });

  final double offerTotal;
  final double offerRedundancy;
  final double offerNotice;
  final double offerHoliday;
  final double offerOther;
  final double statutoryRedundancy;
  final double statutoryTotal;
  final Country country;

  double get difference => offerTotal - statutoryTotal;
  bool get meetsMinimum => offerRedundancy >= statutoryRedundancy;
}

class _ComparisonResults extends StatelessWidget {
  const _ComparisonResults({required this.result});

  final _ComparisonResult result;

  @override
  Widget build(BuildContext context) {
    final isUK = result.country == Country.uk;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comparison Results',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),

        // Summary cards
        Row(
          children: [
            Expanded(
              child: _ComparisonCard(
                title: 'Your Offer',
                amount: CurrencyFormatter.formatNoDecimals(
                  result.offerTotal,
                  result.country,
                ),
                color: AppColors.primary,
              ),
            ),
            if (isUK) ...[
              const SizedBox(width: 12),
              Expanded(
                child: _ComparisonCard(
                  title: 'Statutory Min',
                  amount: CurrencyFormatter.formatNoDecimals(
                    result.statutoryTotal,
                    result.country,
                  ),
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),

        // Status
        if (isUK) ...[
          _StatusBanner(result: result),
          const SizedBox(height: 16),
        ],

        // Breakdown
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offer Breakdown',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Divider(),
                _ComparisonLine(
                  label: 'Redundancy/Severance',
                  offer: result.offerRedundancy,
                  statutory: isUK ? result.statutoryRedundancy : null,
                  country: result.country,
                ),
                _ComparisonLine(
                  label: 'Notice Pay',
                  offer: result.offerNotice,
                  country: result.country,
                ),
                _ComparisonLine(
                  label: 'Holiday/PTO',
                  offer: result.offerHoliday,
                  country: result.country,
                ),
                if (result.offerOther > 0)
                  _ComparisonLine(
                    label: 'Other',
                    offer: result.offerOther,
                    country: result.country,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        const DisclaimerCard(
          message: AppStrings.calculatorDisclaimer,
        ),
      ],
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({
    required this.title,
    required this.amount,
    required this.color,
  });

  final String title;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.result});

  final _ComparisonResult result;

  @override
  Widget build(BuildContext context) {
    final isAbove = result.difference > 0;
    final isBelow = result.difference < 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isBelow
            ? AppColors.error.withValues(alpha: 0.1)
            : isAbove
                ? AppColors.success.withValues(alpha: 0.1)
                : AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isBelow
              ? AppColors.error.withValues(alpha: 0.3)
              : isAbove
                  ? AppColors.success.withValues(alpha: 0.3)
                  : AppColors.info.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isBelow
                ? Icons.warning
                : isAbove
                    ? Icons.check_circle
                    : Icons.info,
            color: isBelow
                ? AppColors.error
                : isAbove
                    ? AppColors.success
                    : AppColors.info,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBelow
                      ? AppStrings.belowMinimum
                      : isAbove
                          ? AppStrings.aboveMinimum
                          : AppStrings.meetsMinimum,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isBelow
                        ? AppColors.error
                        : isAbove
                            ? AppColors.success
                            : AppColors.info,
                  ),
                ),
                Text(
                  'Difference: ${CurrencyFormatter.format(result.difference.abs(), result.country)}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonLine extends StatelessWidget {
  const _ComparisonLine({
    required this.label,
    required this.offer,
    required this.country,
    this.statutory,
  });

  final String label;
  final double offer;
  final double? statutory;
  final Country country;

  @override
  Widget build(BuildContext context) {
    final isBelow = statutory != null && offer < statutory!;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(label),
          ),
          Expanded(
            child: Text(
              CurrencyFormatter.formatNoDecimals(offer, country),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isBelow ? AppColors.error : AppColors.textPrimary,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          if (statutory != null) ...[
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                CurrencyFormatter.formatNoDecimals(statutory!, country),
                style: TextStyle(
                  color: AppColors.textTertiary,
                ),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A worked example for the locked state.
///
/// Real numbers, not lorem ipsum: this is what someone is deciding whether to
/// pay for, so the sample shows the one thing the feature is for — an offer
/// that looks generous in total while one line sits under the statutory floor.
class _SampleComparison extends StatelessWidget {
  const _SampleComparison({required this.country});

  final Country country;

  static const _rows = <(String, double, double)>[
    ('Redundancy pay', 6800, 8261),
    ('Notice pay', 4200, 4200),
    ('Accrued holiday', 950, 950),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Example comparison',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(flex: 4, child: SizedBox()),
              Expanded(
                flex: 3,
                child: Text(
                  'Offer',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'Statutory',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const Divider(),
          for (final (label, offer, statutory) in _rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                        if (offer < statutory) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.warning_amber_rounded,
                              size: 15, color: AppColors.warning),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      CurrencyFormatter.formatNoDecimals(offer, country),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: offer < statutory
                            ? AppColors.negative
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      CurrencyFormatter.formatNoDecimals(statutory, country),
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const Divider(),
          const SizedBox(height: 6),
          const Text(
            'Redundancy pay is below the statutory minimum by 1,461.',
            style: TextStyle(fontSize: 13, color: AppColors.negative),
          ),
        ],
      ),
    );
  }
}
