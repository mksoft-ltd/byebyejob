import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_info.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/statutory_rates.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/screenshot_seed.dart';
import '../../../core/widgets/info_card.dart';
import '../../../core/widgets/export_result_button.dart';
import '../../../core/widgets/result_card.dart';
import '../../../core/widgets/source_link.dart';
import '../../../models/country.dart';
import '../../../models/employment_details.dart';
import '../../../models/calculation_result.dart';
import '../../../services/calculation_service.dart';

enum NoticePeriodUnit { months, days }

class UKCalculatorForm extends ConsumerStatefulWidget {
  const UKCalculatorForm({super.key});

  @override
  ConsumerState<UKCalculatorForm> createState() => _UKCalculatorFormState();
}

class _UKCalculatorFormState extends ConsumerState<UKCalculatorForm> {
  final _formKey = GlobalKey<FormState>();

  DateTime? _startDate;
  DateTime? _redundancyDate;
  DateTime? _dateOfBirth;

  final _salaryController = TextEditingController();
  final _weeklyPayController = TextEditingController();
  final _holidayDaysController = TextEditingController(text: '0');
  final _noticeController = TextEditingController(text: '0');
  final _enhancedWeeksController = TextEditingController(text: '4.33');
  final _incomeToDateController = TextEditingController(text: '0');

  bool _hasEnhancedRedundancy = false;
  bool _incomeManuallyEdited = false;
  double _estimatedIncome = 0;
  NoticePeriodUnit _noticePeriodUnit = NoticePeriodUnit.months;
  CalculationResult? _result;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    if (AppInfo.screenshotMode) _seedForScreenshots();
  }

  /// Fills the form with the demo case and runs it, so the store screenshot
  /// shows a real breakdown rather than an empty form. Compiled out of release
  /// builds — see [AppInfo.screenshotMode].
  void _seedForScreenshots() {
    _startDate = ScreenshotSeed.startDate;
    _redundancyDate = ScreenshotSeed.redundancyDate;
    _dateOfBirth = ScreenshotSeed.dateOfBirth;
    _salaryController.text = ScreenshotSeed.annualSalary.toStringAsFixed(0);
    _weeklyPayController.text = ScreenshotSeed.weeklyPay.toStringAsFixed(0);
    _holidayDaysController.text = ScreenshotSeed.holidayDays.toStringAsFixed(0);
    _noticeController.text = '${ScreenshotSeed.noticeMonths}';
    _updateEstimatedIncome();
    // After the first frame: _calculate() calls setState, which initState
    // cannot.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _calculate();
    });
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _weeklyPayController.dispose();
    _holidayDaysController.dispose();
    _noticeController.dispose();
    _enhancedWeeksController.dispose();
    _incomeToDateController.dispose();
    super.dispose();
  }

  /// Takes the result off screen the moment an input it was computed from
  /// changes.
  ///
  /// Without this the figures below the Calculate button keep showing the old
  /// answer while the form above them says something else, and — because
  /// [ExportResultButton] holds the same stale [CalculationResult] — the Pro
  /// PDF export writes the superseded numbers into the document the user hands
  /// to HR or a solicitor. There is no visual cue that would tell them.
  void _invalidateResults() {
    if (_showResults) setState(() => _showResults = false);
  }

  /// Calculate estimated income earned this tax year based on salary and redundancy date
  void _updateEstimatedIncome() {
    if (_incomeManuallyEdited) return;

    final salary = double.tryParse(
            _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    if (salary <= 0) return;

    final endDate = _redundancyDate ?? DateTime.now();

    // UK tax year starts April 6th
    final taxYearStart = _getTaxYearStart(endDate);

    // Calculate days worked in this tax year
    final daysInTaxYear = endDate.difference(taxYearStart).inDays;
    if (daysInTaxYear <= 0) {
      _estimatedIncome = 0;
      _incomeToDateController.text = '0';
      return;
    }

    // Calculate proportional income (salary / 365 * days worked)
    _estimatedIncome = (salary / 365) * daysInTaxYear;
    _incomeToDateController.text = _estimatedIncome.round().toString();
  }

  /// Get the start of the current tax year (April 6th)
  DateTime _getTaxYearStart(DateTime date) {
    // Tax year runs April 6 to April 5
    if (date.month > 4 || (date.month == 4 && date.day >= 6)) {
      // We're in the tax year that started this calendar year
      return DateTime(date.year, 4, 6);
    } else {
      // We're in the tax year that started last calendar year
      return DateTime(date.year - 1, 4, 6);
    }
  }

  /// Get explanation text for how the estimate was calculated
  String _getEstimateExplanation() {
    final endDate = _redundancyDate ?? DateTime.now();
    final taxYearStart = _getTaxYearStart(endDate);
    final daysInTaxYear = endDate.difference(taxYearStart).inDays;
    final months = (daysInTaxYear / 30.44).round(); // Average days per month

    final salary = double.tryParse(
            _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    final formattedSalary = salary.round().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

    return 'Based on £$formattedSalary salary over ~$months months (${AppDateUtils.formatShort(taxYearStart)} to ${AppDateUtils.formatShort(endDate)})';
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null) {
      _showError('Please enter your employment start date');
      return;
    }
    if (_dateOfBirth == null) {
      _showError('Please enter your date of birth');
      return;
    }

    final salary = double.tryParse(
            _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    final weeklyPay = double.tryParse(
            _weeklyPayController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        salary / 52;
    final holidayDays =
        double.tryParse(_holidayDaysController.text) ?? 0;

    // Convert notice period to days
    final noticeValue = int.tryParse(_noticeController.text) ?? 0;
    final noticeDays = _noticePeriodUnit == NoticePeriodUnit.months
        ? (noticeValue * 30.44).round() // Average days per month
        : noticeValue;

    final details = EmploymentDetails(
      country: Country.uk,
      startDate: _startDate!,
      redundancyDate: _redundancyDate,
      dateOfBirth: _dateOfBirth,
      annualSalary: salary,
      weeklyPay: weeklyPay,
      accruedHolidayDays: holidayDays,
      contractualNoticeDays: noticeDays,
    );

    // Parse enhanced redundancy weeks (if enabled)
    double? enhancedWeeks;
    if (_hasEnhancedRedundancy) {
      enhancedWeeks = double.tryParse(_enhancedWeeksController.text) ?? 0;
    }

    // Parse income earned this tax year
    final incomeToDate = double.tryParse(
            _incomeToDateController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    setState(() {
      _result = CalculationService.calculateUKRedundancy(
        details,
        enhancedWeeksPerYear: enhancedWeeks,
        incomeToDate: incomeToDate,
      );
      _showResults = true;
    });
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
      setState(() {
        onSelect(picked);
        _showResults = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            AppStrings.ukCalculator,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.enterDetails,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 24),

          // Date of Birth
          _DateField(
            label: AppStrings.dateOfBirth,
            value: _dateOfBirth,
            onTap: () => _selectDate(
              'Select your date of birth',
              _dateOfBirth,
              (d) => _dateOfBirth = d,
            ),
          ),
          const SizedBox(height: 16),

          // Start Date
          _DateField(
            label: AppStrings.startDate,
            value: _startDate,
            onTap: () => _selectDate(
              'When did you start this job?',
              _startDate,
              (d) => _startDate = d,
            ),
          ),
          const SizedBox(height: 16),

          // Redundancy Date
          _DateField(
            label: '${AppStrings.redundancyDate} (optional)',
            value: _redundancyDate,
            onTap: () => _selectDate(
              'Expected redundancy date',
              _redundancyDate,
              (d) {
                _redundancyDate = d;
                _updateEstimatedIncome();
              },
            ),
          ),
          const SizedBox(height: 16),

          // Annual Salary
          TextFormField(
            controller: _salaryController,
            decoration: const InputDecoration(
              labelText: AppStrings.annualSalary,
              prefixText: '£ ',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Required' : null,
            onChanged: (v) {
              // Auto-calculate weekly pay
              final salary = double.tryParse(v) ?? 0;
              _weeklyPayController.text = (salary / 52).toStringAsFixed(2);
              // Auto-calculate estimated income
              _updateEstimatedIncome();
              _invalidateResults();
            },
          ),
          const SizedBox(height: 16),

          // Weekly Pay
          TextFormField(
            controller: _weeklyPayController,
            decoration: InputDecoration(
              labelText: AppStrings.weeklyPay,
              prefixText: '£ ',
              helperText:
                  'Capped at £${StatutoryRates.ukWeeklyPayCap.toStringAsFixed(0)} for statutory calculations',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _invalidateResults(),
          ),
          const SizedBox(height: 16),

          // Accrued Holiday
          TextFormField(
            controller: _holidayDaysController,
            decoration: const InputDecoration(
              labelText: AppStrings.accruedHoliday,
              suffixText: 'days',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _invalidateResults(),
          ),
          const SizedBox(height: 16),

          // Contractual Notice
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.noticePeriod,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _noticeController,
                      decoration: InputDecoration(
                        hintText: '0',
                        helperText: 'Leave as 0 for statutory',
                        suffixText: _noticePeriodUnit == NoticePeriodUnit.months
                            ? 'months'
                            : 'days',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => _invalidateResults(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: SegmentedButton<NoticePeriodUnit>(
                      segments: const [
                        ButtonSegment(
                          value: NoticePeriodUnit.months,
                          label: Text('Months'),
                        ),
                        ButtonSegment(
                          value: NoticePeriodUnit.days,
                          label: Text('Days'),
                        ),
                      ],
                      selected: {_noticePeriodUnit},
                      onSelectionChanged: (selected) {
                        setState(() {
                          _noticePeriodUnit = selected.first;
                          _showResults = false;
                        });
                      },
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Enhanced Redundancy Section
          Card(
            color: _hasEnhancedRedundancy
                ? AppColors.primary.withAlpha(15)
                : AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Company Enhanced Redundancy',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Add if your company offers more than statutory',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _hasEnhancedRedundancy,
                        onChanged: (v) => setState(() {
                          _hasEnhancedRedundancy = v;
                          _showResults = false;
                        }),
                      ),
                    ],
                  ),
                  if (_hasEnhancedRedundancy) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _enhancedWeeksController,
                      decoration: const InputDecoration(
                        labelText: 'Weeks per year of service',
                        helperText: 'e.g., 4.33 weeks = 1 month per year',
                        suffixText: 'weeks',
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _invalidateResults(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _QuickSelectChip(
                          label: '1 week',
                          onTap: () => setState(() {
                            _enhancedWeeksController.text = '1';
                            _showResults = false;
                          }),
                        ),
                        const SizedBox(width: 8),
                        _QuickSelectChip(
                          label: '2 weeks',
                          onTap: () => setState(() {
                            _enhancedWeeksController.text = '2';
                            _showResults = false;
                          }),
                        ),
                        const SizedBox(width: 8),
                        _QuickSelectChip(
                          label: '1 month',
                          onTap: () => setState(() {
                            _enhancedWeeksController.text = '4.33';
                            _showResults = false;
                          }),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Tax Calculation Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calculate,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Accurate Tax Calculation',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      if (_estimatedIncome > 0 && !_incomeManuallyEdited)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withAlpha(25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Auto-estimated',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _estimatedIncome > 0 && !_incomeManuallyEdited
                        ? 'We\'ve estimated your earnings based on your salary and redundancy date. Adjust if needed.'
                        : 'Enter your earnings this tax year (April 6th onwards) for accurate take-home pay.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Estimated income display (when auto-calculated)
                  if (_estimatedIncome > 0 && !_incomeManuallyEdited) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withAlpha(15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.accent.withAlpha(50),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                size: 16,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Estimated income this tax year',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '£${_estimatedIncome.round().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getEstimateExplanation(),
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _incomeManuallyEdited = true;
                                    });
                                  },
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text('Adjust'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    // User confirms the estimate - keep it as is
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('Income estimate confirmed'),
                                        backgroundColor: AppColors.success,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.check, size: 16),
                                  label: const Text('Confirm'),
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Manual input field
                    TextFormField(
                      controller: _incomeToDateController,
                      decoration: InputDecoration(
                        labelText: 'Gross income earned this tax year',
                        prefixText: '£ ',
                        helperText: 'Your earnings from 6 April to your redundancy date',
                        suffixIcon: _incomeManuallyEdited
                            ? IconButton(
                                icon: const Icon(Icons.refresh),
                                tooltip: 'Reset to estimate',
                                onPressed: () {
                                  setState(() {
                                    _incomeManuallyEdited = false;
                                    _updateEstimatedIncome();
                                  });
                                },
                              )
                            : null,
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) {
                        setState(() {
                          _incomeManuallyEdited = true;
                          _showResults = false;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Calculate Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _calculate,
              child: const Text(AppStrings.calculate),
            ),
          ),
          const SizedBox(height: 24),

          // Results
          if (_showResults && _result != null) ...[
            _ResultsSection(result: _result!),
          ],
        ],
      ),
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

class _ResultsSection extends StatelessWidget {
  const _ResultsSection({required this.result});

  final CalculationResult result;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.yourEstimate,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),

        // Comparison card (only shown when enhanced redundancy is enabled)
        if (result.hasEnhancedComparison) ...[
          _ComparisonCard(result: result),
          const SizedBox(height: 16),
        ],

        // Gross and Net totals
        Row(
          children: [
            Expanded(
              child: ResultCard(
                title: 'Gross Total',
                amount: CurrencyFormatter.formatNoDecimals(
                  result.totalAmount,
                  result.country,
                ),
                subtitle: 'Before tax',
                icon: Icons.payments,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ResultCard(
                title: 'Net Total',
                amount: CurrencyFormatter.formatNoDecimals(
                  result.netAmount,
                  result.country,
                ),
                subtitle: 'Est. take home',
                icon: Icons.account_balance_wallet,
                isHighlighted: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Tax breakdown
        _DetailedTaxBreakdown(result: result),
        const SizedBox(height: 24),

        // Breakdown
        Text(
          AppStrings.breakdown,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ...result.lineItems.map((item) => BreakdownLineItem(
                      label: item.label,
                      amount: CurrencyFormatter.format(
                        item.amount,
                        result.country,
                      ),
                      description: item.description,
                      taxNote: _getTaxNoteForItem(item),
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Notes
        if (result.notes != null)
          InfoCard(
            message: result.notes!,
            type: InfoCardType.info,
          ),
        const SizedBox(height: 16),

        // Export
        ExportResultButton(result: result),
        const SizedBox(height: 16),

        // Disclaimer
        const DisclaimerCard(
          message: AppStrings.calculatorDisclaimer,
        ),
        const SizedBox(height: 16),

        // Sources
        SourcesSection(
          sources: [
            SourceItem(
              label: 'Calculate your redundancy pay (GOV.UK)',
              url: StatutoryRates.ukSourceUrl,
            ),
            SourceItem(
              label: 'Redundancy: your rights (GOV.UK)',
              url: StatutoryRates.ukRightsUrl,
            ),
            SourceItem(
              label: 'ACAS redundancy guidance',
              url: StatutoryRates.acasUrl,
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  /// Get appropriate tax note for each line item
  String? _getTaxNoteForItem(CalculationLineItem item) {
    final label = item.label.toLowerCase();

    if (label.contains('redundancy')) {
      // Redundancy pay - first £30k is tax-free
      return 'First £30k tax-free';
    } else if (label.contains('notice') || label.contains('holiday')) {
      // Notice pay and holiday pay are fully taxable
      return 'Taxable';
    }

    // For other items, use the isTaxFree flag
    return item.isTaxFree ? 'Tax-free' : 'Taxable';
  }
}

class _ComparisonCard extends StatelessWidget {
  const _ComparisonCard({required this.result});

  final CalculationResult result;

  @override
  Widget build(BuildContext context) {
    final isEnhancedBetter =
        result.enhancedRedundancyAmount > result.statutoryRedundancyAmount;

    return Card(
      color: AppColors.primary.withAlpha(15),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.compare_arrows,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Redundancy Pay Comparison',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _ComparisonItem(
                    label: 'Statutory',
                    amount: CurrencyFormatter.formatNoDecimals(
                      result.statutoryRedundancyAmount,
                      result.country,
                    ),
                    isHigher: !isEnhancedBetter,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'vs',
                    style: TextStyle(color: AppColors.textTertiary),
                  ),
                ),
                Expanded(
                  child: _ComparisonItem(
                    label: 'Enhanced',
                    amount: CurrencyFormatter.formatNoDecimals(
                      result.enhancedRedundancyAmount,
                      result.country,
                    ),
                    isHigher: isEnhancedBetter,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withAlpha(25),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.arrow_forward,
                    size: 16,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEnhancedBetter
                          ? 'You receive: Enhanced (${CurrencyFormatter.formatNoDecimals(result.enhancedRedundancyAmount, result.country)})'
                          : 'You receive: Statutory (${CurrencyFormatter.formatNoDecimals(result.statutoryRedundancyAmount, result.country)})',
                      style: TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonItem extends StatelessWidget {
  const _ComparisonItem({
    required this.label,
    required this.amount,
    required this.isHigher,
  });

  final String label;
  final String amount;
  final bool isHigher;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHigher ? AppColors.success.withAlpha(25) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isHigher ? AppColors.success : AppColors.surfaceVariant,
          width: isHigher ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isHigher ? AppColors.success : AppColors.textPrimary,
            ),
          ),
          if (isHigher) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'HIGHER',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TaxBreakdownRow extends StatelessWidget {
  const _TaxBreakdownRow({
    required this.label,
    required this.amount,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String amount;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          amount,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _QuickSelectChip extends StatelessWidget {
  const _QuickSelectChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: AppColors.primary,
        ),
      ),
      backgroundColor: AppColors.primary.withAlpha(25),
      side: BorderSide.none,
      onPressed: onTap,
    );
  }
}

class _DetailedTaxBreakdown extends StatelessWidget {
  const _DetailedTaxBreakdown({required this.result});

  final CalculationResult result;

  @override
  Widget build(BuildContext context) {
    final taxBreakdown = result.taxBreakdown;
    final hasTaxBreakdown = taxBreakdown != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tax & Deductions',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Tax-free redundancy
            _TaxBreakdownRow(
              label: 'Tax-free redundancy (first £30k)',
              amount: CurrencyFormatter.formatNoDecimals(
                result.taxFreeAmount,
                result.country,
              ),
              icon: Icons.check_circle,
              iconColor: AppColors.success,
            ),
            const SizedBox(height: 8),

            // Taxable amount
            _TaxBreakdownRow(
              label: 'Taxable amount',
              amount: CurrencyFormatter.formatNoDecimals(
                result.taxableAmount,
                result.country,
              ),
              icon: Icons.account_balance,
              iconColor: AppColors.textSecondary,
            ),

            if (hasTaxBreakdown) ...[
              const Divider(height: 24),

              // Income tax breakdown by band
              if (taxBreakdown.incomeToDate > 0) ...[
                Text(
                  'Based on £${taxBreakdown.incomeToDate.toStringAsFixed(0)} already earned this tax year',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 12),
              ],

              Text(
                'Income Tax',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),

              if (taxBreakdown.incomeInBasicBand > 0)
                _TaxBandRow(
                  band: 'Basic rate (20%)',
                  income: taxBreakdown.incomeInBasicBand,
                  tax: taxBreakdown.taxAtBasicRate,
                  country: result.country,
                ),
              if (taxBreakdown.incomeInHigherBand > 0)
                _TaxBandRow(
                  band: 'Higher rate (40%)',
                  income: taxBreakdown.incomeInHigherBand,
                  tax: taxBreakdown.taxAtHigherRate,
                  country: result.country,
                ),
              if (taxBreakdown.incomeInAdditionalBand > 0)
                _TaxBandRow(
                  band: 'Additional rate (45%)',
                  income: taxBreakdown.incomeInAdditionalBand,
                  tax: taxBreakdown.taxAtAdditionalRate,
                  country: result.country,
                ),

              const SizedBox(height: 8),
              _TaxBreakdownRow(
                label: 'Total Income Tax',
                amount: '- ${CurrencyFormatter.formatNoDecimals(
                  taxBreakdown.totalIncomeTax,
                  result.country,
                )}',
                icon: Icons.remove_circle_outline,
                iconColor: AppColors.error,
              ),

              if (taxBreakdown.nationalInsurance > 0) ...[
                const SizedBox(height: 12),
                Text(
                  'National Insurance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _TaxBreakdownRow(
                  label: 'NI on notice/holiday pay',
                  amount: '- ${CurrencyFormatter.formatNoDecimals(
                    taxBreakdown.nationalInsurance,
                    result.country,
                  )}',
                  icon: Icons.remove_circle_outline,
                  iconColor: AppColors.error,
                ),
                const SizedBox(height: 4),
                Text(
                  'Redundancy pay over £30k is not subject to NI',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],

              const Divider(height: 24),

              // Total deductions
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withAlpha(15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Deductions',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                    Text(
                      '- ${CurrencyFormatter.formatNoDecimals(
                        taxBreakdown.totalDeductions,
                        result.country,
                      )}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              const Divider(height: 24),
              _TaxBreakdownRow(
                label: 'Estimated tax (20%)',
                amount: '- ${CurrencyFormatter.formatNoDecimals(
                  result.estimatedTax,
                  result.country,
                )}',
                icon: Icons.remove_circle,
                iconColor: AppColors.error,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TaxBandRow extends StatelessWidget {
  const _TaxBandRow({
    required this.band,
    required this.income,
    required this.tax,
    required this.country,
  });

  final String band;
  final double income;
  final double tax;
  final Country country;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const SizedBox(width: 24),
          Expanded(
            child: Text(
              '$band on ${CurrencyFormatter.formatNoDecimals(income, country)}',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            CurrencyFormatter.formatNoDecimals(tax, country),
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
