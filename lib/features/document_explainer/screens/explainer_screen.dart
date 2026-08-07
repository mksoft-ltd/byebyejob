import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/info_card.dart';
import '../../../core/widgets/country_selector.dart';
import '../../../core/widgets/pro_gate.dart';
import '../../../providers/country_provider.dart';
import '../../../providers/entitlement_provider.dart';
import '../../../models/country.dart';
import '../data/clause_explanations.dart';

class ExplainerScreen extends ConsumerStatefulWidget {
  const ExplainerScreen({super.key});

  @override
  ConsumerState<ExplainerScreen> createState() => _ExplainerScreenState();
}

class _ExplainerScreenState extends ConsumerState<ExplainerScreen> {
  final _textController = TextEditingController();
  List<ClauseMatch>? _matches;
  bool _isAnalyzing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _analyzeDocument() {
    final country = ref.read(countryProvider);
    final text = _textController.text;

    if (text.isEmpty) return;

    setState(() => _isAnalyzing = true);

    // Simulate analysis delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _matches = ClauseExplanations.analyzeText(text, country);
          _isAnalyzing = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final country = ref.watch(countryProvider);

    if (!ref.watch(isProProvider)) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.explainDocument)),
        body: ProTeaser(
          title: AppStrings.explainDocument,
          pitch: 'Paste the text of a settlement agreement or redundancy '
              'letter and get the clauses that matter explained in plain '
              'English, with what to watch for in each.',
          bullets: const [
            'Finds the clauses that carry real consequences',
            'Tells you what each one commits you to',
            'Gives you the questions to put to HR before you sign',
          ],
          preview: _SampleClause(clause: ClauseExplanations.sampleClause(country)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.explainDocument),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: CountrySelector()),
            const SizedBox(height: 16),

            // Disclaimer
            const DisclaimerCard(message: AppStrings.documentDisclaimer),
            const SizedBox(height: 24),

            // Input section
            Text(
              'Paste your document text',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Paste text from a redundancy letter, settlement agreement, or severance offer',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _textController,
              maxLines: 10,
              decoration: const InputDecoration(
                hintText: 'Paste document text here...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isAnalyzing ? null : _analyzeDocument,
                child: _isAnalyzing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Analyze Document'),
              ),
            ),
            const SizedBox(height: 24),

            // Results
            if (_matches != null) ...[
              if (_matches!.isEmpty)
                const InfoCard(
                  message:
                      'No common clauses detected. This may be a standard letter '
                      'or the text format is different from what we recognize.',
                  type: InfoCardType.info,
                )
              else ...[
                _SummarySection(matches: _matches!),
                const SizedBox(height: 24),
                _KeyClausesSection(matches: _matches!),
                const SizedBox(height: 24),
                _QuestionsSection(matches: _matches!, country: country),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.matches});

  final List<ClauseMatch> matches;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.summarize, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              AppStrings.plainEnglish,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'This document appears to contain:',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                ...matches.map((match) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ', style: TextStyle(color: AppColors.primary)),
                          Expanded(
                            child: Text(match.clause.summary),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _KeyClausesSection extends StatelessWidget {
  const _KeyClausesSection({required this.matches});

  final List<ClauseMatch> matches;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.visibility, color: AppColors.warning),
            const SizedBox(width: 8),
            Text(
              AppStrings.keyClauses,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...matches.map((match) => Card(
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
                            color: _getImportanceColor(match.clause.importance),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            match.clause.importance.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            match.clause.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      match.clause.explanation,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    if (match.clause.watchFor.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Watch for:',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ...match.clause.watchFor.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.warning_amber,
                                  size: 14,
                                  color: AppColors.warning,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ],
                ),
              ),
            )),
      ],
    );
  }

  Color _getImportanceColor(ClauseImportance importance) {
    switch (importance) {
      case ClauseImportance.critical:
        return AppColors.severityHigh;
      case ClauseImportance.important:
        return AppColors.severityMedium;
      case ClauseImportance.informational:
        return AppColors.severityLow;
    }
  }
}

class _QuestionsSection extends StatelessWidget {
  const _QuestionsSection({
    required this.matches,
    required this.country,
  });

  final List<ClauseMatch> matches;
  final Country country;

  @override
  Widget build(BuildContext context) {
    final questions = matches
        .expand((m) => m.clause.questionsToAsk)
        .toSet()
        .toList();

    if (questions.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.help_outline, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              AppStrings.questionsToAsk,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consider asking your ${country == Country.uk ? "employer/HR" : "HR representative"}:',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ...questions.map((q) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 18,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(q)),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One real clause explanation, for the locked state — the genuine output of
/// the feature rather than a description of it.
class _SampleClause extends StatelessWidget {
  const _SampleClause({required this.clause});

  final DocumentClause clause;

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
          Row(
            children: [
              const Icon(Icons.gavel, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  clause.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            clause.summary,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            clause.explanation,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          if (clause.watchFor.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Watch for',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(height: 6),
            for (final item in clause.watchFor)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $item',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
