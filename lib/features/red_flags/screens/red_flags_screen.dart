import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/country_selector.dart';
import '../../../providers/country_provider.dart';
import '../data/red_flag_questions.dart';

class RedFlagsScreen extends ConsumerStatefulWidget {
  const RedFlagsScreen({super.key});

  @override
  ConsumerState<RedFlagsScreen> createState() => _RedFlagsScreenState();
}

class _RedFlagsScreenState extends ConsumerState<RedFlagsScreen> {
  final Map<String, bool?> _answers = {};
  bool _showResults = false;

  void _analyzeFlags() {
    setState(() => _showResults = true);
  }

  void _reset() {
    setState(() {
      _answers.clear();
      _showResults = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(countryProvider);
    final questions = RedFlagQuestions.getQuestions(country);

    // Calculate red flags - questions where the answer triggers a flag
    final flaggedQuestions = questions.where((q) {
      final answer = _answers[q.id];
      if (answer == null) return false;
      return answer == q.flagIfYes;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.redFlags),
      ),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.surface,
            child: Column(
              children: [
                Center(child: CountrySelector(onChanged: (_) => _reset())),
                const SizedBox(height: 16),
                Text(
                  AppStrings.redFlagsIntro,
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Questions
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length + 1,
              itemBuilder: (context, index) {
                if (index == questions.length) {
                  // Analyze button
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: ElevatedButton(
                      onPressed: _analyzeFlags,
                      child: const Text('Analyze'),
                    ),
                  );
                }

                final question = questions[index];
                return _RedFlagQuestionCard(
                  question: question,
                  answer: _answers[question.id],
                  onChanged: (value) {
                    setState(() {
                      _answers[question.id] = value;
                      _showResults = false;
                    });
                  },
                );
              },
            ),
          ),

          // Results
          if (_showResults)
            Container(
              padding: const EdgeInsets.all(16),
              color: flaggedQuestions.isEmpty
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.warning.withValues(alpha: 0.1),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        flaggedQuestions.isEmpty
                            ? Icons.check_circle
                            : Icons.warning,
                        color: flaggedQuestions.isEmpty
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          flaggedQuestions.isEmpty
                              ? AppStrings.noRedFlags
                              : '${flaggedQuestions.length} ${AppStrings.potentialConcerns}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: flaggedQuestions.isEmpty
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (flaggedQuestions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => _showFlagDetails(flaggedQuestions),
                      child: const Text('View details'),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showFlagDetails(List<RedFlagQuestion> flags) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textTertiary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Potential Concerns',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: flags.length,
                itemBuilder: (context, index) {
                  final flag = flags[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getSeverityColor(flag.severity),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  flag.severity.name.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            flag.concern,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            flag.advice,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getSeverityColor(RedFlagSeverity severity) {
    switch (severity) {
      case RedFlagSeverity.low:
        return AppColors.severityLow;
      case RedFlagSeverity.medium:
        return AppColors.severityMedium;
      case RedFlagSeverity.high:
        return AppColors.severityHigh;
    }
  }
}

class _RedFlagQuestionCard extends StatelessWidget {
  const _RedFlagQuestionCard({
    required this.question,
    required this.answer,
    required this.onChanged,
  });

  final RedFlagQuestion question;
  final bool? answer;
  final void Function(bool?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.question,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _OptionButton(
                    label: 'Yes',
                    isSelected: answer == true,
                    isFlag: question.flagIfYes,
                    onTap: () => onChanged(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OptionButton(
                    label: 'No',
                    isSelected: answer == false,
                    isFlag: !question.flagIfYes,
                    onTap: () => onChanged(false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onChanged(null),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: answer == null
                          ? AppColors.surfaceVariant
                          : null,
                      side: BorderSide(
                        color: answer == null
                            ? AppColors.primary
                            : AppColors.textTertiary,
                      ),
                    ),
                    child: Text(
                      'N/A',
                      style: TextStyle(
                        color: answer == null
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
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
    required this.isFlag,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isFlag;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final showWarning = isSelected && isFlag;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected
            ? (showWarning
                ? AppColors.warning.withValues(alpha: 0.1)
                : AppColors.primary.withValues(alpha: 0.1))
            : null,
        side: BorderSide(
          color: isSelected
              ? (showWarning ? AppColors.warning : AppColors.primary)
              : AppColors.textTertiary,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showWarning) ...[
            Icon(
              Icons.flag,
              size: 14,
              color: AppColors.warning,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? (showWarning ? AppColors.warning : AppColors.primary)
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
