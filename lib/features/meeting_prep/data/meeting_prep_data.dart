import 'package:flutter/material.dart';
import '../../../models/country.dart';

class PrepSection {
  const PrepSection({
    required this.title,
    required this.icon,
    required this.items,
  });

  final String title;
  final IconData icon;
  final List<PrepItem> items;
}

class PrepItem {
  const PrepItem({
    required this.question,
    this.hint,
  });

  final String question;
  final String? hint;
}

class NegotiationTip {
  const NegotiationTip({
    required this.title,
    required this.description,
    this.example,
  });

  final String title;
  final String description;
  final String? example;
}

class MeetingPrepData {
  MeetingPrepData._();

  static List<PrepSection> getConsultationSections(Country country) {
    return country == Country.uk ? _ukConsultation : _usConsultation;
  }

  static List<NegotiationTip> getNegotiationTips(Country country) {
    return country == Country.uk ? _ukNegotiationTips : _usNegotiationTips;
  }

  static List<String> getDoList(Country country) {
    return country == Country.uk ? _ukDos : _usDos;
  }

  static List<String> getDontList(Country country) {
    return country == Country.uk ? _ukDonts : _usDonts;
  }

  static final List<PrepSection> _ukConsultation = [
    PrepSection(
      title: 'Understanding the Process',
      icon: Icons.info_outline,
      items: [
        PrepItem(
          question: 'What is the business reason for this redundancy?',
          hint: 'They should be able to explain the genuine business need',
        ),
        PrepItem(
          question: 'What is the consultation timeline and key dates?',
        ),
        PrepItem(
          question: 'Who else is at risk or in the selection pool?',
        ),
        PrepItem(
          question: 'Is this collective (20+) or individual redundancy?',
          hint: 'Collective redundancy has stricter requirements',
        ),
      ],
    ),
    PrepSection(
      title: 'Selection Criteria',
      icon: Icons.checklist,
      items: [
        PrepItem(
          question: 'What criteria were used to select roles for redundancy?',
        ),
        PrepItem(
          question: 'How were the criteria weighted and scored?',
        ),
        PrepItem(
          question: 'Can I see my scores against each criterion?',
        ),
        PrepItem(
          question: 'Who made the scoring decisions?',
        ),
        PrepItem(
          question: 'Were the same criteria applied consistently to all in the pool?',
        ),
      ],
    ),
    PrepSection(
      title: 'Alternatives to Redundancy',
      icon: Icons.swap_horiz,
      items: [
        PrepItem(
          question: 'Are there any suitable alternative roles available?',
        ),
        PrepItem(
          question: 'Would reduced hours or job sharing be possible?',
        ),
        PrepItem(
          question: 'What about redeployment to a different team or location?',
        ),
        PrepItem(
          question: 'Is voluntary redundancy being offered?',
        ),
      ],
    ),
    PrepSection(
      title: 'Your Package',
      icon: Icons.calculate,
      items: [
        PrepItem(
          question: 'Can I have a written breakdown of my redundancy calculation?',
        ),
        PrepItem(
          question: 'Is there any enhanced redundancy above statutory?',
        ),
        PrepItem(
          question: 'What happens with my accrued holiday?',
        ),
        PrepItem(
          question: 'Will I receive pay in lieu of notice or work my notice?',
        ),
        PrepItem(
          question: 'What about pension contributions during notice?',
        ),
      ],
    ),
    PrepSection(
      title: 'Practical Matters',
      icon: Icons.work_outline,
      items: [
        PrepItem(
          question: 'Will I get time off to look for work during notice?',
          hint: 'You have a statutory right to reasonable time off',
        ),
        PrepItem(
          question: 'Will you provide a reference?',
        ),
        PrepItem(
          question: 'What support is available (outplacement, training)?',
        ),
        PrepItem(
          question: 'When will my last day be?',
        ),
      ],
    ),
  ];

  static final List<PrepSection> _usConsultation = [
    PrepSection(
      title: 'Understanding the Layoff',
      icon: Icons.info_outline,
      items: [
        PrepItem(
          question: 'What is the business reason for this layoff?',
        ),
        PrepItem(
          question: 'How many employees are affected?',
          hint: 'May affect WARN Act applicability',
        ),
        PrepItem(
          question: 'When is my official last day?',
        ),
        PrepItem(
          question: 'Is this a permanent layoff or could there be recalls?',
        ),
      ],
    ),
    PrepSection(
      title: 'Severance Details',
      icon: Icons.attach_money,
      items: [
        PrepItem(
          question: 'How was the severance amount calculated?',
        ),
        PrepItem(
          question: 'Is severance paid as lump sum or over time?',
        ),
        PrepItem(
          question: 'What taxes will be withheld?',
        ),
        PrepItem(
          question: 'What happens if I find a new job before payments end?',
        ),
        PrepItem(
          question: 'When will I receive payment?',
        ),
      ],
    ),
    PrepSection(
      title: 'Benefits & Insurance',
      icon: Icons.health_and_safety,
      items: [
        PrepItem(
          question: 'When does my health insurance coverage end?',
        ),
        PrepItem(
          question: 'Will COBRA premiums be subsidized?',
        ),
        PrepItem(
          question: 'What happens to my 401(k) and vesting?',
        ),
        PrepItem(
          question: 'What about stock options or RSUs?',
        ),
        PrepItem(
          question: 'Is there any life insurance portability?',
        ),
      ],
    ),
    PrepSection(
      title: 'The Release Agreement',
      icon: Icons.description,
      items: [
        PrepItem(
          question: 'What claims am I being asked to release?',
        ),
        PrepItem(
          question: 'How long do I have to consider the agreement?',
          hint: '21 days if 40+ (45 for group layoffs)',
        ),
        PrepItem(
          question: 'Is there a revocation period?',
          hint: '7 days for employees 40+',
        ),
        PrepItem(
          question: 'What are the non-compete/non-solicitation terms?',
        ),
        PrepItem(
          question: 'Can terms of the agreement be modified?',
        ),
      ],
    ),
    PrepSection(
      title: 'Practical Matters',
      icon: Icons.work_outline,
      items: [
        PrepItem(
          question: 'Will I receive payment for unused PTO?',
        ),
        PrepItem(
          question: 'What about pending commissions or bonuses?',
        ),
        PrepItem(
          question: 'Will you provide a reference?',
        ),
        PrepItem(
          question: 'Is outplacement assistance available?',
        ),
        PrepItem(
          question: 'What equipment do I need to return?',
        ),
      ],
    ),
  ];

  static final List<NegotiationTip> _ukNegotiationTips = [
    NegotiationTip(
      title: 'Know Your Minimums',
      description:
          'Calculate your statutory entitlements first so you know the floor. '
          'Any offer should at least match statutory redundancy plus notice pay.',
    ),
    NegotiationTip(
      title: 'Ask for Enhanced Terms',
      description:
          'Many employers offer enhanced redundancy, especially for longer-serving staff. '
          'It doesn\'t hurt to ask - the worst they can say is no.',
      example: '"Given my 10 years of service, would you consider an enhanced package?"',
    ),
    NegotiationTip(
      title: 'Negotiate the Reference',
      description:
          'Ask for an agreed reference in writing, or at minimum, '
          'confirmation they won\'t give a negative reference.',
      example: '"Could we agree on the wording of my reference as part of this agreement?"',
    ),
    NegotiationTip(
      title: 'Request Time',
      description:
          'You\'re entitled to reasonable time to consider any agreement. '
          'Don\'t be pressured into signing quickly.',
      example: '"I\'d like at least 10 days to consider this with legal advice."',
    ),
    NegotiationTip(
      title: 'Legal Advice Costs',
      description:
          'For settlement agreements, your employer should pay for your legal advice. '
          'Ask for a contribution of at least £350-500.',
    ),
    NegotiationTip(
      title: 'Stay Professional',
      description:
          'Even if you\'re upset, remain calm and professional. '
          'Document everything and focus on facts, not emotions.',
    ),
  ];

  static final List<NegotiationTip> _usNegotiationTips = [
    NegotiationTip(
      title: 'Everything is Negotiable',
      description:
          'Severance offers are usually the starting point, not final. '
          'Companies often have flexibility, especially for valued employees.',
    ),
    NegotiationTip(
      title: 'Ask for More Time',
      description:
          'If the deadline feels rushed, ask for more time. '
          'If you\'re 40+, you\'re legally entitled to 21 days.',
      example: '"I\'d like to have this reviewed by an attorney. Can I have until [date]?"',
    ),
    NegotiationTip(
      title: 'Negotiate COBRA',
      description:
          'Healthcare is expensive. Ask for subsidized COBRA premiums '
          'or extended coverage as part of your package.',
      example: '"Would you consider covering my COBRA premiums for 3 months?"',
    ),
    NegotiationTip(
      title: 'Modify Non-Competes',
      description:
          'Non-compete clauses may be negotiable, especially in layoff situations. '
          'Ask to narrow scope, reduce duration, or waive entirely.',
      example: '"Given the circumstances, would you consider waiving the non-compete?"',
    ),
    NegotiationTip(
      title: 'Get It in Writing',
      description:
          'Any promises made verbally should be included in the written agreement. '
          'If it\'s not in writing, it didn\'t happen.',
    ),
    NegotiationTip(
      title: 'Consider the Full Package',
      description:
          'Look beyond cash. Outplacement services, extended benefits, '
          'bonus payments, and positive references all have value.',
    ),
  ];

  static final List<String> _ukDos = [
    'Take notes in meetings',
    'Ask for time to consider',
    'Request things in writing',
    'Get legal advice for settlement agreements',
    'Stay professional',
    'Calculate your entitlements',
    'Ask clarifying questions',
  ];

  static final List<String> _ukDonts = [
    'Sign anything immediately',
    'Resign (you may lose entitlements)',
    'Get confrontational',
    'Discuss with colleagues inappropriately',
    'Accept verbal promises',
    'Forget about pension/benefits',
  ];

  static final List<String> _usDos = [
    'Review everything carefully',
    'Ask for more time if needed',
    'Consult an employment attorney',
    'Negotiate respectfully',
    'Get all promises in writing',
    'Understand what you\'re releasing',
    'Consider the full package',
  ];

  static final List<String> _usDonts = [
    'Sign under pressure',
    'Accept first offer automatically',
    'Burn bridges',
    'Badmouth the company',
    'Forget about benefits',
    'Ignore non-compete clauses',
    'Skip the fine print',
  ];
}
