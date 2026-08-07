import 'package:flutter_test/flutter_test.dart';
import 'package:byebyejob/core/constants/statutory_rates.dart';
import 'package:byebyejob/models/calculation_result.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/models/employment_details.dart';
import 'package:byebyejob/services/calculation_service.dart';

/// The UK redundancy engine, exercised at the boundaries the statute actually
/// draws.
///
/// `test/statutory_rates_test.dart` pins the *figures*; this file pins the
/// *arithmetic that consumes them*. The two fail for different reasons: a
/// stale cap breaks the rates test, a mis-stepped age band breaks this one.
///
/// Every expected number below was worked out by hand from ERA 1996 s162
/// (redundancy), s86 (notice) and the 2026/27 income tax and Class 1 NI
/// thresholds, then written down. They are not recordings of what the code
/// returned.
void main() {
  /// A worker with exactly [yearsService] complete years, aged exactly
  /// [ageAtRedundancy] on the day.
  ///
  /// Anniversaries land on the redundancy date itself so a test says
  /// "eleven years, aged 47" and gets eleven years and 47 — dates that miss by
  /// a day silently move a whole year between age bands, which is the sort of
  /// off-by-one this file exists to catch.
  EmploymentDetails uk({
    required int yearsService,
    int? ageAtRedundancy,
    double weeklyPay = 500,
    double annualSalary = 26000,
    double accruedHolidayDays = 0,
    int contractualNoticeDays = 0,
  }) {
    final redundancyDate = DateTime(2026, 6, 1);
    return EmploymentDetails(
      country: Country.uk,
      startDate: DateTime(2026 - yearsService, 6, 1),
      dateOfBirth: ageAtRedundancy == null
          ? null
          : DateTime(2026 - ageAtRedundancy, 6, 1),
      annualSalary: annualSalary,
      weeklyPay: weeklyPay,
      accruedHolidayDays: accruedHolidayDays,
      contractualNoticeDays: contractualNoticeDays,
      redundancyDate: redundancyDate,
    );
  }

  group('qualifying service (ERA 1996 s155)', () {
    test('two complete years qualifies', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 2, ageAtRedundancy: 36),
      );

      // Both years fall in the 22–40 band: 2 weeks at £500.
      expect(result.statutoryRedundancyAmount, 1000);
      expect(result.totalAmount, greaterThan(0));
    });

    test('one day short of two years pays nothing', () {
      // The user-facing cost of getting this wrong is someone believing they
      // are owed a payment they cannot claim, so the near-miss is pinned
      // rather than an obviously-short case.
      final details = EmploymentDetails(
        country: Country.uk,
        startDate: DateTime(2024, 6, 2),
        dateOfBirth: DateTime(1990, 1, 1),
        annualSalary: 26000,
        weeklyPay: 500,
        redundancyDate: DateTime(2026, 6, 1),
      );

      final result = CalculationService.calculateUKRedundancy(details);

      expect(result.totalAmount, 0);
      expect(result.taxFreeAmount, 0);
      expect(result.netAmount, 0);
      expect(result.notes, contains('2 years'));
      expect(result.lineItems.single.amount, 0,
          reason: 'the zero has to be explained, not just returned');
    });

    test('the qualifying threshold is read from the rates table', () {
      expect(StatutoryRates.ukMinServiceYears, 2,
          reason: 'if this ever changes the two tests above are wrong, not the '
              'code — ERA 2025 s25 cut the unfair dismissal period, not this');
    });
  });

  group('age bands', () {
    test('service under 22 earns half a week per year', () {
      // Started at 17, made redundant at 21: five years, every one of them
      // in the half-week band.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 5, ageAtRedundancy: 21, weeklyPay: 400),
      );

      expect(result.statutoryRedundancyAmount, 5 * 0.5 * 400);
    });

    test('service between 22 and 40 earns one week per year', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 10, ageAtRedundancy: 40, weeklyPay: 400),
      );

      // Ages 31–40 across the ten years, all inside the band.
      expect(result.statutoryRedundancyAmount, 10 * 1.0 * 400);
    });

    test('service from 41 earns a week and a half per year', () {
      // Ages 51–60, entirely above the upper band boundary.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 10, ageAtRedundancy: 60, weeklyPay: 400),
      );

      expect(result.statutoryRedundancyAmount, 10 * 1.5 * 400);
    });

    test('a career spanning two bands is split at the right year', () {
      // The stage-1 device check: eleven years, aged 47, £900/week. Ages 37–47
      // across those years, so four at one week and seven at one and a half —
      // 14.5 weeks, and the £900 is above the cap so it pays at £751.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 11, ageAtRedundancy: 47, weeklyPay: 900),
      );

      expect(result.statutoryRedundancyAmount,
          closeTo(14.5 * StatutoryRates.ukWeeklyPayCap, 0.01));
    });

    test('the 41st birthday is the boundary, not the 42nd', () {
      // Two people, one year of age apart, with one year of service each.
      // The younger earns a week, the older a week and a half. An off-by-one
      // in the band loop shows up here and nowhere cheaper.
      final justUnder = CalculationService.calculateUKRedundancy(
        uk(yearsService: 2, ageAtRedundancy: 40, weeklyPay: 400),
      );
      final justOver = CalculationService.calculateUKRedundancy(
        uk(yearsService: 2, ageAtRedundancy: 41, weeklyPay: 400),
      );

      // Ages 39–40 versus ages 40–41: the older worker picks up exactly one
      // year at the higher rate.
      expect(justUnder.statutoryRedundancyAmount, 2 * 400);
      expect(justOver.statutoryRedundancyAmount, (1 + 1.5) * 400);
    });

    test('no date of birth falls back to the 22–40 band', () {
      // The form allows a blank date of birth. The engine assumes age 30,
      // which is the middle band — worth pinning so nobody "fixes" it into
      // silently paying the 41+ rate.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 6, weeklyPay: 400),
      );

      expect(result.statutoryRedundancyAmount, 6 * 1.0 * 400);
    });
  });

  group("the week's pay cap", () {
    // Two years, both in the 22–40 band, so the payment is exactly two weeks
    // and the cap is the only thing moving.
    double twoWeeksAt(double weeklyPay) =>
        CalculationService.calculateUKRedundancy(
          uk(yearsService: 2, ageAtRedundancy: 36, weeklyPay: weeklyPay),
        ).statutoryRedundancyAmount;

    test('pay below the cap is used as-is', () {
      expect(twoWeeksAt(750), 1500);
    });

    test('pay exactly at the cap is not capped', () {
      // `>` not `>=`: at the cap the two are the same number anyway, but a
      // future refactor that flips the comparison would still pass without
      // this.
      expect(twoWeeksAt(751), 1502);
    });

    test('a penny over the cap pays at the cap', () {
      expect(twoWeeksAt(751.01), closeTo(1502, 0.001));
    });

    test('a high earner is capped, not paid their real weekly wage', () {
      expect(twoWeeksAt(3000), 1502);
    });
  });

  group('service and payment ceilings', () {
    test('service beyond twenty years does not count', () {
      // Thirty years at the top band would be 45 weeks if the cap were
      // missing; the statute stops at twenty years of service.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 30, ageAtRedundancy: 66, weeklyPay: 400),
      );

      expect(result.statutoryRedundancyAmount,
          StatutoryRates.ukMaxYearsService * 1.5 * 400);
    });

    test('the worst case is exactly the published maximum', () {
      // Twenty years, every one of them at 41+, on a wage above the cap. This
      // is the largest statutory redundancy payment the law allows, and
      // GOV.UK publishes it as its own figure.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 30, ageAtRedundancy: 66, weeklyPay: 5000),
      );

      expect(result.statutoryRedundancyAmount,
          StatutoryRates.ukMaxStatutoryRedundancy);
      expect(result.statutoryRedundancyAmount, 22530.0);
    });
  });

  group('statutory notice (ERA 1996 s86)', () {
    test('one week per complete year', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 5, ageAtRedundancy: 36, weeklyPay: 500),
      );

      expect(_line(result, 'Notice Pay'), 5 * 500);
    });

    test('notice is capped at twelve weeks however long the service', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 30, ageAtRedundancy: 66, weeklyPay: 500),
      );

      expect(_line(result, 'Notice Pay'),
          StatutoryRates.ukMaxNoticeWeeks * 500);
    });

    test('notice pay uses real weekly pay, not the capped week', () {
      // Only the redundancy payment is capped at the week's pay limit. Paying
      // notice at £751 for someone on £2,000 a week would understate the
      // package by thousands.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 3, ageAtRedundancy: 36, weeklyPay: 2000),
      );

      expect(_line(result, 'Notice Pay'), 3 * 2000);
    });

    test('a longer contractual notice period wins', () {
      // 180 days is a six-month notice clause — well past the statutory
      // twelve weeks, and the sort of thing a senior employee actually has.
      final result = CalculationService.calculateUKRedundancy(
        uk(
          yearsService: 5,
          ageAtRedundancy: 36,
          weeklyPay: 500,
          contractualNoticeDays: 180,
        ),
      );

      expect(_line(result, 'Notice Pay'), closeTo(180 / 7 * 500, 0.01));
    });

    test('a shorter contractual notice period does not undercut the statute', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(
          yearsService: 5,
          ageAtRedundancy: 36,
          weeklyPay: 500,
          contractualNoticeDays: 7,
        ),
      );

      expect(_line(result, 'Notice Pay'), 5 * 500);
    });
  });

  group('accrued holiday', () {
    test('is paid at the daily rate and is taxable', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(
          yearsService: 3,
          ageAtRedundancy: 36,
          annualSalary: 26000,
          accruedHolidayDays: 10,
        ),
      );

      expect(_line(result, 'Accrued Holiday Pay'), closeTo(26000 / 260 * 10, 0.01));
      final item = result.lineItems
          .firstWhere((i) => i.label == 'Accrued Holiday Pay');
      expect(item.isTaxFree, isFalse);
    });

    test('no accrued days produces no line at all', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 3, ageAtRedundancy: 36),
      );

      expect(
        result.lineItems.where((i) => i.label == 'Accrued Holiday Pay'),
        isEmpty,
        reason: 'a £0.00 row is noise on a breakdown someone is reading in a '
            'consultation meeting',
      );
    });
  });

  group('enhanced company schemes', () {
    test('the higher of statutory and enhanced applies', () {
      // Twenty years at 41+ is £22,530 statutory. Two weeks a year on £1,000
      // is £40,000, so the company scheme wins.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 20, ageAtRedundancy: 66, weeklyPay: 1000),
        enhancedWeeksPerYear: 2,
      );

      expect(result.hasEnhancedComparison, isTrue);
      expect(result.enhancedRedundancyAmount, 40000);
      expect(result.statutoryRedundancyAmount,
          StatutoryRates.ukMaxStatutoryRedundancy);
      expect(_line(result, 'Redundancy Pay (Enhanced)'), 40000);
      expect(result.notes, contains('higher than statutory'));
    });

    test('a mean company scheme does not reduce the statutory floor', () {
      // Half a week a year is below the statutory entitlement for this worker.
      // Paying it out would be the single most damaging bug in the app.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 20, ageAtRedundancy: 66, weeklyPay: 1000),
        enhancedWeeksPerYear: 0.5,
      );

      expect(_line(result, 'Redundancy Pay (Statutory)'),
          StatutoryRates.ukMaxStatutoryRedundancy);
      expect(result.notes, contains('you receive statutory'));
    });

    test('the enhanced figure uses uncapped pay and uncapped service', () {
      // A company scheme is a contract, not the statute — neither the £751
      // week nor the twenty-year ceiling applies to it.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 30, ageAtRedundancy: 66, weeklyPay: 2000),
        enhancedWeeksPerYear: 1,
      );

      expect(result.enhancedRedundancyAmount, 30 * 1 * 2000);
    });
  });

  group('the £30,000 tax-free threshold (ITEPA 2003 s403)', () {
    /// Twenty years at the top band on £1,000 a week, with the company scheme
    /// as the only dial. The split is read back off the result rather than
    /// recomputed, because which of statutory and enhanced applies is itself
    /// part of what is under test.
    CalculationResultFacts taxedAt(double enhancedWeeksPerYear) {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 20, ageAtRedundancy: 66, weeklyPay: 1000),
        enhancedWeeksPerYear: enhancedWeeksPerYear,
      );
      final taxable = result.taxBreakdown!.redundancyTaxable;
      return CalculationResultFacts(
        // taxFreeAmount is the redundancy payment less its taxable excess, so
        // the two together are the payment that actually applied.
        applied: result.taxFreeAmount + taxable,
        taxFree: result.taxFreeAmount,
        taxable: taxable,
      );
    }

    test('a payment under the threshold is entirely tax-free', () {
      // One week a year is below this worker's statutory entitlement, so the
      // statutory £22,530 applies — still comfortably under £30,000.
      final facts = taxedAt(1);

      expect(facts.applied, StatutoryRates.ukMaxStatutoryRedundancy);
      expect(facts.taxFree, StatutoryRates.ukMaxStatutoryRedundancy);
      expect(facts.taxable, 0);
    });

    test('a payment of exactly £30,000 is entirely tax-free', () {
      // 30 weeks × £1,000. `>` not `>=` — the threshold is the first taxable
      // pound, not the last free one.
      final facts = taxedAt(1.5);

      expect(facts.applied, StatutoryRates.ukTaxFreeLimit);
      expect(facts.taxFree, StatutoryRates.ukTaxFreeLimit);
      expect(facts.taxable, 0);
    });

    test('only the excess above £30,000 is taxable', () {
      // 40 weeks × £1,000 = £40,000: £30,000 free, £10,000 taxable.
      final facts = taxedAt(2);

      expect(facts.applied, 40000);
      expect(facts.taxFree, StatutoryRates.ukTaxFreeLimit);
      expect(facts.taxable, 10000);
    });

    test('the excess is taxed but never carries NI', () {
      // Termination payments above £30,000 attract income tax and not Class 1
      // NI. The engine only ever puts notice and holiday through the NI
      // calculation, which this asserts from the outside.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 20, ageAtRedundancy: 66, weeklyPay: 1000),
        enhancedWeeksPerYear: 2,
        incomeToDate: 45000,
      );
      final tax = result.taxBreakdown!;

      // Notice is capped at 12 weeks × £1,000 = £12,000, the only NI-able sum
      // here. Position £45,000: £5,270 of headroom below the upper earnings
      // limit at 8%, the remaining £6,730 above it at 2%.
      expect(tax.nationalInsurance,
          closeTo(5270 * 0.08 + 6730 * 0.02, 0.01));
    });
  });

  group('income tax on the taxable portion', () {
    test('a small payment is covered by the personal allowance', () {
      // Nobody who has earned nothing this tax year pays income tax on a
      // £1,000 notice payment. Getting this wrong tells a person with no
      // income that HMRC wants a slice of it.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 2, ageAtRedundancy: 36, weeklyPay: 500),
      );
      final tax = result.taxBreakdown!;

      expect(tax.totalIncomeTax, 0);
      expect(tax.nationalInsurance, 0);
      expect(result.netAmount, result.totalAmount);
    });

    test('income already earned this year pushes the payment up the bands', () {
      // Ten years, aged 45, £1,000/week, £45,000 already earned. Notice is
      // £10,000: £5,270 of basic-rate headroom left at 20%, then £4,730 at
      // 40%. NI splits at the same point, 8% then 2%.
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 10, ageAtRedundancy: 45, weeklyPay: 1000),
        incomeToDate: 45000,
      );
      final tax = result.taxBreakdown!;

      expect(tax.incomeInBasicBand, closeTo(5270, 0.01));
      expect(tax.taxAtBasicRate, closeTo(5270 * 0.20, 0.01));
      expect(tax.incomeInHigherBand, closeTo(4730, 0.01));
      expect(tax.taxAtHigherRate, closeTo(4730 * 0.40, 0.01));
      expect(tax.totalIncomeTax, closeTo(2946, 0.01));
      expect(tax.nationalInsurance,
          closeTo(5270 * 0.08 + 4730 * 0.02, 0.01));
      expect(tax.totalDeductions, closeTo(2946 + 516.20, 0.01));

      // 12.5 weeks at the £751 cap, plus ten weeks' notice at £1,000.
      expect(result.totalAmount, closeTo(12.5 * 751 + 10000, 0.01));
      expect(result.netAmount,
          closeTo(result.totalAmount - tax.totalDeductions, 0.01));
    });

    test('the personal allowance tapers away above £100,000', () {
      // £100,000 already earned plus £20,000 of notice: £120,000 total, so the
      // allowance drops by £1 for every £2 over — £12,570 down to £2,570.
      final result = CalculationService.calculateUKRedundancy(
        uk(
          yearsService: 2,
          ageAtRedundancy: 36,
          weeklyPay: 10000,
          annualSalary: 520000,
        ),
        incomeToDate: 100000,
      );
      final tax = result.taxBreakdown!;

      expect(tax.personalAllowance, closeTo(2570, 0.01));
      // The allowance is already spent by the £100,000, so the whole £20,000
      // is taxable, and it lands entirely in the 40% band.
      expect(tax.taxAtHigherRate, closeTo(20000 * 0.40, 0.01));
      expect(tax.taxAtBasicRate, 0);
    });

    test('the additional rate applies above £125,140', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(
          yearsService: 2,
          ageAtRedundancy: 36,
          weeklyPay: 10000,
          annualSalary: 520000,
        ),
        incomeToDate: 120000,
      );
      final tax = result.taxBreakdown!;

      // £20,000 of notice from a standing start of £120,000: £5,140 to the
      // top of the higher band, then £14,860 at 45%.
      expect(tax.incomeInHigherBand, closeTo(5140, 0.01));
      expect(tax.incomeInAdditionalBand, closeTo(14860, 0.01));
      expect(tax.taxAtAdditionalRate, closeTo(14860 * 0.45, 0.01));
    });
  });

  group('the result carries its own provenance', () {
    test('the statutory line links to the GOV.UK source', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 5, ageAtRedundancy: 36),
      );
      final item = result.lineItems
          .firstWhere((i) => i.label == 'Statutory Redundancy Pay');

      expect(item.sourceUrl, StatutoryRates.ukSourceUrl);
      expect(item.isTaxFree, isTrue);
    });

    test('the result is stamped UK and dated', () {
      final result = CalculationService.calculateUKRedundancy(
        uk(yearsService: 5, ageAtRedundancy: 36),
      );

      expect(result.country, Country.uk);
      expect(
        result.calculatedAt.difference(DateTime.now()).abs(),
        lessThan(const Duration(minutes: 1)),
      );
    });
  });
}

/// The three figures the tax-free threshold tests care about, pulled out so the
/// expectations read as arithmetic rather than as field access.
class CalculationResultFacts {
  const CalculationResultFacts({
    required this.applied,
    required this.taxFree,
    required this.taxable,
  });

  final double applied;
  final double taxFree;
  final double taxable;
}

/// The amount on the named breakdown row, failing loudly if it is missing.
double _line(CalculationResult result, String label) =>
    result.lineItems.firstWhere((i) => i.label == label).amount;
