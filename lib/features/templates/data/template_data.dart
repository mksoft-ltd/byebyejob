import '../../../models/country.dart';

enum TemplateCategory {
  requestInfo('Request Information'),
  timeline('Timeline Extension'),
  negotiation('Negotiation'),
  documentation('Documentation');

  const TemplateCategory(this.displayName);
  final String displayName;
}

class LetterTemplate {
  const LetterTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.content,
    required this.country,
  });

  final String id;
  final String title;
  final String description;
  final TemplateCategory category;
  final String content;
  final Country country;
}

class TemplateData {
  TemplateData._();

  static List<LetterTemplate> getTemplates(Country country) {
    return country == Country.uk ? _ukTemplates : _usTemplates;
  }

  static final List<LetterTemplate> _ukTemplates = [
    LetterTemplate(
      id: 'uk_calculation',
      title: 'Request Redundancy Calculation',
      description: 'Ask for a detailed breakdown of your redundancy pay',
      category: TemplateCategory.requestInfo,
      country: Country.uk,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Redundancy Pay Calculation Breakdown

Further to our recent discussions regarding my redundancy, I am writing to request a detailed breakdown of how my redundancy payment has been calculated.

I would be grateful if you could provide:

1. The calculation of my statutory redundancy pay, including:
   - Complete years of service used
   - Weekly pay figure used (and whether this has been capped)
   - Age bands applied to each year

2. Details of any enhanced redundancy payment

3. Calculation of pay in lieu of notice

4. Calculation of any outstanding holiday pay

5. Any other payments included in my final settlement

I believe this information will help me understand my entitlements and ensure accuracy.

Please provide this information in writing within [reasonable timeframe, e.g., 5 working days].

Thank you for your assistance.

Yours sincerely,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'uk_selection',
      title: 'Request Selection Criteria',
      description: 'Ask for the criteria used to select roles for redundancy',
      category: TemplateCategory.requestInfo,
      country: Country.uk,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Selection Criteria Information

I am writing to request information about the selection process that has resulted in my role being identified as at risk of redundancy.

Under my right to meaningful consultation, I would be grateful if you could provide:

1. The pool of employees from which the selection was made
2. The selection criteria used and the weighting of each criterion
3. My scores against each criterion
4. The scores of others in the selection pool (anonymised if necessary)
5. Who made the selection decisions

This information will enable me to:
- Understand how the decision was reached
- Consider whether to challenge any aspects of the process
- Engage meaningfully in the consultation process

I would appreciate receiving this information in writing within [5 working days].

Thank you for your cooperation.

Yours sincerely,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'uk_more_time',
      title: 'Request More Time',
      description: 'Ask for additional time to consider a settlement agreement',
      category: TemplateCategory.timeline,
      country: Country.uk,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Extension - Settlement Agreement Review

Thank you for providing the settlement agreement for my consideration.

I am writing to request additional time to review the agreement and obtain independent legal advice. Given the significance of this decision, I believe it is reasonable to have adequate time to:

1. Fully understand all terms and conditions
2. Seek independent legal advice as required
3. Consider my options carefully

I would therefore request an extension of the deadline to [proposed date], which would give me a total of [X] days to consider the agreement.

I understand the ACAS Code recommends at least 10 calendar days to consider a settlement agreement, and I wish to ensure I can make an informed decision.

Please confirm whether this extension is acceptable.

Thank you for your understanding.

Yours sincerely,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'uk_consultation_notes',
      title: 'Request Consultation Notes',
      description: 'Ask for written notes from consultation meetings',
      category: TemplateCategory.documentation,
      country: Country.uk,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Consultation Meeting Notes

Following our consultation meeting(s) on [date(s)], I am writing to request copies of the meeting notes or minutes.

Having a written record will help me to:
- Review what was discussed
- Prepare for any further meetings
- Ensure there is an accurate record of the consultation process

If official notes were not taken, I would be grateful if you could confirm the key points discussed, including:
- Any concerns I raised
- Any alternatives explored
- The responses provided
- Any agreed actions or next steps

Please provide this information within [5 working days].

Thank you.

Yours sincerely,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'uk_appeal',
      title: 'Appeal Redundancy Selection',
      description: 'Formally appeal the redundancy decision',
      category: TemplateCategory.negotiation,
      country: Country.uk,
      content: '''Dear [HR/MANAGER NAME],

Re: Appeal Against Redundancy Selection

I am writing to formally appeal against the decision to select me for redundancy, as notified to me on [date].

I wish to appeal on the following grounds:

[Select/adapt as appropriate:]

1. The selection criteria were not applied fairly or consistently
2. The scoring was incorrect or arbitrary
3. Meaningful consultation did not take place
4. Alternative employment was not properly considered
5. The pool for selection was not appropriate
6. [Other specific concerns]

I request that:
- My appeal is heard by a manager not previously involved in the decision
- I am allowed to present my case in person
- I receive a written outcome

I am available to attend an appeal hearing at your earliest convenience.

Yours sincerely,

[YOUR NAME]
[DATE]''',
    ),
  ];

  static final List<LetterTemplate> _usTemplates = [
    LetterTemplate(
      id: 'us_severance_clarification',
      title: 'Request Severance Clarification',
      description: 'Ask for details about your severance package',
      category: TemplateCategory.requestInfo,
      country: Country.us,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Severance Package Clarification

Thank you for providing information regarding my separation from [COMPANY NAME].

Before I can make an informed decision about the severance package, I would appreciate clarification on the following:

1. Severance Pay
   - How was the severance amount calculated?
   - What is the payment schedule (lump sum or installments)?
   - What taxes will be withheld?

2. Benefits
   - When does my health insurance coverage end?
   - What are my COBRA options and costs?
   - What happens to my 401(k) and vesting?

3. Other Compensation
   - Will I receive payment for unused PTO?
   - Are there any pending bonuses or commissions?
   - What about stock options or RSUs?

4. Release Agreement
   - What exactly am I being asked to release?
   - How long do I have to consider the agreement?
   - Is there a revocation period?

Please provide this information in writing at your earliest convenience.

Thank you,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'us_negotiate_severance',
      title: 'Negotiate Severance Terms',
      description: 'Request better terms in your severance agreement',
      category: TemplateCategory.negotiation,
      country: Country.us,
      content: '''Dear [HR/MANAGER NAME],

Re: Severance Agreement - Request for Discussion

Thank you for the severance offer provided on [date]. I appreciate [COMPANY NAME]'s offer and am writing to discuss a few aspects of the agreement.

Based on my [X years] of service and contributions to the company, including [brief accomplishments], I would like to respectfully request consideration of the following modifications:

1. Severance Amount
   I request [specific amount or weeks] to help ensure a smooth transition.

2. Benefits Extension
   I request that health insurance coverage be extended through [date] or that COBRA premiums be subsidized for [period].

3. Non-Compete Clause
   I request that the non-compete provision be [modified/removed] to allow me to pursue opportunities in my field.

4. Reference
   I request written confirmation that the company will provide a neutral or positive reference.

5. Timing
   I request additional time until [date] to consider the final agreement.

I remain committed to a professional transition and am happy to discuss these requests at your convenience.

Thank you for your consideration.

Sincerely,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'us_more_time',
      title: 'Request More Review Time',
      description: 'Ask for additional time to review the separation agreement',
      category: TemplateCategory.timeline,
      country: Country.us,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Extension - Separation Agreement Review

Thank you for providing the separation agreement for my review.

Given the significance of this decision, I am writing to request an extension of the review period to allow me adequate time to:

1. Thoroughly review all terms and conditions
2. Consult with an attorney if needed
3. Make an informed decision

I respectfully request that the deadline be extended to [proposed date].

[If over 40, include:]
I understand that under the Older Workers Benefit Protection Act (OWBPA), employees over 40 are entitled to at least 21 days to consider a waiver of age discrimination claims. I wish to exercise this right fully.

Please confirm whether this extension is acceptable.

Thank you for your understanding.

Sincerely,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'us_warn_inquiry',
      title: 'WARN Act Inquiry',
      description: 'Ask about WARN Act compliance',
      category: TemplateCategory.requestInfo,
      country: Country.us,
      content: '''Dear [HR/MANAGER NAME],

Re: Inquiry Regarding WARN Act Notice

I am writing to request information regarding the company's compliance with the Worker Adjustment and Retraining Notification (WARN) Act in connection with the recent layoffs.

Specifically, I would appreciate clarification on:

1. The total number of employees being laid off in this action
2. The total number of employees at this site
3. When advance notice (if any) was provided
4. Whether this constitutes a "plant closing" or "mass layoff" under the WARN Act
5. Whether the company believes it is subject to WARN Act requirements

If the WARN Act applies and the required 60-day notice was not provided, I understand affected employees may be entitled to back pay and benefits for the notice period shortfall.

Please provide this information in writing at your earliest convenience.

Thank you,

[YOUR NAME]
[DATE]''',
    ),
    LetterTemplate(
      id: 'us_reference',
      title: 'Request Reference Letter',
      description: 'Ask for a written reference or confirmation of employment',
      category: TemplateCategory.documentation,
      country: Country.us,
      content: '''Dear [HR/MANAGER NAME],

Re: Request for Reference Letter

As I prepare to transition from [COMPANY NAME], I am writing to request a letter of reference to support my job search.

I would appreciate a letter that includes:
- Confirmation of my employment dates
- My title(s) and primary responsibilities
- A positive characterization of my work performance (if appropriate)

Alternatively, if a formal reference letter is not company policy, I would appreciate:
- Written confirmation of what information will be provided to prospective employers
- Confirmation that the company will provide a neutral reference

I valued my time at [COMPANY NAME] and am committed to a professional departure. Having a written reference would greatly assist my transition.

Thank you for your consideration.

Sincerely,

[YOUR NAME]
[DATE]''',
    ),
  ];
}
