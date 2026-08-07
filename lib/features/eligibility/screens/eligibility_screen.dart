import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/statutory_rates.dart';
import '../../../core/widgets/country_selector.dart';
import '../../../core/widgets/info_card.dart';
import '../../../core/widgets/source_link.dart';
import '../../../providers/country_provider.dart';
import '../../../models/country.dart';

class EligibilityScreen extends ConsumerStatefulWidget {
  const EligibilityScreen({super.key});

  @override
  ConsumerState<EligibilityScreen> createState() => _EligibilityScreenState();
}

class _EligibilityScreenState extends ConsumerState<EligibilityScreen> {
  // UK questions
  bool? _ukHasTwoYears;
  bool? _ukIsEmployee;
  bool? _ukGenuineRedundancy;

  // US questions
  bool? _usEmployerOver100;
  bool? _usLayoffOver50;
  bool? _usGot60DaysNotice;

  bool _showResults = false;

  void _checkEligibility() {
    setState(() {
      _showResults = true;
    });
  }

  void _reset() {
    setState(() {
      _ukHasTwoYears = null;
      _ukIsEmployee = null;
      _ukGenuineRedundancy = null;
      _usEmployerOver100 = null;
      _usLayoffOver50 = null;
      _usGot60DaysNotice = null;
      _showResults = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(countryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.eligibility),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: CountrySelector(onChanged: (_) => _reset())),
            const SizedBox(height: 24),

            Text(
              AppStrings.eligibilityIntro,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),

            if (country == Country.uk)
              _UKEligibilityQuestions(
                hasTwoYears: _ukHasTwoYears,
                isEmployee: _ukIsEmployee,
                genuineRedundancy: _ukGenuineRedundancy,
                onHasTwoYearsChanged: (v) =>
                    setState(() => _ukHasTwoYears = v),
                onIsEmployeeChanged: (v) =>
                    setState(() => _ukIsEmployee = v),
                onGenuineRedundancyChanged: (v) =>
                    setState(() => _ukGenuineRedundancy = v),
              )
            else
              _USEligibilityQuestions(
                employerOver100: _usEmployerOver100,
                layoffOver50: _usLayoffOver50,
                got60DaysNotice: _usGot60DaysNotice,
                onEmployerOver100Changed: (v) =>
                    setState(() => _usEmployerOver100 = v),
                onLayoffOver50Changed: (v) =>
                    setState(() => _usLayoffOver50 = v),
                onGot60DaysNoticeChanged: (v) =>
                    setState(() => _usGot60DaysNotice = v),
              ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _checkEligibility,
                child: const Text('Check Eligibility'),
              ),
            ),
            const SizedBox(height: 24),

            if (_showResults) ...[
              if (country == Country.uk)
                _UKResults(
                  hasTwoYears: _ukHasTwoYears,
                  isEmployee: _ukIsEmployee,
                  genuineRedundancy: _ukGenuineRedundancy,
                )
              else
                _USResults(
                  employerOver100: _usEmployerOver100,
                  layoffOver50: _usLayoffOver50,
                  got60DaysNotice: _usGot60DaysNotice,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UKEligibilityQuestions extends StatelessWidget {
  const _UKEligibilityQuestions({
    required this.hasTwoYears,
    required this.isEmployee,
    required this.genuineRedundancy,
    required this.onHasTwoYearsChanged,
    required this.onIsEmployeeChanged,
    required this.onGenuineRedundancyChanged,
  });

  final bool? hasTwoYears;
  final bool? isEmployee;
  final bool? genuineRedundancy;
  final void Function(bool?) onHasTwoYearsChanged;
  final void Function(bool?) onIsEmployeeChanged;
  final void Function(bool?) onGenuineRedundancyChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _QuestionCard(
          question:
              'Have you worked for your employer for at least 2 continuous years?',
          value: hasTwoYears,
          onChanged: onHasTwoYearsChanged,
        ),
        const SizedBox(height: 12),
        _QuestionCard(
          question:
              'Are you an employee (not a contractor or agency worker)?',
          value: isEmployee,
          onChanged: onIsEmployeeChanged,
        ),
        const SizedBox(height: 12),
        _QuestionCard(
          question:
              'Is the redundancy genuine (role being eliminated, not performance)?',
          value: genuineRedundancy,
          onChanged: onGenuineRedundancyChanged,
        ),
      ],
    );
  }
}

class _USEligibilityQuestions extends StatelessWidget {
  const _USEligibilityQuestions({
    required this.employerOver100,
    required this.layoffOver50,
    required this.got60DaysNotice,
    required this.onEmployerOver100Changed,
    required this.onLayoffOver50Changed,
    required this.onGot60DaysNoticeChanged,
  });

  final bool? employerOver100;
  final bool? layoffOver50;
  final bool? got60DaysNotice;
  final void Function(bool?) onEmployerOver100Changed;
  final void Function(bool?) onLayoffOver50Changed;
  final void Function(bool?) onGot60DaysNoticeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoCard(
          message:
              'The WARN Act requires 60 days notice for mass layoffs at larger employers.',
          type: InfoCardType.info,
        ),
        const SizedBox(height: 16),
        _QuestionCard(
          question:
              'Does your employer have 100 or more full-time employees?',
          value: employerOver100,
          onChanged: onEmployerOver100Changed,
        ),
        const SizedBox(height: 12),
        _QuestionCard(
          question:
              'Are 50 or more employees being laid off at your location?',
          value: layoffOver50,
          onChanged: onLayoffOver50Changed,
        ),
        const SizedBox(height: 12),
        _QuestionCard(
          question: 'Did you receive at least 60 days advance notice?',
          value: got60DaysNotice,
          onChanged: onGot60DaysNoticeChanged,
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.value,
    required this.onChanged,
  });

  final String question;
  final bool? value;
  final void Function(bool?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _OptionButton(
                    label: 'Yes',
                    isSelected: value == true,
                    onTap: () => onChanged(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionButton(
                    label: 'No',
                    isSelected: value == false,
                    onTap: () => onChanged(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionButton(
                    label: 'Unsure',
                    isSelected: value == null,
                    onTap: () => onChanged(null),
                    isNeutral: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isNeutral = false,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isNeutral;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? (isNeutral
                ? AppColors.surfaceVariant
                : AppColors.primary.withValues(alpha: 0.1))
            : null,
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.textTertiary,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _UKResults extends StatelessWidget {
  const _UKResults({
    required this.hasTwoYears,
    required this.isEmployee,
    required this.genuineRedundancy,
  });

  final bool? hasTwoYears;
  final bool? isEmployee;
  final bool? genuineRedundancy;

  @override
  Widget build(BuildContext context) {
    final allYes =
        hasTwoYears == true && isEmployee == true && genuineRedundancy == true;
    final anyNo =
        hasTwoYears == false || isEmployee == false || genuineRedundancy == false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Results',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),

        if (allYes)
          const InfoCard(
            title: 'Likely Eligible',
            message:
                'Based on your answers, you may be eligible for statutory redundancy pay. '
                'Use the calculator to estimate your entitlement.',
            type: InfoCardType.success,
          )
        else if (anyNo)
          InfoCard(
            title: 'May Not Be Eligible',
            message: _getUKIneligibilityReason(),
            type: InfoCardType.warning,
          )
        else
          const InfoCard(
            title: 'Need More Information',
            message:
                'Please answer all questions to check your eligibility.',
            type: InfoCardType.info,
          ),
        const SizedBox(height: 16),

        SourcesSection(
          sources: [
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
      ],
    );
  }

  String _getUKIneligibilityReason() {
    final reasons = <String>[];

    if (hasTwoYears == false) {
      reasons.add(
          'You need at least 2 years continuous service for statutory redundancy pay');
    }
    if (isEmployee == false) {
      reasons.add(
          'Statutory redundancy pay applies to employees, not contractors');
    }
    if (genuineRedundancy == false) {
      reasons.add(
          'The situation must be a genuine redundancy (role elimination)');
    }

    return '${reasons.join('. ')}. However, you may still have other rights. '
        'Consider seeking advice.';
  }
}

class _USResults extends StatelessWidget {
  const _USResults({
    required this.employerOver100,
    required this.layoffOver50,
    required this.got60DaysNotice,
  });

  final bool? employerOver100;
  final bool? layoffOver50;
  final bool? got60DaysNotice;

  @override
  Widget build(BuildContext context) {
    final warnApplies = employerOver100 == true && layoffOver50 == true;
    final potentialViolation = warnApplies && got60DaysNotice == false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Results',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),

        if (potentialViolation)
          const InfoCard(
            title: 'Potential WARN Act Issue',
            message:
                'Based on your answers, the WARN Act may apply and you may not have '
                'received the required 60-day notice. You may be entitled to back pay '
                'and benefits. Consider consulting an employment attorney.\n\n'
                'One thing this check cannot see: below 500 people, a layoff only '
                'counts federally if it is also at least a third of the workforce at '
                'your site.',
            type: InfoCardType.warning,
          )
        else if (warnApplies && got60DaysNotice == true)
          const InfoCard(
            title: 'WARN Act Requirements Met',
            message:
                'Based on your answers, the WARN Act applies and proper notice was provided.',
            type: InfoCardType.success,
          )
        else if (!warnApplies &&
            (employerOver100 == false || layoffOver50 == false))
          const InfoCard(
            title: 'WARN Act May Not Apply',
            message:
                'Based on your answers, the federal WARN Act may not apply to your situation. '
                'Note: Some states have their own WARN Act requirements, often with '
                'lower thresholds and longer notice periods.',
            type: InfoCardType.info,
          )
        else
          const InfoCard(
            title: 'Need More Information',
            message:
                'Please answer all questions to check WARN Act applicability.',
            type: InfoCardType.info,
          ),
        const SizedBox(height: 16),

        const InfoCard(
          message:
              'Remember: The US has no federal law requiring severance pay. '
              'Any severance is typically based on company policy or negotiation.',
          type: InfoCardType.info,
        ),
        const SizedBox(height: 16),

        SourcesSection(
          sources: [
            SourceItem(
              label: 'WARN Act Information (DOL)',
              url: StatutoryRates.usWarnUrl,
            ),
          ],
        ),
      ],
    );
  }
}
