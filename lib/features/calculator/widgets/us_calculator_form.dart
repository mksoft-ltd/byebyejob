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

class USCalculatorForm extends ConsumerStatefulWidget {
  const USCalculatorForm({super.key});

  @override
  ConsumerState<USCalculatorForm> createState() => _USCalculatorFormState();
}

enum USFilingStatus { single, married, hoh }

class _USCalculatorFormState extends ConsumerState<USCalculatorForm> {
  final _formKey = GlobalKey<FormState>();

  DateTime? _startDate;
  DateTime? _redundancyDate;

  final _salaryController = TextEditingController();
  final _weeklyPayController = TextEditingController();
  final _ptoController = TextEditingController(text: '0');
  final _bonusController = TextEditingController(text: '0');
  final _incomeToDateController = TextEditingController(text: '0');

  // Severance options
  String _severanceType = 'formula';
  final _severanceWeeksController = TextEditingController(text: '1');
  final _flatAmountController = TextEditingController();

  // Tax options
  USFilingStatus _filingStatus = USFilingStatus.single;
  bool _incomeManuallyEdited = false;
  double _estimatedIncome = 0;

  CalculationResult? _result;
  bool _showResults = false;

  @override
  void initState() {
    super.initState();
    if (AppInfo.screenshotMode) _seedForScreenshots();
  }

  /// Fills the form with the demo case and runs it, so the store screenshot
  /// shows a real severance estimate rather than an empty form. Compiled out of
  /// release builds — see [AppInfo.screenshotMode].
  ///
  /// The UK form has had this since stage 1; without the same here, the `05_us`
  /// capture step had to drive the form by hand — six field taps and two date
  /// pickers on a real device — and never reached a result.
  void _seedForScreenshots() {
    _startDate = ScreenshotSeed.startDate;
    _redundancyDate = ScreenshotSeed.redundancyDate;
    _salaryController.text = ScreenshotSeed.usAnnualSalary.toStringAsFixed(0);
    _weeklyPayController.text =
        (ScreenshotSeed.usAnnualSalary / 52).toStringAsFixed(2);
    _ptoController.text = ScreenshotSeed.usPtoDays.toStringAsFixed(0);
    _severanceWeeksController.text =
        ScreenshotSeed.usSeveranceWeeksPerYear.toStringAsFixed(0);
    _updateEstimatedIncome();
    // After the first frame: _calculate() calls setState, which initState
    // cannot.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _calculate();
    });
  }

  /// Takes the result off screen the moment an input it was computed from
  /// changes — see the UK form for why this matters to the Pro PDF export.
  void _invalidateResults() {
    if (_showResults) setState(() => _showResults = false);
  }

  @override
  void dispose() {
    _salaryController.dispose();
    _weeklyPayController.dispose();
    _ptoController.dispose();
    _bonusController.dispose();
    _severanceWeeksController.dispose();
    _flatAmountController.dispose();
    _incomeToDateController.dispose();
    super.dispose();
  }

  /// Calculate estimated income earned this year based on salary and termination date
  void _updateEstimatedIncome() {
    if (_incomeManuallyEdited) return;

    final salary = double.tryParse(
            _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    if (salary <= 0) return;

    final endDate = _redundancyDate ?? DateTime.now();

    // US tax year is calendar year (Jan 1 - Dec 31)
    final taxYearStart = DateTime(endDate.year, 1, 1);

    // Calculate days worked this year
    final daysInYear = endDate.difference(taxYearStart).inDays;
    if (daysInYear <= 0) {
      _estimatedIncome = 0;
      _incomeToDateController.text = '0';
      return;
    }

    // Calculate proportional income
    _estimatedIncome = (salary / 365) * daysInYear;
    _incomeToDateController.text = _estimatedIncome.round().toString();
  }

  String _getEstimateExplanation() {
    final endDate = _redundancyDate ?? DateTime.now();
    final taxYearStart = DateTime(endDate.year, 1, 1);
    final daysInYear = endDate.difference(taxYearStart).inDays;
    final months = (daysInYear / 30.44).round();

    final salary = double.tryParse(
            _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    final formattedSalary = salary.round().toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

    return 'Based on \$$formattedSalary salary over ~$months months (Jan 1 to ${AppDateUtils.formatShort(endDate)})';
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null) {
      _showError('Please enter your employment start date');
      return;
    }

    final salary = double.tryParse(
            _salaryController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
    final weeklyPay = double.tryParse(
            _weeklyPayController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        salary / 52;
    final ptoDays = double.tryParse(_ptoController.text) ?? 0;
    final bonus = double.tryParse(
            _bonusController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    final details = EmploymentDetails(
      country: Country.us,
      startDate: _startDate!,
      redundancyDate: _redundancyDate,
      annualSalary: salary,
      weeklyPay: weeklyPay,
      unusedPTODays: ptoDays,
      pendingBonus: bonus,
    );

    double? severanceWeeks;
    double? flatAmount;

    if (_severanceType == 'formula') {
      severanceWeeks = double.tryParse(_severanceWeeksController.text);
    } else if (_severanceType == 'flat') {
      flatAmount = double.tryParse(
          _flatAmountController.text.replaceAll(RegExp(r'[^0-9.]'), ''));
    }

    final incomeToDate = double.tryParse(
            _incomeToDateController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;

    String filingStatus;
    switch (_filingStatus) {
      case USFilingStatus.single:
        filingStatus = 'single';
        break;
      case USFilingStatus.married:
        filingStatus = 'married';
        break;
      case USFilingStatus.hoh:
        filingStatus = 'hoh';
        break;
    }

    setState(() {
      _result = CalculationService.calculateUSSeverance(
        details,
        severanceWeeksPerYear: severanceWeeks,
        flatSeveranceAmount: flatAmount,
        filingStatus: filingStatus,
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
        _updateEstimatedIncome();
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
            AppStrings.usCalculator,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.enterDetails,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 16),

          // Info about US severance
          const InfoCard(
            message:
                'Unlike the UK, the US has no statutory severance requirement. '
                'Severance is typically based on company policy or negotiation.',
            type: InfoCardType.info,
          ),
          const SizedBox(height: 24),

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

          // Expected Last Date
          _DateField(
            label: 'Expected Last Day (optional)',
            value: _redundancyDate,
            onTap: () => _selectDate(
              'Expected last day',
              _redundancyDate,
              (d) => _redundancyDate = d,
            ),
          ),
          const SizedBox(height: 16),

          // Annual Salary
          TextFormField(
            controller: _salaryController,
            decoration: const InputDecoration(
              labelText: AppStrings.annualSalary,
              prefixText: '\$ ',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (v) =>
                (v == null || v.isEmpty) ? 'Required' : null,
            onChanged: (v) {
              final salary = double.tryParse(v) ?? 0;
              _weeklyPayController.text = (salary / 52).toStringAsFixed(2);
              _updateEstimatedIncome();
              _invalidateResults();
            },
          ),
          const SizedBox(height: 16),

          // Weekly Pay
          TextFormField(
            controller: _weeklyPayController,
            decoration: const InputDecoration(
              labelText: AppStrings.weeklyPay,
              prefixText: '\$ ',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _invalidateResults(),
          ),
          const SizedBox(height: 24),

          // Severance section
          Text(
            'Severance Details',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),

          // Severance type selector
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'formula',
                label: Text('Weeks/Year'),
              ),
              ButtonSegment(
                value: 'flat',
                label: Text('Flat Amount'),
              ),
              ButtonSegment(
                value: 'none',
                label: Text('None'),
              ),
            ],
            selected: {_severanceType},
            onSelectionChanged: (v) {
              setState(() {
                _severanceType = v.first;
                _showResults = false;
              });
            },
          ),
          const SizedBox(height: 16),

          if (_severanceType == 'formula') ...[
            TextFormField(
              controller: _severanceWeeksController,
              decoration: const InputDecoration(
                labelText: 'Weeks per year of service',
                helperText: 'Common range: 1-2 weeks per year',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => _invalidateResults(),
            ),
          ] else if (_severanceType == 'flat') ...[
            TextFormField(
              controller: _flatAmountController,
              decoration: const InputDecoration(
                labelText: 'Total severance amount',
                prefixText: '\$ ',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => _invalidateResults(),
            ),
          ],
          const SizedBox(height: 24),

          // Additional components
          Text(
            'Additional Components',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),

          // Unused PTO
          TextFormField(
            controller: _ptoController,
            decoration: const InputDecoration(
              labelText: AppStrings.unusedPTO,
              suffixText: 'days',
              helperText: 'PTO payout requirements vary by state',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => _invalidateResults(),
          ),
          const SizedBox(height: 16),

          // Pending Bonus
          TextFormField(
            controller: _bonusController,
            decoration: const InputDecoration(
              labelText: AppStrings.pendingBonus,
              prefixText: '\$ ',
              helperText: 'Check your offer for bonus terms',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => _invalidateResults(),
          ),
          const SizedBox(height: 24),

          // Tax Calculation section
          Text(
            'Tax Calculation',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),

          // Filing Status
          Text(
            'Filing Status',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<USFilingStatus>(
            segments: const [
              ButtonSegment(
                value: USFilingStatus.single,
                label: Text('Single'),
              ),
              ButtonSegment(
                value: USFilingStatus.married,
                label: Text('Married'),
              ),
              ButtonSegment(
                value: USFilingStatus.hoh,
                label: Text('HOH'),
              ),
            ],
            selected: {_filingStatus},
            onSelectionChanged: (v) {
              setState(() {
                _filingStatus = v.first;
                _showResults = false;
              });
            },
          ),
          const SizedBox(height: 16),

          // Income to date section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Income Earned This Year',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(width: 8),
                      if (!_incomeManuallyEdited)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.info.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Auto-estimated',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: AppColors.info,
                                ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getEstimateExplanation(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _incomeToDateController,
                    decoration: const InputDecoration(
                      labelText: 'Gross income earned Jan 1 to termination',
                      prefixText: '\$ ',
                      helperText: 'Used to calculate accurate tax withholding',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (v) {
                      setState(() {
                        _incomeManuallyEdited = true;
                        _showResults = false;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (!_incomeManuallyEdited) ...[
                        OutlinedButton(
                          onPressed: () {
                            setState(() => _incomeManuallyEdited = true);
                          },
                          child: const Text('Adjust'),
                        ),
                      ] else ...[
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _incomeManuallyEdited = false;
                              _updateEstimatedIncome();
                            });
                          },
                          child: const Text('Reset to estimate'),
                        ),
                      ],
                    ],
                  ),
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

        // Gross and Net cards side by side
        Row(
          children: [
            Expanded(
              child: ResultCard(
                title: 'Gross Total',
                amount: CurrencyFormatter.formatNoDecimals(
                  result.totalAmount,
                  result.country,
                ),
                subtitle: 'Before taxes',
                isHighlighted: false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ResultCard(
                title: 'Estimated Net',
                amount: CurrencyFormatter.formatNoDecimals(
                  result.netAmount,
                  result.country,
                ),
                subtitle: 'Take-home pay',
                isHighlighted: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Tax summary card
        if (result.taxBreakdown != null)
          Card(
            color: AppColors.warning.withValues(alpha: 0.1),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.warning, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Estimated federal tax: ${CurrencyFormatter.formatNoDecimals(result.estimatedTax, result.country)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),

        // Breakdown
        if (result.lineItems.isNotEmpty) ...[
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
                        isTaxFree: item.isTaxFree,
                        taxNote: 'Taxable',
                      )),
                ],
              ),
            ),
          ),
        ] else ...[
          const InfoCard(
            message:
                'No severance components to calculate. Enter your severance details above.',
            type: InfoCardType.warning,
          ),
        ],
        const SizedBox(height: 24),

        // Detailed Tax Breakdown
        if (result.taxBreakdown != null) ...[
          _DetailedTaxBreakdown(breakdown: result.taxBreakdown!),
          const SizedBox(height: 16),
        ],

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
              label: 'WARN Act Information (DOL)',
              url: StatutoryRates.usWarnUrl,
            ),
            SourceItem(
              label: 'IRS Tax Brackets',
              url: StatutoryRates.usIrsUrl,
            ),
          ],
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _DetailedTaxBreakdown extends StatelessWidget {
  const _DetailedTaxBreakdown({required this.breakdown});

  final TaxBreakdown breakdown;

  String _getFilingStatusLabel(String status) {
    switch (status) {
      case 'married':
        return 'Married Filing Jointly';
      case 'hoh':
        return 'Head of Household';
      default:
        return 'Single';
    }
  }

  @override
  Widget build(BuildContext context) {
    final bracketRates = [10, 12, 22, 24, 32, 35, 37];

    return ExpansionTile(
      title: Text(
        'Tax Calculation Details',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      initiallyExpanded: false,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filing Status
              _TaxRow(
                label: 'Filing Status',
                value: _getFilingStatusLabel(breakdown.filingStatus),
                isHeader: true,
              ),
              const Divider(height: 24),

              // Income Summary
              Text(
                'Income Summary',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              _TaxRow(
                label: 'Income earned to date',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.incomeToDate, Country.us),
              ),
              _TaxRow(
                label: 'Severance & termination pay',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.redundancyTaxable, Country.us),
              ),
              _TaxRow(
                label: 'Total gross income',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.totalTaxableIncome, Country.us),
                isBold: true,
              ),
              const Divider(height: 24),

              // Deductions
              Text(
                'Deductions',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              _TaxRow(
                label: 'Standard deduction',
                value:
                    '-${CurrencyFormatter.formatNoDecimals(breakdown.standardDeduction, Country.us)}',
              ),
              _TaxRow(
                label: 'Taxable income',
                // `TaxBreakdown.totalTaxableIncome` is gross for the US path —
                // the engine fills it with income to date plus the severance,
                // before any deduction. Taking the deduction off here is what
                // makes this row agree with the bracket rows underneath, which
                // are worked out on exactly this figure.
                value: CurrencyFormatter.formatNoDecimals(
                    (breakdown.totalTaxableIncome - breakdown.standardDeduction)
                        .clamp(0.0, double.infinity),
                    Country.us),
                isBold: true,
              ),
              const Divider(height: 24),

              // Federal Tax by Bracket
              Text(
                'Federal Income Tax',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < breakdown.taxByBracket.length; i++)
                if (breakdown.taxByBracket[i] > 0)
                  _TaxRow(
                    label:
                        '${bracketRates[i]}% bracket (${CurrencyFormatter.formatNoDecimals(breakdown.incomeByBracket[i], Country.us)})',
                    value: CurrencyFormatter.formatNoDecimals(
                        breakdown.taxByBracket[i], Country.us),
                  ),
              _TaxRow(
                label: 'Federal income tax',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.totalIncomeTax, Country.us),
                isBold: true,
              ),
              const Divider(height: 24),

              // FICA Taxes
              Text(
                'FICA Taxes',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              _TaxRow(
                label: 'Social Security (6.2%)',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.socialSecurityTax, Country.us),
              ),
              _TaxRow(
                label: 'Medicare (1.45%)',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.medicareTax, Country.us),
              ),
              const Divider(height: 24),

              // Total
              _TaxRow(
                label: 'Total Estimated Tax',
                value: CurrencyFormatter.formatNoDecimals(
                    breakdown.totalDeductions, Country.us),
                isBold: true,
                isHighlighted: true,
              ),
              const SizedBox(height: 12),
              Text(
                'Note: This estimate includes federal taxes only. State and local taxes may also apply.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaxRow extends StatelessWidget {
  const _TaxRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.isHeader = false,
    this.isHighlighted = false,
  });

  final String label;
  final String value;
  final bool isBold;
  final bool isHeader;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: (isBold || isHeader) ? FontWeight.bold : null,
          color: isHighlighted ? AppColors.primary : null,
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: textStyle),
          ),
          Text(value, style: textStyle),
        ],
      ),
    );
  }
}
