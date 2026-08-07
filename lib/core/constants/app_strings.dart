class AppStrings {
  AppStrings._();

  // App info
  static const String appName = 'ByeByeJob';
  static const String appTagline = 'Navigate your exit with confidence';

  // Navigation
  static const String navHome = 'Home';
  static const String navCalculator = 'Calculator';
  static const String navDocuments = 'Documents';
  static const String navMore = 'More';

  // Common actions
  static const String calculate = 'Calculate';
  static const String compare = 'Compare';
  static const String save = 'Save';
  static const String share = 'Share';
  static const String export = 'Export';
  static const String copy = 'Copy';
  static const String edit = 'Edit';
  static const String delete = 'Delete';
  static const String cancel = 'Cancel';
  static const String confirm = 'Confirm';
  static const String next = 'Next';
  static const String back = 'Back';
  static const String done = 'Done';
  static const String skip = 'Skip';

  // Calculator
  static const String calculatorTitle = 'Redundancy Calculator';
  static const String ukCalculator = 'UK Redundancy Pay';
  static const String usCalculator = 'US Severance';
  static const String enterDetails = 'Enter your employment details';
  static const String yourEstimate = 'Your Estimated Amount';
  static const String breakdown = 'Breakdown';
  static const String howCalculated = 'How we calculated this';

  // Form labels
  static const String startDate = 'Employment Start Date';
  static const String redundancyDate = 'Expected Redundancy Date';
  static const String dateOfBirth = 'Date of Birth';
  static const String annualSalary = 'Annual Salary';
  static const String weeklyPay = 'Weekly Pay';
  static const String accruedHoliday = 'Accrued Holiday Days';
  static const String noticePeriod = 'Contractual Notice Period';
  static const String unusedPTO = 'Unused PTO Days';
  static const String pendingBonus = 'Pending Bonus';

  // Offer comparison
  static const String offerComparison = 'Offer Comparison';
  static const String yourOffer = 'Your Offer';
  static const String statutory = 'Statutory Minimum';
  static const String difference = 'Difference';
  static const String belowMinimum = 'Below minimum';
  static const String aboveMinimum = 'Above minimum';
  static const String meetsMinimum = 'Meets minimum';

  // Checklist
  static const String checklist = 'Your Checklist';
  static const String checklistIntro = 'Tailored to your situation';
  static const String markComplete = 'Mark as complete';
  static const String progress = 'Progress';

  // Eligibility
  static const String eligibility = 'Check Your Eligibility';
  static const String eligibilityIntro =
      'Find out what you may be entitled to';
  static const String youMayBeEligible = 'You may be eligible';
  static const String youMayNotBeEligible = 'You may not be eligible';

  // Red flags
  static const String redFlags = 'Red Flags Check';
  static const String redFlagsIntro =
      'Answer a few questions to identify potential concerns';
  static const String noRedFlags = 'No concerns identified';
  static const String potentialConcerns = 'Potential concerns found';

  // Templates
  static const String templates = 'Letter Templates';
  static const String selectTemplate = 'Select a template';
  static const String customise = 'Customise';
  static const String preview = 'Preview';

  // Documents
  static const String documents = 'Your Documents';
  static const String uploadDocument = 'Upload Document';
  static const String timeline = 'Timeline';
  static const String noDocuments = 'No documents yet';

  // Document explainer
  static const String explainDocument = 'Explain This Document';
  static const String plainEnglish = 'Plain English Summary';
  static const String keyClauses = 'Key Clauses to Notice';
  static const String questionsToAsk = 'Questions to Ask';

  // Meeting prep
  static const String meetingPrep = 'Meeting Preparation';
  static const String consultationQuestions = 'Questions for Your Meeting';
  static const String negotiationTips = 'Negotiation Tips';

  // Reminders
  static const String reminders = 'Reminders';
  static const String addReminder = 'Add Reminder';
  static const String noReminders = 'No dates saved yet';

  /// The app has no notification plugin and schedules nothing, by design. The
  /// screen used to say so nowhere — a bell icon, a button called "Add
  /// Reminder" and a "Due Date" field all imply something will go off, and the
  /// only denial anywhere was a Dart doc comment. Store copy and the privacy
  /// policy were honest while the app was not. This is the app saying it.
  static const String remindersNoAlertsNote =
      'These dates live in this app only. ByeByeJob does not send '
      'notifications or alerts, so check back here.';

  // Disclaimers
  static const String calculatorDisclaimer =
      'This is an estimate for guidance only. Actual amounts may vary. '
      'This does not constitute legal or financial advice.';
  static const String documentDisclaimer =
      'This summary is for informational purposes only and does not '
      'constitute legal advice. Please consult a qualified professional.';
  static const String generalDisclaimer =
      'This app provides general guidance only. Your specific situation '
      'may require professional legal or financial advice.';

  // Reassuring messages
  static const String youreNotAlone =
      "You're not alone. Many people go through this.";
  static const String takeYourTime =
      "Take your time to understand your options.";
  static const String itsNormal =
      "It's normal to feel uncertain. We're here to help.";

  // Empty states
  static const String getStarted = 'Get Started';
  static const String noResults = 'No results found';
}
