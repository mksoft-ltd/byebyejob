/// UK and US statutory rates used by the calculators.
///
/// Every figure here is uprated by an outside body on a known annual cycle, so
/// this file goes stale on a schedule rather than when someone notices. The
/// provenance of each number — source URL and the date it took effect — lives
/// in `assets/data/SOURCES.md`, and `test/statutory_rates_test.dart` pins the
/// headline figures and fails once the next uprating is due.
class StatutoryRates {
  StatutoryRates._();

  /// When a human last checked these against the primary sources.
  static const String lastUpdated = '2026-08-06';

  /// UK figures below apply where the effective date of termination falls on
  /// or after this date. The Employment Rights (Increase of Limits) Order is
  /// made each spring and takes effect on 6 April.
  static const String ukRatesEffectiveFrom = '2026-04-06';

  /// The next 6 April, when the UK limits are uprated again. Pinned by
  /// `test/statutory_rates_test.dart` so the suite fails rather than quietly
  /// paying out last year's cap.
  static final DateTime ukRatesReviewDue = DateTime(2027, 4, 6);

  /// US federal figures below are the IRS/SSA amounts for this tax year.
  static const int usTaxYear = 2026;

  /// The IRS publishes the following year's inflation adjustments each autumn,
  /// so this is when the US block needs rechecking.
  static final DateTime usRatesReviewDue = DateTime(2027, 1, 1);

  // ---------------------------------------------------------------------------
  // UK statutory redundancy pay (2026/27)
  // ---------------------------------------------------------------------------

  /// The "week's pay" cap. £700 in 2024/25, £719 in 2025/26.
  static const double ukWeeklyPayCap = 751.0;

  static const int ukMaxYearsService = 20;

  /// 20 years x 1.5 weeks x the week's pay cap. Stated on GOV.UK as its own
  /// figure, so it is held here rather than recomputed — if the two ever
  /// disagree the test catches it.
  static const double ukMaxStatutoryRedundancy = 22530.0;

  /// Minimum continuous service to qualify. Unchanged: the Employment Rights
  /// Act 2025 cut the *unfair dismissal* qualifying period, not this one.
  static const int ukMinServiceYears = 2;

  /// Termination payments above this are taxable. Never uprated since 1988.
  static const double ukTaxFreeLimit = 30000.0;

  // UK statutory notice (ERA 1996 s86): one week per complete year, floor of
  // one week, ceiling of twelve.
  static const int ukMinNoticeWeeks = 1;
  static const int ukMaxNoticeWeeks = 12;

  // Age bands: weeks of pay earned per year of service in that band.
  static const double ukRateUnder22 = 0.5;
  static const double ukRate22To40 = 1.0;
  static const double ukRateOver41 = 1.5;

  // ---------------------------------------------------------------------------
  // UK unfair dismissal awards (2026/27)
  // ---------------------------------------------------------------------------

  /// Same arithmetic as statutory redundancy, so the same ceiling.
  static const double ukMaxBasicAward = 22530.0;

  /// The award is the lower of this and 52 weeks' actual pay.
  static const double ukMaxCompensatoryAward = 123543.0;

  /// Qualifying service for an ordinary unfair dismissal claim.
  ///
  /// The Employment Rights Act 2025 s25 cuts this to six months, but only
  /// where the termination date falls on or after [ukUnfairDismissalChangeDate]
  /// — it is not in force yet. Pinned by the rates test so this stops being a
  /// silent time bomb.
  static const int ukUnfairDismissalQualifyingYears = 2;
  static final DateTime ukUnfairDismissalChangeDate = DateTime(2027, 1, 1);

  // ---------------------------------------------------------------------------
  // UK income tax (2026/27, rest-of-UK — Scottish bands differ)
  // ---------------------------------------------------------------------------

  // Frozen at these levels through to April 2031.
  static const double ukPersonalAllowance = 12570.0;
  static const double ukBasicRateThreshold = 50270.0;
  static const double ukHigherRateThreshold = 125140.0;
  static const double ukBasicRate = 0.20;
  static const double ukHigherRate = 0.40;
  static const double ukAdditionalRate = 0.45;

  /// Personal allowance drops by £1 for every £2 of income above this.
  static const double ukAllowanceTaperThreshold = 100000.0;

  // ---------------------------------------------------------------------------
  // UK Class 1 employee National Insurance (2026/27)
  // ---------------------------------------------------------------------------

  static const double ukNiPrimaryThreshold = 12570.0;
  static const double ukNiUpperEarningsLimit = 50270.0;
  static const double ukNiBasicRate = 0.08;
  static const double ukNiHigherRate = 0.02;

  // ---------------------------------------------------------------------------
  // US WARN Act — statutory since 1989, not inflation-adjusted
  // ---------------------------------------------------------------------------

  /// An employer is covered at 100+ employees.
  static const int usWarnEmployeeThreshold = 100;

  /// Floor for a covered employment loss at a single site.
  static const int usWarnLayoffThreshold = 50;

  /// Between [usWarnLayoffThreshold] and [usWarnLargeLayoffThreshold] a mass
  /// layoff only triggers notice if it also hits this share of the site's
  /// active workforce.
  static const double usWarnWorkforceShare = 0.33;

  /// At or above this headcount the workforce-share test does not apply.
  static const int usWarnLargeLayoffThreshold = 500;

  static const int usWarnNoticeDays = 60;

  // ---------------------------------------------------------------------------
  // US federal income tax (2026) — Rev. Proc. 2025-32
  // ---------------------------------------------------------------------------

  // The seven TCJA rates were made permanent by the One Big Beautiful Bill Act
  // (2025), so only the bracket boundaries move each year.
  static const List<double> usFederalRates = [
    0.10,
    0.12,
    0.22,
    0.24,
    0.32,
    0.35,
    0.37,
  ];

  /// Top of each band, in taxable income. One shorter than [usFederalRates] —
  /// the last rate runs to infinity.
  static const List<double> usSingleBrackets = [
    12400,
    50400,
    105700,
    201775,
    256225,
    640600,
  ];
  static const List<double> usSingleRates = usFederalRates;

  static const List<double> usMarriedBrackets = [
    24800,
    100800,
    211400,
    403550,
    512450,
    768700,
  ];
  static const List<double> usMarriedRates = usFederalRates;

  /// Head of household has its own schedule. It used to be approximated with
  /// the single brackets, which overstated tax for every HOH filer — the 12%
  /// band alone runs to $67,450 rather than $50,400.
  static const List<double> usHohBrackets = [
    17700,
    67450,
    105700,
    201750,
    256200,
    640600,
  ];
  static const List<double> usHohRates = usFederalRates;

  // US standard deduction (2026)
  static const double usStandardDeductionSingle = 16100.0;
  static const double usStandardDeductionMarried = 32200.0;
  static const double usStandardDeductionHOH = 24150.0;

  // ---------------------------------------------------------------------------
  // US FICA (2026)
  // ---------------------------------------------------------------------------

  static const double usSocialSecurityRate = 0.062;

  /// OASDI taxable maximum. $168,600 in 2024.
  static const double usSocialSecurityWageBase = 184500.0;

  static const double usMedicareRate = 0.0145;
  static const double usAdditionalMedicareRate = 0.009;

  /// Statutory and not indexed, so unchanged since 2013. Employers withhold
  /// above this regardless of filing status.
  static const double usAdditionalMedicareThreshold = 200000.0;

  /// Severance is a supplemental wage, so an employer withholds at this flat
  /// rate rather than at the employee's marginal rate. The calculator reports
  /// an estimated tax *liability*, which is why the two will not match a
  /// paystub — the US notes say so.
  static const double usSupplementalWithholdingRate = 0.22;

  // ---------------------------------------------------------------------------
  // Source URLs (full provenance in assets/data/SOURCES.md)
  // ---------------------------------------------------------------------------

  static const String ukSourceUrl =
      'https://www.gov.uk/calculate-your-redundancy-pay';
  static const String ukRightsUrl = 'https://www.gov.uk/redundancy-your-rights';
  static const String ukLimitsOrderUrl =
      'https://www.legislation.gov.uk/uksi/2026/310/schedule/made';
  static const String ukTaxUrl =
      'https://www.gov.uk/redundancy-your-rights/tax-and-national-insurance';
  static const String usWarnUrl =
      'https://www.dol.gov/general/topic/termination/plantclosings';
  static const String usIrsUrl =
      'https://www.irs.gov/filing/federal-income-tax-rates-and-brackets';
  static const String usSeverancePayUrl =
      'https://www.dol.gov/general/topic/wages/severancepay';
  static const String acasUrl = 'https://www.acas.org.uk/redundancy';
}
