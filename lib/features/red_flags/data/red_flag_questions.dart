import '../../../models/country.dart';

enum RedFlagSeverity { low, medium, high }

class RedFlagQuestion {
  const RedFlagQuestion({
    required this.id,
    required this.question,
    required this.flagIfYes,
    required this.concern,
    required this.advice,
    required this.severity,
  });

  final String id;
  final String question;
  final bool flagIfYes;
  final String concern;
  final String advice;
  final RedFlagSeverity severity;
}

class RedFlagQuestions {
  RedFlagQuestions._();

  static List<RedFlagQuestion> getQuestions(Country country) {
    return country == Country.uk ? _ukQuestions : _usQuestions;
  }

  static final List<RedFlagQuestion> _ukQuestions = [
    const RedFlagQuestion(
      id: 'uk_1',
      question: 'Were you given any consultation meetings before being told your role is redundant?',
      flagIfYes: false,
      concern: 'Missing consultation process',
      advice: 'Employers must consult with you before making a final redundancy decision. '
          'This could indicate an unfair process. Request proper consultation.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'uk_2',
      question: 'Have you been told the selection criteria used to choose who is at risk?',
      flagIfYes: false,
      concern: 'Unclear selection criteria',
      advice: 'Selection criteria should be objective and fair. Ask your employer '
          'in writing to explain how selections were made.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'uk_3',
      question: 'Are you being pressured to sign documents quickly (within days)?',
      flagIfYes: true,
      concern: 'Pressure to sign quickly',
      advice: 'You have the right to reasonable time to consider any agreement. '
          'For settlement agreements, you should have at least 10 days.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'uk_4',
      question: 'Were you offered any alternative roles or redeployment options?',
      flagIfYes: false,
      concern: 'No alternatives explored',
      advice: 'Employers should consider suitable alternative employment before '
          'confirming redundancy. Ask if any alternatives exist.',
      severity: RedFlagSeverity.medium,
    ),
    const RedFlagQuestion(
      id: 'uk_5',
      question: 'Is your role being filled by someone else (new hire or existing employee)?',
      flagIfYes: true,
      concern: 'Role may not be genuinely redundant',
      advice: 'If your role is continuing, this may not be a genuine redundancy. '
          'This could be grounds for an unfair dismissal claim.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'uk_6',
      question: 'Have you received a written calculation of your redundancy pay?',
      flagIfYes: false,
      concern: 'Missing redundancy calculation',
      advice: 'Request a detailed breakdown of how your redundancy pay was calculated. '
          'Use our templates to request this formally.',
      severity: RedFlagSeverity.medium,
    ),
    const RedFlagQuestion(
      id: 'uk_7',
      question: 'Were you singled out while others in similar roles were not selected?',
      flagIfYes: true,
      concern: 'Potentially unfair selection',
      advice: 'If you were selected but similar colleagues were not, request the '
          'specific criteria and scores that led to your selection.',
      severity: RedFlagSeverity.medium,
    ),
    const RedFlagQuestion(
      id: 'uk_8',
      question: 'Have you been asked to sign a settlement agreement?',
      flagIfYes: true,
      concern: 'Settlement agreement offered',
      advice: 'Settlement agreements waive your right to claim. You must receive '
          'independent legal advice (paid by employer) before signing.',
      severity: RedFlagSeverity.low,
    ),
    const RedFlagQuestion(
      id: 'uk_9',
      question: 'Did the redundancy process start shortly after you raised a complaint or concern?',
      flagIfYes: true,
      concern: 'Possible retaliation',
      advice: 'If redundancy seems linked to whistleblowing or discrimination complaints, '
          'this could be unfair dismissal. Document the timeline.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'uk_10',
      question: 'Is your notice period less than your contractual or statutory entitlement?',
      flagIfYes: true,
      concern: 'Insufficient notice period',
      advice: 'Check your contract and statutory minimums. You may be entitled '
          'to pay in lieu of notice.',
      severity: RedFlagSeverity.medium,
    ),
  ];

  static final List<RedFlagQuestion> _usQuestions = [
    const RedFlagQuestion(
      id: 'us_1',
      question: 'Does your employer have 100 or more employees?',
      flagIfYes: true,
      concern: 'WARN Act may apply',
      advice: 'If so, the WARN Act may require 60 days advance notice. '
          'Continue answering to check if it applies to your situation.',
      severity: RedFlagSeverity.low,
    ),
    const RedFlagQuestion(
      id: 'us_2',
      question: 'Were 50 or more employees laid off at your location?',
      flagIfYes: true,
      concern: 'Mass layoff threshold met',
      advice: 'Combined with a large employer, this triggers WARN Act requirements. '
          'Check if you received proper 60-day notice.',
      severity: RedFlagSeverity.low,
    ),
    const RedFlagQuestion(
      id: 'us_3',
      question: 'Did you receive less than 60 days advance notice of the layoff?',
      flagIfYes: true,
      concern: 'Possible WARN Act violation',
      advice: 'If WARN Act applies and you got less than 60 days notice, '
          'you may be entitled to back pay. Consider consulting an employment attorney.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'us_4',
      question: 'Are you being pressured to sign a release agreement immediately?',
      flagIfYes: true,
      concern: 'Pressure to sign quickly',
      advice: 'If you\'re over 40, you have 21 days to consider under OWBPA. '
          'Never rush signing a release - take time to understand what you\'re waiving.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'us_5',
      question: 'Were you given information about other employees being let go (age, department)?',
      flagIfYes: false,
      concern: 'Missing OWBPA disclosure',
      advice: 'For group layoffs, if you\'re 40+, employers must disclose age and '
          'job titles of those selected and not selected.',
      severity: RedFlagSeverity.medium,
    ),
    const RedFlagQuestion(
      id: 'us_6',
      question: 'Is your role being filled by someone else shortly after your departure?',
      flagIfYes: true,
      concern: 'May not be true layoff',
      advice: 'If your role continues with a new hire, this may not be a legitimate '
          'reduction in force. Document this for potential legal review.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'us_7',
      question: 'Were employees in your protected class (age, race, gender) disproportionately affected?',
      flagIfYes: true,
      concern: 'Potential discrimination',
      advice: 'Disparate impact on protected groups could indicate discrimination. '
          'An employment attorney can help evaluate this.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'us_8',
      question: 'Did the layoff follow shortly after you raised a complaint or took protected leave?',
      flagIfYes: true,
      concern: 'Possible retaliation',
      advice: 'Layoffs after complaints, FMLA leave, or whistleblowing may be '
          'retaliatory. Document the timeline carefully.',
      severity: RedFlagSeverity.high,
    ),
    const RedFlagQuestion(
      id: 'us_9',
      question: 'Does the severance agreement include an overly broad non-compete clause?',
      flagIfYes: true,
      concern: 'Restrictive non-compete',
      advice: 'Non-competes in severance can limit your job options. These are often '
          'negotiable - try to limit scope, duration, and geography.',
      severity: RedFlagSeverity.medium,
    ),
    const RedFlagQuestion(
      id: 'us_10',
      question: 'Are you being offered less severance than colleagues in similar positions?',
      flagIfYes: true,
      concern: 'Inconsistent severance',
      advice: 'Inconsistent severance may be negotiable or could indicate '
          'discrimination. Ask HR about the policy and document discrepancies.',
      severity: RedFlagSeverity.medium,
    ),
  ];
}
