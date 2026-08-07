import '../../../models/country.dart';

enum ClauseImportance { critical, important, informational }

class DocumentClause {
  const DocumentClause({
    required this.id,
    required this.name,
    required this.keywords,
    required this.summary,
    required this.explanation,
    required this.importance,
    this.watchFor = const [],
    this.questionsToAsk = const [],
  });

  final String id;
  final String name;
  final List<String> keywords;
  final String summary;
  final String explanation;
  final ClauseImportance importance;
  final List<String> watchFor;
  final List<String> questionsToAsk;
}

class ClauseMatch {
  const ClauseMatch({required this.clause, required this.matchedKeyword});

  final DocumentClause clause;
  final String matchedKeyword;
}

class ClauseExplanations {
  ClauseExplanations._();

  /// The clause the locked explainer shows as its worked example. The most
  /// serious one for each country, since that is the one worth paying to
  /// understand before signing.
  static DocumentClause sampleClause(Country country) =>
      (country == Country.uk ? _ukClauses : _usClauses).first;

  static List<ClauseMatch> analyzeText(String text, Country country) {
    final clauses = country == Country.uk ? _ukClauses : _usClauses;
    final matches = <ClauseMatch>[];
    final textLower = text.toLowerCase();

    for (final clause in clauses) {
      for (final keyword in clause.keywords) {
        if (textLower.contains(keyword.toLowerCase())) {
          matches.add(ClauseMatch(
            clause: clause,
            matchedKeyword: keyword,
          ));
          break; // Only match each clause once
        }
      }
    }

    // Sort by importance
    matches.sort((a, b) => a.clause.importance.index.compareTo(b.clause.importance.index));

    return matches;
  }

  static final List<DocumentClause> _ukClauses = [
    const DocumentClause(
      id: 'uk_settlement',
      name: 'Settlement Agreement',
      keywords: ['settlement agreement', 'compromise agreement', 'full and final settlement'],
      summary: 'A legally binding agreement to waive employment claims in exchange for compensation',
      explanation:
          'A settlement agreement (formerly compromise agreement) is a legally binding contract '
          'where you agree to give up certain employment rights in exchange for a payment or other benefits. '
          'You must receive independent legal advice for it to be valid.',
      importance: ClauseImportance.critical,
      watchFor: [
        'List of claims being waived - ensure you understand what rights you\'re giving up',
        'Tax treatment of payments',
        'Reference clause - what will they say about you?',
        'Confidentiality clauses',
      ],
      questionsToAsk: [
        'Can I have a longer period to consider this agreement?',
        'Will you pay for my legal advice?',
        'Can we modify the reference clause?',
        'What claims exactly am I waiving?',
      ],
    ),
    const DocumentClause(
      id: 'uk_statutory_redundancy',
      name: 'Statutory Redundancy Pay',
      keywords: ['statutory redundancy', 'redundancy payment', 'statutory entitlement'],
      summary: 'The minimum redundancy pay you\'re entitled to by law',
      explanation:
          'Statutory redundancy pay is calculated based on your age, weekly pay (capped), and years of service. '
          'It\'s tax-free up to £30,000. You need 2+ years continuous service to qualify.',
      importance: ClauseImportance.important,
      watchFor: [
        'Check the calculation matches government formula',
        'Weekly pay should not exceed the statutory cap',
        'Years of service should be accurate',
      ],
      questionsToAsk: [
        'Can you provide a detailed breakdown of this calculation?',
        'Does this include any enhanced redundancy?',
      ],
    ),
    const DocumentClause(
      id: 'uk_notice',
      name: 'Notice Period',
      keywords: ['notice period', 'pay in lieu of notice', 'PILON', 'garden leave'],
      summary: 'The time between being told about redundancy and your employment ending',
      explanation:
          'You\'re entitled to either work your notice period or receive pay in lieu of notice (PILON). '
          'Statutory minimum is 1 week per year of service, up to 12 weeks. '
          'Your contract may provide more generous terms.',
      importance: ClauseImportance.important,
      watchFor: [
        'Compare against your contract and statutory minimum',
        'Garden leave means you\'re still employed but don\'t work',
        'PILON is usually taxable',
      ],
      questionsToAsk: [
        'Can I choose between working notice and PILON?',
        'Will garden leave affect my benefits?',
      ],
    ),
    const DocumentClause(
      id: 'uk_confidentiality',
      name: 'Confidentiality Clause',
      keywords: ['confidentiality', 'non-disclosure', 'NDA', 'confidential information'],
      summary: 'Restrictions on what you can discuss about your employment or departure',
      explanation:
          'Confidentiality clauses prevent you from discussing certain information. '
          'Standard clauses protect genuine trade secrets, but be wary of overly broad terms '
          'that prevent you discussing your own experience.',
      importance: ClauseImportance.important,
      watchFor: [
        'Overly broad definitions of "confidential information"',
        'Restrictions on discussing the agreement terms',
        'Whether it prevents you discussing working conditions',
      ],
      questionsToAsk: [
        'Does this prevent me from discussing workplace issues?',
        'Can I tell future employers why I left?',
      ],
    ),
    const DocumentClause(
      id: 'uk_reference',
      name: 'Reference',
      keywords: ['reference', 'employment reference', 'recommendation'],
      summary: 'What your employer will say about you to future employers',
      explanation:
          'A reference clause specifies what your employer will tell future employers. '
          'Many companies provide only "factual" references (dates, job title). '
          'Try to get agreement on positive wording if possible.',
      importance: ClauseImportance.informational,
      questionsToAsk: [
        'Can you provide a draft of the reference?',
        'Will references be consistent from all managers?',
      ],
    ),
    const DocumentClause(
      id: 'uk_restrictive_covenants',
      name: 'Restrictive Covenants',
      keywords: ['non-compete', 'non-solicitation', 'restrictive covenant', 'post-termination'],
      summary: 'Restrictions on what work you can do after leaving',
      explanation:
          'Restrictive covenants may prevent you from working for competitors, soliciting clients, '
          'or poaching employees for a period after leaving. These must be reasonable to be enforceable.',
      importance: ClauseImportance.critical,
      watchFor: [
        'Duration - how long do restrictions last?',
        'Geographic scope - where do they apply?',
        'Definition of "competitor"',
        'Whether restrictions are being waived in the agreement',
      ],
      questionsToAsk: [
        'Are these restrictions being waived as part of this agreement?',
        'Can the duration or scope be reduced?',
      ],
    ),
  ];

  static final List<DocumentClause> _usClauses = [
    const DocumentClause(
      id: 'us_release',
      name: 'General Release of Claims',
      keywords: ['release', 'waiver', 'forever discharge', 'claims released'],
      summary: 'You\'re giving up your right to sue for certain claims',
      explanation:
          'A release of claims means you agree not to sue your employer for things like '
          'wrongful termination, discrimination, or other employment-related claims. '
          'Read carefully to understand exactly what you\'re giving up.',
      importance: ClauseImportance.critical,
      watchFor: [
        'List of specific laws being waived (Title VII, ADA, ADEA, etc.)',
        'Whether you can still file EEOC charges (you usually can)',
        'Claims that cannot legally be waived (workers\' comp, unemployment)',
      ],
      questionsToAsk: [
        'What specific claims am I releasing?',
        'Can I still file for unemployment?',
        'Are there any claims I\'m not releasing?',
      ],
    ),
    const DocumentClause(
      id: 'us_adea',
      name: 'ADEA Waiver (Age 40+)',
      keywords: ['ADEA', 'age discrimination', 'older workers', '21 days', '45 days', '7 days'],
      summary: 'Special protections for employees 40 and older',
      explanation:
          'If you\'re 40 or older, the Older Workers Benefit Protection Act (OWBPA) gives you special rights: '
          '21 days to consider (45 for group layoffs), 7 days to revoke after signing, '
          'and the right to information about who else was selected.',
      importance: ClauseImportance.critical,
      watchFor: [
        'Ensure you\'re given the full consideration period',
        'Verify you have 7 days to revoke',
        'For group layoffs: request age/job info for those selected and not selected',
      ],
      questionsToAsk: [
        'Is the full consideration period included?',
        'Where is the revocation period specified?',
        'Can you provide the OWBPA disclosure information?',
      ],
    ),
    const DocumentClause(
      id: 'us_severance',
      name: 'Severance Payment',
      keywords: ['severance', 'separation pay', 'continuation pay'],
      summary: 'Money paid to you as part of the separation',
      explanation:
          'Severance pay is not legally required in the US (except for WARN Act violations). '
          'It\'s offered in exchange for signing a release. Amounts vary based on company policy, '
          'tenure, and negotiation.',
      importance: ClauseImportance.important,
      watchFor: [
        'How the amount was calculated',
        'Payment timing (lump sum vs. installments)',
        'Tax withholding',
        'What happens if you find a new job quickly',
      ],
      questionsToAsk: [
        'How was this amount determined?',
        'Can it be paid as a lump sum?',
        'What if I find employment before payments end?',
      ],
    ),
    const DocumentClause(
      id: 'us_cobra',
      name: 'COBRA / Health Benefits',
      keywords: ['COBRA', 'health insurance', 'benefits continuation', 'health coverage'],
      summary: 'Your right to continue health insurance (at your cost)',
      explanation:
          'COBRA allows you to continue your employer\'s health insurance for up to 18 months, '
          'but you pay the full premium plus 2%. Some employers subsidize COBRA as part of severance. '
          'Compare costs with marketplace options.',
      importance: ClauseImportance.important,
      watchFor: [
        'Whether employer will subsidize COBRA premiums',
        'Duration of any subsidy',
        'Deadline to elect COBRA (usually 60 days)',
      ],
      questionsToAsk: [
        'Will you subsidize COBRA premiums?',
        'For how long?',
        'When does my current coverage end?',
      ],
    ),
    const DocumentClause(
      id: 'us_noncompete',
      name: 'Non-Compete Agreement',
      keywords: ['non-compete', 'noncompete', 'covenant not to compete', 'competitive activity'],
      summary: 'Restrictions on working for competitors after you leave',
      explanation:
          'Non-competes restrict where you can work after leaving. Enforceability varies by state. '
          'They may be modified or waived as part of severance negotiations.',
      importance: ClauseImportance.critical,
      watchFor: [
        'Duration (6 months to 2 years is common)',
        'Geographic scope',
        'Definition of "competitor"',
        'Whether being laid off affects enforceability',
      ],
      questionsToAsk: [
        'Will the non-compete be waived or modified?',
        'Can the duration or scope be reduced?',
        'How is "competitor" defined?',
      ],
    ),
    const DocumentClause(
      id: 'us_confidentiality',
      name: 'Confidentiality / Non-Disclosure',
      keywords: ['confidential', 'non-disclosure', 'NDA', 'proprietary'],
      summary: 'Restrictions on sharing company information',
      explanation:
          'Confidentiality clauses protect trade secrets and business information. '
          'Standard clauses are reasonable, but watch for overly broad terms. '
          'Note: You cannot be prevented from discussing wages or working conditions.',
      importance: ClauseImportance.important,
      watchFor: [
        'Overly broad definitions of "confidential"',
        'Whether it prevents discussing the severance terms',
        'Protections for whistleblowing',
      ],
      questionsToAsk: [
        'What specific information is considered confidential?',
        'Can I discuss my severance with family/advisors?',
      ],
    ),
    const DocumentClause(
      id: 'us_nonsolicitation',
      name: 'Non-Solicitation',
      keywords: ['non-solicitation', 'nonsolicitation', 'solicit clients', 'solicit employees'],
      summary: 'Restrictions on contacting former colleagues or clients',
      explanation:
          'Non-solicitation clauses prevent you from recruiting former coworkers or '
          'soliciting clients for a period after leaving. These are generally more enforceable than non-competes.',
      importance: ClauseImportance.important,
      watchFor: [
        'Duration of restrictions',
        'Whether passive responses to inquiries are allowed',
        'Definition of "solicit"',
      ],
      questionsToAsk: [
        'Can colleagues contact me about job opportunities?',
        'What if former clients reach out to me?',
      ],
    ),
  ];
}
