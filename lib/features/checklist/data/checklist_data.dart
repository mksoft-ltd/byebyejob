import '../../../models/country.dart';
import '../../../models/checklist_item.dart';

class ChecklistData {
  ChecklistData._();

  static List<ChecklistItem> getItems(Country country, ChecklistStage stage) {
    if (country == Country.uk) {
      return _ukItems.where((i) => i.stage == stage).toList();
    } else {
      return _usItems.where((i) => i.stage == stage).toList();
    }
  }

  static final List<ChecklistItem> _ukItems = [
    // At Risk
    const ChecklistItem(
      id: 'uk_at_risk_1',
      title: 'Understand "at risk" status',
      description:
          'Being "at risk" means your role may be redundant, not that you will definitely lose your job.',
      stage: ChecklistStage.atRisk,
      tips: [
        'This is the start of a legal process with specific requirements',
        'Your employer must follow fair procedures',
      ],
    ),
    const ChecklistItem(
      id: 'uk_at_risk_2',
      title: 'Check your contract',
      description:
          'Review your employment contract for notice periods, redundancy terms, and any enhanced packages.',
      stage: ChecklistStage.atRisk,
      tips: [
        'Look for contractual redundancy terms above statutory minimum',
        'Note your notice period requirements',
      ],
    ),
    const ChecklistItem(
      id: 'uk_at_risk_3',
      title: 'Calculate your service length',
      description:
          'You need 2+ years continuous service for statutory redundancy pay.',
      stage: ChecklistStage.atRisk,
    ),
    const ChecklistItem(
      id: 'uk_at_risk_4',
      title: 'Gather employment documents',
      description:
          'Collect your contract, pay slips, and any relevant correspondence.',
      stage: ChecklistStage.atRisk,
      tips: [
        'Upload these to the Documents section for safekeeping',
      ],
    ),

    // Consultation
    const ChecklistItem(
      id: 'uk_consultation_1',
      title: 'Attend consultation meetings',
      description:
          'You have a right to individual consultation. Engage constructively.',
      stage: ChecklistStage.consultation,
      tips: [
        'You can bring a colleague or union rep',
        'Take notes or ask for meeting notes',
      ],
    ),
    const ChecklistItem(
      id: 'uk_consultation_2',
      title: 'Ask about selection criteria',
      description:
          'Request the criteria used to select roles for redundancy. These should be objective and fair.',
      stage: ChecklistStage.consultation,
      tips: [
        'Criteria might include skills, performance, attendance',
        'Challenge if criteria seem unfair or discriminatory',
      ],
    ),
    const ChecklistItem(
      id: 'uk_consultation_3',
      title: 'Explore alternatives',
      description:
          'Ask about redeployment, reduced hours, or other ways to avoid redundancy.',
      stage: ChecklistStage.consultation,
    ),
    const ChecklistItem(
      id: 'uk_consultation_4',
      title: 'Request calculation breakdown',
      description:
          'Ask for a written breakdown of your redundancy pay calculation.',
      stage: ChecklistStage.consultation,
      tips: [
        'Use our templates to request this formally',
      ],
    ),

    // Notice Received
    const ChecklistItem(
      id: 'uk_notice_1',
      title: 'Check notice period',
      description:
          'Verify the notice period matches your contract or statutory minimum.',
      stage: ChecklistStage.noticeReceived,
    ),
    const ChecklistItem(
      id: 'uk_notice_2',
      title: 'Review redundancy payment',
      description:
          'Compare the offered amount against statutory minimum using our calculator.',
      stage: ChecklistStage.noticeReceived,
    ),
    const ChecklistItem(
      id: 'uk_notice_3',
      title: 'Check for settlement agreement',
      description:
          'If asked to sign a settlement agreement, you have the right to independent legal advice.',
      stage: ChecklistStage.noticeReceived,
      tips: [
        'You usually have at least 10 days to consider',
        'Employer should pay for your legal advice',
      ],
    ),
    const ChecklistItem(
      id: 'uk_notice_4',
      title: 'Calculate holiday entitlement',
      description:
          'Work out any accrued but untaken holiday pay you\'re owed.',
      stage: ChecklistStage.noticeReceived,
    ),

    // Post-Exit
    const ChecklistItem(
      id: 'uk_post_1',
      title: 'Verify final payment',
      description:
          'Check your final payslip includes all owed amounts.',
      stage: ChecklistStage.postExit,
    ),
    const ChecklistItem(
      id: 'uk_post_2',
      title: 'Get P45',
      description: 'Ensure you receive your P45 for tax purposes.',
      stage: ChecklistStage.postExit,
    ),
    const ChecklistItem(
      id: 'uk_post_3',
      title: 'Claim benefits if needed',
      description:
          'You may be entitled to Jobseeker\'s Allowance or Universal Credit.',
      stage: ChecklistStage.postExit,
    ),
    const ChecklistItem(
      id: 'uk_post_4',
      title: 'Update CV and LinkedIn',
      description: 'Prepare for your job search while your experience is fresh.',
      stage: ChecklistStage.postExit,
    ),
  ];

  static final List<ChecklistItem> _usItems = [
    // At Risk (Notified)
    const ChecklistItem(
      id: 'us_notified_1',
      title: 'Review any severance offer',
      description:
          'Understand what\'s being offered. Severance is not legally required but is often provided.',
      stage: ChecklistStage.atRisk,
      tips: [
        'Document everything in writing',
        'Ask for time to review before signing anything',
      ],
    ),
    const ChecklistItem(
      id: 'us_notified_2',
      title: 'Check for WARN Act coverage',
      description:
          'If your employer has 100+ employees and 50+ are being laid off, you may be entitled to 60 days notice.',
      stage: ChecklistStage.atRisk,
    ),
    const ChecklistItem(
      id: 'us_notified_3',
      title: 'Review your employment documents',
      description:
          'Check any employment agreement, offer letter, or company handbook for severance terms.',
      stage: ChecklistStage.atRisk,
    ),
    const ChecklistItem(
      id: 'us_notified_4',
      title: 'Calculate accrued PTO',
      description:
          'Check state law and company policy for PTO payout requirements.',
      stage: ChecklistStage.atRisk,
      tips: [
        'Some states require payout of unused PTO',
      ],
    ),

    // Consultation (Negotiating)
    const ChecklistItem(
      id: 'us_negotiating_1',
      title: 'Understand what\'s negotiable',
      description:
          'Severance amount, benefits continuation, references, and non-compete terms may all be negotiable.',
      stage: ChecklistStage.consultation,
    ),
    const ChecklistItem(
      id: 'us_negotiating_2',
      title: 'Ask about COBRA',
      description:
          'Understand your options for continuing health insurance coverage.',
      stage: ChecklistStage.consultation,
      tips: [
        'COBRA can be expensive but maintains coverage',
        'Ask if employer will subsidize COBRA premiums',
      ],
    ),
    const ChecklistItem(
      id: 'us_negotiating_3',
      title: 'Review any release agreement',
      description:
          'Most severance requires signing a release of claims. Understand what you\'re giving up.',
      stage: ChecklistStage.consultation,
      tips: [
        'If over 40, you have 21 days to consider (ADEA)',
        'You may want to have an attorney review',
      ],
    ),
    const ChecklistItem(
      id: 'us_negotiating_4',
      title: 'Negotiate non-compete terms',
      description:
          'If asked to sign a non-compete, try to limit scope, duration, and geography.',
      stage: ChecklistStage.consultation,
    ),

    // Notice Received (Signed)
    const ChecklistItem(
      id: 'us_signed_1',
      title: 'Verify revocation period',
      description:
          'If over 40, you typically have 7 days to revoke after signing.',
      stage: ChecklistStage.noticeReceived,
    ),
    const ChecklistItem(
      id: 'us_signed_2',
      title: 'Confirm payment timeline',
      description: 'Get written confirmation of when you\'ll receive payment.',
      stage: ChecklistStage.noticeReceived,
    ),
    const ChecklistItem(
      id: 'us_signed_3',
      title: 'Set up COBRA if needed',
      description:
          'You\'ll receive COBRA paperwork. Deadline is usually 60 days.',
      stage: ChecklistStage.noticeReceived,
    ),
    const ChecklistItem(
      id: 'us_signed_4',
      title: 'Roll over 401(k)',
      description:
          'Consider your options: leave it, roll to new employer plan, or roll to IRA.',
      stage: ChecklistStage.noticeReceived,
    ),

    // Post-Exit
    const ChecklistItem(
      id: 'us_post_1',
      title: 'File for unemployment',
      description:
          'You can typically file even if you received severance (varies by state).',
      stage: ChecklistStage.postExit,
    ),
    const ChecklistItem(
      id: 'us_post_2',
      title: 'Verify final paycheck',
      description:
          'Check it includes all owed wages, PTO payout, and any bonuses.',
      stage: ChecklistStage.postExit,
    ),
    const ChecklistItem(
      id: 'us_post_3',
      title: 'Update health insurance',
      description:
          'Ensure COBRA is in place or explore marketplace options.',
      stage: ChecklistStage.postExit,
    ),
    const ChecklistItem(
      id: 'us_post_4',
      title: 'Update resume and LinkedIn',
      description: 'Prepare for your job search while everything is fresh.',
      stage: ChecklistStage.postExit,
    ),
  ];
}
