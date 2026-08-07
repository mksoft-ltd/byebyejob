import '../core/constants/statutory_rates.dart';
import '../core/utils/date_utils.dart';
import '../models/country.dart';
import '../models/calculation_result.dart';
import '../models/employment_details.dart';

class CalculationService {
  CalculationService._();

  /// Calculate UK statutory redundancy pay
  ///
  /// [enhancedWeeksPerYear] - Optional company enhanced redundancy (weeks per year of service).
  /// If provided, shows comparison between statutory and enhanced (you receive higher of the two).
  /// [incomeToDate] - Gross income earned this tax year (for accurate tax calculation).
  static CalculationResult calculateUKRedundancy(
    EmploymentDetails details, {
    double? enhancedWeeksPerYear,
    double incomeToDate = 0,
  }) {
    final redundancyDate = details.redundancyDate ?? DateTime.now();
    final yearsOfService = AppDateUtils.yearsBetween(
      details.startDate,
      redundancyDate,
    );

    // Check minimum service requirement
    if (yearsOfService < StatutoryRates.ukMinServiceYears) {
      return CalculationResult(
        country: Country.uk,
        calculatedAt: DateTime.now(),
        lineItems: [
          CalculationLineItem(
            label: 'Statutory Redundancy Pay',
            amount: 0,
            description:
                'Less than ${StatutoryRates.ukMinServiceYears} years service',
            isTaxFree: true,
          ),
        ],
        totalAmount: 0,
        taxFreeAmount: 0,
        taxableAmount: 0,
        estimatedTax: 0,
        netAmount: 0,
        notes: 'You need at least 2 years of continuous service '
            'to qualify for statutory redundancy pay.',
      );
    }

    final items = <CalculationLineItem>[];

    // 1. Calculate Statutory redundancy pay
    final cappedWeeklyPay = details.weeklyPay > StatutoryRates.ukWeeklyPayCap
        ? StatutoryRates.ukWeeklyPayCap
        : details.weeklyPay;

    final age = details.dateOfBirth != null
        ? AppDateUtils.ageAt(details.dateOfBirth!, redundancyDate)
        : 30; // Default assumption if no DOB

    final effectiveYears = yearsOfService > StatutoryRates.ukMaxYearsService
        ? StatutoryRates.ukMaxYearsService
        : yearsOfService;

    // Calculate weeks based on age bands
    double totalWeeks = 0;
    for (int i = 0; i < effectiveYears; i++) {
      final yearAge = age - effectiveYears + i + 1;
      if (yearAge < 22) {
        totalWeeks += StatutoryRates.ukRateUnder22;
      } else if (yearAge >= 41) {
        totalWeeks += StatutoryRates.ukRateOver41;
      } else {
        totalWeeks += StatutoryRates.ukRate22To40;
      }
    }

    final statutoryRedundancy = totalWeeks * cappedWeeklyPay;

    // 2. Calculate Enhanced redundancy (if provided)
    double enhancedRedundancy = 0;
    bool hasEnhanced = enhancedWeeksPerYear != null && enhancedWeeksPerYear > 0;

    if (hasEnhanced) {
      final enhancedWeeks = enhancedWeeksPerYear * yearsOfService;
      enhancedRedundancy = enhancedWeeks * details.weeklyPay;
    }

    // Determine which redundancy pay applies (higher of the two)
    final useEnhanced = hasEnhanced && enhancedRedundancy > statutoryRedundancy;
    final appliedRedundancy = useEnhanced ? enhancedRedundancy : statutoryRedundancy;

    // Add redundancy pay line item (the one that applies)
    if (hasEnhanced) {
      final enhancedWeeks = enhancedWeeksPerYear * yearsOfService;
      items.add(CalculationLineItem(
        label: useEnhanced ? 'Redundancy Pay (Enhanced)' : 'Redundancy Pay (Statutory)',
        amount: appliedRedundancy,
        description: useEnhanced
            ? '${enhancedWeeks.toStringAsFixed(1)} weeks x ${details.country.currencySymbol}${details.weeklyPay.toStringAsFixed(2)}'
            : '${totalWeeks.toStringAsFixed(1)} weeks x ${details.country.currencySymbol}${cappedWeeklyPay.toStringAsFixed(2)}',
        isTaxFree: true,
        formula: useEnhanced
            ? 'Enhanced: ${enhancedWeeksPerYear.toStringAsFixed(1)} weeks/year x $yearsOfService years'
            : 'Statutory: Based on $effectiveYears years and age $age',
        sourceUrl: useEnhanced ? null : StatutoryRates.ukSourceUrl,
      ));
    } else {
      items.add(CalculationLineItem(
        label: 'Statutory Redundancy Pay',
        amount: statutoryRedundancy,
        description: '${totalWeeks.toStringAsFixed(1)} weeks x '
            '${details.country.currencySymbol}${cappedWeeklyPay.toStringAsFixed(2)}',
        isTaxFree: true,
        formula: 'Based on $effectiveYears years of service and age $age',
        sourceUrl: StatutoryRates.ukSourceUrl,
      ));
    }

    // 3. Statutory notice pay
    final noticeWeeks = yearsOfService.clamp(
      StatutoryRates.ukMinNoticeWeeks,
      StatutoryRates.ukMaxNoticeWeeks,
    );
    final statutoryNoticePay = noticeWeeks * details.weeklyPay;

    // Check if contractual notice is higher
    final contractualNoticeWeeks = details.contractualNoticeDays / 7;
    final useContractual = contractualNoticeWeeks > noticeWeeks;
    final finalNoticePay =
        useContractual ? contractualNoticeWeeks * details.weeklyPay : statutoryNoticePay;

    items.add(CalculationLineItem(
      label: 'Notice Pay',
      amount: finalNoticePay,
      description: useContractual
          ? 'Contractual: ${contractualNoticeWeeks.toStringAsFixed(1)} weeks'
          : 'Statutory: $noticeWeeks weeks',
      isTaxFree: false,
    ));

    // 4. Holiday pay
    double holidayPay = 0;
    if (details.accruedHolidayDays > 0) {
      final dailyRate = details.annualSalary / 260; // Approx working days
      holidayPay = dailyRate * details.accruedHolidayDays;

      items.add(CalculationLineItem(
        label: 'Accrued Holiday Pay',
        amount: holidayPay,
        description: '${details.accruedHolidayDays} days x '
            '${details.country.currencySymbol}${dailyRate.toStringAsFixed(2)}',
        isTaxFree: false,
      ));
    }

    // Calculate totals
    final totalGross = appliedRedundancy + finalNoticePay + holidayPay;

    // Tax calculation:
    // - Redundancy pay: First £30,000 is tax-free, excess is taxable as income
    // - Notice pay & holiday pay: Fully taxable as employment income (subject to tax + NI)
    final redundancyTaxable = appliedRedundancy > StatutoryRates.ukTaxFreeLimit
        ? appliedRedundancy - StatutoryRates.ukTaxFreeLimit
        : 0.0;
    final redundancyTaxFree = appliedRedundancy - redundancyTaxable;

    // Employment income portion (notice + holiday) - subject to both tax and NI
    final employmentIncome = finalNoticePay + holidayPay;

    // Calculate income tax using UK tax bands
    final taxBreakdown = _calculateUKTax(
      incomeToDate: incomeToDate,
      employmentIncome: employmentIncome,
      redundancyTaxable: redundancyTaxable,
    );

    final totalTaxFree = redundancyTaxFree;
    final totalTaxable = redundancyTaxable + employmentIncome;

    final netAmount = totalGross - taxBreakdown.totalDeductions;

    return CalculationResult(
      country: Country.uk,
      calculatedAt: DateTime.now(),
      lineItems: items,
      totalAmount: totalGross,
      taxFreeAmount: totalTaxFree,
      taxableAmount: totalTaxable,
      estimatedTax: taxBreakdown.totalIncomeTax,
      netAmount: netAmount,
      statutoryRedundancyAmount: statutoryRedundancy,
      enhancedRedundancyAmount: enhancedRedundancy,
      hasEnhancedComparison: hasEnhanced,
      taxBreakdown: taxBreakdown,
      notes: _buildUKNotes(
        hasEnhanced: hasEnhanced,
        useEnhanced: useEnhanced,
        incomeToDate: incomeToDate,
      ),
    );
  }

  /// Calculate UK income tax and NI based on tax bands
  static TaxBreakdown _calculateUKTax({
    required double incomeToDate,
    required double employmentIncome,
    required double redundancyTaxable,
  }) {
    // Total taxable income for redundancy payment portions
    final newTaxableIncome = employmentIncome + redundancyTaxable;

    // Calculate personal allowance (tapers for income over £100k)
    final totalIncome = incomeToDate + newTaxableIncome;
    double personalAllowance = StatutoryRates.ukPersonalAllowance;
    if (totalIncome > StatutoryRates.ukAllowanceTaperThreshold) {
      final reduction = (totalIncome - StatutoryRates.ukAllowanceTaperThreshold) / 2;
      personalAllowance = (personalAllowance - reduction).clamp(0, personalAllowance);
    }

    // Calculate how much of the personal allowance is already used
    final allowanceUsed = incomeToDate.clamp(0, personalAllowance);
    final allowanceRemaining = personalAllowance - allowanceUsed;

    // Apply remaining allowance to new income
    final taxableAfterAllowance = (newTaxableIncome - allowanceRemaining).clamp(0, double.infinity);

    // Which band the new income lands in depends on where the year's existing
    // income already left off, which is tracked as `currentPosition` below.

    // Calculate tax on the new income based on cumulative position
    double taxAtBasic = 0;
    double taxAtHigher = 0;
    double taxAtAdditional = 0;
    double incomeInBasicBand = 0;
    double incomeInHigherBand = 0;
    double incomeInAdditionalBand = 0;

    // Basic rate band: £12,571 - £50,270 (£37,700 width)
    final basicBandStart = StatutoryRates.ukPersonalAllowance;
    final basicBandEnd = StatutoryRates.ukBasicRateThreshold;
    final higherBandEnd = StatutoryRates.ukHigherRateThreshold;

    // Where does existing income place us?
    final existingEndPosition = incomeToDate;

    // Calculate tax on new income
    double remainingNewIncome = taxableAfterAllowance.toDouble();
    double currentPosition = existingEndPosition;

    // Tax in basic rate band (up to £50,270)
    if (currentPosition < basicBandEnd && remainingNewIncome > 0) {
      final spaceInBasicBand = basicBandEnd - currentPosition.clamp(basicBandStart, basicBandEnd);
      incomeInBasicBand = remainingNewIncome.clamp(0, spaceInBasicBand);
      taxAtBasic = incomeInBasicBand * StatutoryRates.ukBasicRate;
      remainingNewIncome -= incomeInBasicBand;
      currentPosition += incomeInBasicBand;
    }

    // Tax in higher rate band (£50,271 - £125,140)
    if (currentPosition < higherBandEnd && remainingNewIncome > 0) {
      final spaceInHigherBand = higherBandEnd - currentPosition.clamp(basicBandEnd, higherBandEnd);
      incomeInHigherBand = remainingNewIncome.clamp(0, spaceInHigherBand);
      taxAtHigher = incomeInHigherBand * StatutoryRates.ukHigherRate;
      remainingNewIncome -= incomeInHigherBand;
      currentPosition += incomeInHigherBand;
    }

    // Tax in additional rate band (over £125,140)
    if (remainingNewIncome > 0) {
      incomeInAdditionalBand = remainingNewIncome;
      taxAtAdditional = incomeInAdditionalBand * StatutoryRates.ukAdditionalRate;
    }

    final totalIncomeTax = taxAtBasic + taxAtHigher + taxAtAdditional;

    // Calculate National Insurance on employment income only
    // (redundancy pay over £30k is not subject to NI)
    double nationalInsurance = 0;
    if (employmentIncome > 0) {
      // NI is calculated on a per-payment basis, but for annual estimate:
      // Primary threshold: £12,570/year, Upper earnings limit: £50,270/year
      // We calculate NI on just the employment income portion

      final niThreshold = StatutoryRates.ukNiPrimaryThreshold;
      final niUpper = StatutoryRates.ukNiUpperEarningsLimit;

      // Check cumulative position for NI
      final existingNiPosition = incomeToDate;
      double remainingEmploymentIncome = employmentIncome;
      double currentNiPosition = existingNiPosition;

      // NI at basic rate (8%) between threshold and upper limit
      if (currentNiPosition < niUpper && remainingEmploymentIncome > 0) {
        final niBasicStart = currentNiPosition.clamp(niThreshold, niUpper);
        final spaceInNiBasicBand = niUpper - niBasicStart;
        final incomeInNiBasicBand = remainingEmploymentIncome.clamp(0, spaceInNiBasicBand);

        // Only pay NI on amount above threshold if not already above
        double niableInBasicBand = incomeInNiBasicBand.toDouble();
        if (currentNiPosition < niThreshold) {
          final belowThreshold = niThreshold - currentNiPosition;
          niableInBasicBand = (incomeInNiBasicBand - belowThreshold).clamp(0.0, incomeInNiBasicBand).toDouble();
        }

        nationalInsurance += niableInBasicBand * StatutoryRates.ukNiBasicRate;
        remainingEmploymentIncome -= incomeInNiBasicBand;
        currentNiPosition += incomeInNiBasicBand;
      }

      // NI at higher rate (2%) above upper limit
      if (remainingEmploymentIncome > 0) {
        nationalInsurance += remainingEmploymentIncome * StatutoryRates.ukNiHigherRate;
      }
    }

    final totalDeductions = totalIncomeTax + nationalInsurance;

    return TaxBreakdown(
      incomeToDate: incomeToDate,
      redundancyTaxable: redundancyTaxable,
      totalTaxableIncome: totalIncome,
      personalAllowance: personalAllowance,
      taxAtBasicRate: taxAtBasic,
      taxAtHigherRate: taxAtHigher,
      taxAtAdditionalRate: taxAtAdditional,
      totalIncomeTax: totalIncomeTax,
      nationalInsurance: nationalInsurance,
      totalDeductions: totalDeductions,
      incomeInBasicBand: incomeInBasicBand,
      incomeInHigherBand: incomeInHigherBand,
      incomeInAdditionalBand: incomeInAdditionalBand,
    );
  }

  static String _buildUKNotes({
    required bool hasEnhanced,
    required bool useEnhanced,
    required double incomeToDate,
  }) {
    final buffer = StringBuffer();

    if (hasEnhanced) {
      if (useEnhanced) {
        buffer.writeln('Your enhanced package is higher than statutory minimum.');
      } else {
        buffer.writeln('Statutory minimum is higher than company offer - you receive statutory.');
      }
    }

    buffer.write('First £${StatutoryRates.ukTaxFreeLimit.toStringAsFixed(0)} of redundancy pay is tax-free. ');

    if (incomeToDate > 0) {
      buffer.write('Tax calculated based on £${incomeToDate.toStringAsFixed(0)} already earned this tax year.');
    } else {
      buffer.write('Enter your income earned this tax year for accurate tax calculation.');
    }

    return buffer.toString();
  }

  /// Calculate US severance estimate with tax breakdown
  ///
  /// [filingStatus] - 'single', 'married', or 'hoh' (head of household)
  /// [incomeToDate] - Gross income earned this year (for accurate tax calculation)
  /// [stateTaxRate] - Optional state income tax rate (e.g., 0.05 for 5%)
  static CalculationResult calculateUSSeverance(
    EmploymentDetails details, {
    double? severanceWeeksPerYear,
    double? flatSeveranceAmount,
    String filingStatus = 'single',
    double incomeToDate = 0,
    double stateTaxRate = 0,
  }) {
    final redundancyDate = details.redundancyDate ?? DateTime.now();
    final yearsOfService = AppDateUtils.yearsBetween(
      details.startDate,
      redundancyDate,
    );

    final items = <CalculationLineItem>[];
    double severancePay = 0;

    // 1. Severance pay (if formula provided)
    if (severanceWeeksPerYear != null && severanceWeeksPerYear > 0) {
      final severanceWeeks = severanceWeeksPerYear * yearsOfService;
      severancePay = severanceWeeks * details.weeklyPay;

      items.add(CalculationLineItem(
        label: 'Severance Pay',
        amount: severancePay,
        description: '${severanceWeeks.toStringAsFixed(1)} weeks '
            '($severanceWeeksPerYear per year x $yearsOfService years)',
        isTaxFree: false,
      ));
    } else if (flatSeveranceAmount != null) {
      severancePay = flatSeveranceAmount;
      items.add(CalculationLineItem(
        label: 'Severance Pay',
        amount: flatSeveranceAmount,
        description: 'As per your offer/policy',
        isTaxFree: false,
      ));
    }

    // 2. Unused PTO payout
    double ptoPayout = 0;
    if (details.unusedPTODays > 0) {
      final dailyRate = details.annualSalary / 260;
      ptoPayout = dailyRate * details.unusedPTODays;

      items.add(CalculationLineItem(
        label: 'Unused PTO Payout',
        amount: ptoPayout,
        description: '${details.unusedPTODays} days accrued',
        isTaxFree: false,
      ));
    }

    // 3. Pending bonus
    double bonusPay = 0;
    if (details.pendingBonus > 0) {
      bonusPay = details.pendingBonus;
      items.add(CalculationLineItem(
        label: 'Pending Bonus',
        amount: details.pendingBonus,
        description: 'Check if included in your package',
        isTaxFree: false,
      ));
    }

    // Calculate totals (all taxable in US)
    final totalGross = severancePay + ptoPayout + bonusPay;

    // Calculate US taxes
    final taxBreakdown = _calculateUSTax(
      incomeToDate: incomeToDate,
      severanceIncome: totalGross,
      filingStatus: filingStatus,
      stateTaxRate: stateTaxRate,
    );

    final netAmount = totalGross - taxBreakdown.totalDeductions;

    return CalculationResult(
      country: Country.us,
      calculatedAt: DateTime.now(),
      lineItems: items,
      totalAmount: totalGross,
      taxFreeAmount: 0,
      taxableAmount: totalGross,
      estimatedTax: taxBreakdown.totalIncomeTax,
      netAmount: netAmount,
      taxBreakdown: taxBreakdown,
      notes: _buildUSNotes(incomeToDate: incomeToDate, filingStatus: filingStatus),
    );
  }

  /// Calculate US federal income tax and FICA
  static TaxBreakdown _calculateUSTax({
    required double incomeToDate,
    required double severanceIncome,
    required String filingStatus,
    double stateTaxRate = 0,
  }) {
    // Get the appropriate brackets and deduction based on filing status
    List<double> brackets;
    List<double> rates;
    double standardDeduction;

    switch (filingStatus.toLowerCase()) {
      case 'married':
        brackets = StatutoryRates.usMarriedBrackets;
        rates = StatutoryRates.usMarriedRates;
        standardDeduction = StatutoryRates.usStandardDeductionMarried;
        break;
      case 'hoh':
        brackets = StatutoryRates.usHohBrackets;
        rates = StatutoryRates.usHohRates;
        standardDeduction = StatutoryRates.usStandardDeductionHOH;
        break;
      default: // single
        brackets = StatutoryRates.usSingleBrackets;
        rates = StatutoryRates.usSingleRates;
        standardDeduction = StatutoryRates.usStandardDeductionSingle;
    }

    // Calculate how much of standard deduction is already used
    final deductionUsed = incomeToDate.clamp(0, standardDeduction);
    final deductionRemaining = standardDeduction - deductionUsed;

    // Taxable income after deduction
    final taxableNewIncome = (severanceIncome - deductionRemaining).clamp(0.0, double.infinity);

    // Calculate existing taxable income (for bracket positioning)
    final existingTaxableIncome = (incomeToDate - standardDeduction).clamp(0.0, double.infinity);

    // Calculate federal income tax on new income
    final taxResult = _calculateFederalTax(
      existingTaxableIncome: existingTaxableIncome,
      newTaxableIncome: taxableNewIncome,
      brackets: brackets,
      rates: rates,
    );

    // Calculate FICA (Social Security + Medicare) on severance
    // Note: Severance is subject to FICA in most cases
    final ficaResult = _calculateFICA(
      incomeToDate: incomeToDate,
      newIncome: severanceIncome,
    );

    // State tax (simplified - flat rate on new income)
    final stateTax = severanceIncome * stateTaxRate;

    final totalDeductions = taxResult['totalTax']! + ficaResult['totalFica']! + stateTax;

    return TaxBreakdown(
      incomeToDate: incomeToDate,
      redundancyTaxable: severanceIncome,
      totalTaxableIncome: incomeToDate + severanceIncome,
      personalAllowance: 0, // US uses standard deduction instead
      standardDeduction: standardDeduction,
      taxAtBasicRate: taxResult['taxByBracket']!.isNotEmpty ? taxResult['taxByBracket']![0] : 0,
      taxAtHigherRate: taxResult['taxByBracket']!.length > 2 ? taxResult['taxByBracket']![2] : 0,
      taxAtAdditionalRate: stateTax, // Reuse for state tax display
      totalIncomeTax: taxResult['totalTax']!,
      nationalInsurance: ficaResult['totalFica']!, // Reuse for FICA
      socialSecurityTax: ficaResult['socialSecurity']!,
      medicareTax: ficaResult['medicare']!,
      totalDeductions: totalDeductions,
      taxByBracket: taxResult['taxByBracket']!,
      incomeByBracket: taxResult['incomeByBracket']!,
      filingStatus: filingStatus,
    );
  }

  /// Calculate federal income tax based on brackets
  static Map<String, dynamic> _calculateFederalTax({
    required double existingTaxableIncome,
    required double newTaxableIncome,
    required List<double> brackets,
    required List<double> rates,
  }) {
    List<double> taxByBracket = List.filled(rates.length, 0);
    List<double> incomeByBracket = List.filled(rates.length, 0);

    double remainingIncome = newTaxableIncome;
    double currentPosition = existingTaxableIncome;
    double totalTax = 0;

    for (int i = 0; i < rates.length && remainingIncome > 0; i++) {
      double bracketStart = i == 0 ? 0 : brackets[i - 1];
      double bracketEnd = i < brackets.length ? brackets[i] : double.infinity;

      // Skip brackets we're already past
      if (currentPosition >= bracketEnd) continue;

      // How much space is left in this bracket?
      double startInBracket = currentPosition.clamp(bracketStart, bracketEnd);
      double spaceInBracket = bracketEnd - startInBracket;

      // How much of our income falls in this bracket?
      double incomeInBracket = remainingIncome.clamp(0, spaceInBracket);

      // Calculate tax for this bracket
      double taxInBracket = incomeInBracket * rates[i];

      taxByBracket[i] = taxInBracket;
      incomeByBracket[i] = incomeInBracket;
      totalTax += taxInBracket;

      remainingIncome -= incomeInBracket;
      currentPosition += incomeInBracket;
    }

    return {
      'totalTax': totalTax,
      'taxByBracket': taxByBracket,
      'incomeByBracket': incomeByBracket,
    };
  }

  /// Calculate FICA taxes (Social Security + Medicare)
  static Map<String, double> _calculateFICA({
    required double incomeToDate,
    required double newIncome,
  }) {
    // Social Security: 6.2% up to the year's OASDI taxable maximum.
    double socialSecurity = 0;
    final ssWageBase = StatutoryRates.usSocialSecurityWageBase;

    if (incomeToDate < ssWageBase) {
      final remainingWageBase = ssWageBase - incomeToDate;
      final ssableIncome = newIncome.clamp(0, remainingWageBase);
      socialSecurity = ssableIncome * StatutoryRates.usSocialSecurityRate;
    }

    // Medicare: 1.45% on all income, plus 0.9% on income over $200k
    double medicare = newIncome * StatutoryRates.usMedicareRate;

    // Additional Medicare tax
    final additionalThreshold = StatutoryRates.usAdditionalMedicareThreshold;
    if (incomeToDate + newIncome > additionalThreshold) {
      final additionalIncome = (incomeToDate + newIncome - additionalThreshold)
          .clamp(0, newIncome);
      medicare += additionalIncome * StatutoryRates.usAdditionalMedicareRate;
    }

    return {
      'socialSecurity': socialSecurity,
      'medicare': medicare,
      'totalFica': socialSecurity + medicare,
    };
  }

  static String _buildUSNotes({
    required double incomeToDate,
    required String filingStatus,
  }) {
    final buffer = StringBuffer();

    buffer.write('All severance pay is taxable as ordinary income. ');

    final statusLabel = filingStatus == 'married'
        ? 'Married Filing Jointly'
        : filingStatus == 'hoh'
            ? 'Head of Household'
            : 'Single';

    buffer.write('Filing status: $statusLabel. ');

    if (incomeToDate > 0) {
      buffer.write('Tax calculated based on \$${incomeToDate.toStringAsFixed(0)} already earned this year.');
    } else {
      buffer.write('Enter your YTD income for accurate tax calculation.');
    }

    buffer.write(' State taxes not included (vary by state).');

    // Bracket maths gives an annual liability. Payroll does something else
    // entirely with severance — it is a supplemental wage, withheld at a flat
    // rate — so without this line the figure above looks like a broken promise
    // when the actual payment lands.
    final withholding =
        (StatutoryRates.usSupplementalWithholdingRate * 100).toStringAsFixed(0);
    buffer.write(' This is an estimated tax liability for the year, not your '
        'take-home: employers withhold severance at a flat $withholding% '
        'supplemental rate, so your payslip will differ and the balance '
        'settles when you file.');

    return buffer.toString();
  }

  /// Check federal WARN Act applicability.
  ///
  /// Federal only. Many states run a mini-WARN with lower headcount thresholds
  /// and longer notice, so a "not covered" answer here is not the whole story
  /// and the UI says as much.
  static WarnActResult checkWarnAct({
    required int employerSize,
    required int layoffSize,
    required bool is60DayNoticeGiven,
  }) {
    final isEmployerCovered =
        employerSize >= StatutoryRates.usWarnEmployeeThreshold;

    // A layoff of 500 or more is covered on headcount alone. Below that it has
    // to clear both the 50-employee floor and a third of the site's active
    // workforce — 60 people out of 1,000 is not a federal mass layoff, which
    // the plain "50 or more" test used to get wrong.
    final meetsLayoffFloor = layoffSize >= StatutoryRates.usWarnLayoffThreshold;
    final meetsWorkforceShare = employerSize > 0 &&
        layoffSize >= employerSize * StatutoryRates.usWarnWorkforceShare;
    final isLargeLayoff = layoffSize >= StatutoryRates.usWarnLargeLayoffThreshold;
    final isLayoffCovered =
        isLargeLayoff || (meetsLayoffFloor && meetsWorkforceShare);

    final isCovered = isEmployerCovered && isLayoffCovered;

    return WarnActResult(
      isApplicable: isCovered,
      employerMeetsThreshold: isEmployerCovered,
      layoffMeetsThreshold: isLayoffCovered,
      meetsWorkforceShare: isLargeLayoff || meetsWorkforceShare,
      noticeProvided: is60DayNoticeGiven,
      potentialViolation: isCovered && !is60DayNoticeGiven,
    );
  }
}

class WarnActResult {
  const WarnActResult({
    required this.isApplicable,
    required this.employerMeetsThreshold,
    required this.layoffMeetsThreshold,
    required this.meetsWorkforceShare,
    required this.noticeProvided,
    required this.potentialViolation,
  });

  final bool isApplicable;
  final bool employerMeetsThreshold;

  /// The layoff clears the federal size test as a whole.
  final bool layoffMeetsThreshold;

  /// The layoff is either 500+ or at least a third of the site's workforce.
  /// False with [employerMeetsThreshold] true is the common near-miss: a big
  /// employer shedding 50-odd people out of thousands.
  final bool meetsWorkforceShare;

  final bool noticeProvided;
  final bool potentialViolation;
}
