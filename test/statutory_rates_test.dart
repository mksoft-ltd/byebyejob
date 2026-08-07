import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:byebyejob/core/constants/statutory_rates.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/models/employment_details.dart';
import 'package:byebyejob/services/calculation_service.dart';

/// Pins the statutory figures the app pays out on, and fails once the next
/// uprating is due.
///
/// The app shipped 2024/25 figures well into 2026 because nothing in the build
/// could tell the difference between a correct number and a stale one — both
/// are just doubles that make the calculator return an answer. The dated
/// guards below are the part that actually prevents a repeat; the value
/// assertions only stop an accidental edit.
///
/// When one of the staleness tests fails, do not move the date. Re-verify
/// every figure against `assets/data/SOURCES.md`, update both files, then move
/// the date.
void main() {
  group('UK statutory redundancy (2026/27)', () {
    test("week's pay cap is the 6 April 2026 figure", () {
      expect(StatutoryRates.ukWeeklyPayCap, 751.0);
    });

    test('maximum payment agrees with the cap it is derived from', () {
      // GOV.UK publishes the maximum as its own figure, so the app holds both.
      // If a refresh moves one and forgets the other, this is what says so.
      expect(
        StatutoryRates.ukMaxStatutoryRedundancy,
        StatutoryRates.ukMaxYearsService *
            StatutoryRates.ukRateOver41 *
            StatutoryRates.ukWeeklyPayCap,
      );
      expect(StatutoryRates.ukMaxStatutoryRedundancy, 22530.0);
    });

    test('service and age bands are unchanged', () {
      expect(StatutoryRates.ukMaxYearsService, 20);
      expect(StatutoryRates.ukMinServiceYears, 2);
      expect(StatutoryRates.ukRateUnder22, 0.5);
      expect(StatutoryRates.ukRate22To40, 1.0);
      expect(StatutoryRates.ukRateOver41, 1.5);
    });

    test('statutory notice runs one week per year, floor 1, ceiling 12', () {
      expect(StatutoryRates.ukMinNoticeWeeks, 1);
      expect(StatutoryRates.ukMaxNoticeWeeks, 12);
    });

    test('tax-free termination threshold is still £30,000', () {
      expect(StatutoryRates.ukTaxFreeLimit, 30000.0);
    });
  });

  group('UK unfair dismissal (2026/27)', () {
    test('award caps are the 6 April 2026 figures', () {
      expect(StatutoryRates.ukMaxBasicAward, 22530.0);
      expect(StatutoryRates.ukMaxCompensatoryAward, 123543.0);
    });

    test('basic award ceiling tracks the redundancy ceiling', () {
      // Same arithmetic in statute, so they cannot legitimately diverge.
      expect(
        StatutoryRates.ukMaxBasicAward,
        StatutoryRates.ukMaxStatutoryRedundancy,
      );
    });

    test('qualifying period is still two years', () {
      expect(StatutoryRates.ukUnfairDismissalQualifyingYears, 2);
    });
  });

  group('UK income tax and NI (2026/27, rest of UK)', () {
    test('bands and rates are the frozen figures', () {
      expect(StatutoryRates.ukPersonalAllowance, 12570.0);
      expect(StatutoryRates.ukBasicRateThreshold, 50270.0);
      expect(StatutoryRates.ukHigherRateThreshold, 125140.0);
      expect(StatutoryRates.ukAllowanceTaperThreshold, 100000.0);
      expect(StatutoryRates.ukBasicRate, 0.20);
      expect(StatutoryRates.ukHigherRate, 0.40);
      expect(StatutoryRates.ukAdditionalRate, 0.45);
    });

    test('the taper exhausts the allowance exactly at the additional rate', () {
      // £12,570 allowance withdrawn at £1 per £2 runs out £25,140 above
      // £100,000, which is where the 45% band starts. If a refresh moves the
      // allowance without moving the threshold, the two stop meeting.
      expect(
        StatutoryRates.ukAllowanceTaperThreshold +
            StatutoryRates.ukPersonalAllowance * 2,
        StatutoryRates.ukHigherRateThreshold,
      );
    });

    test('Class 1 employee NI is unchanged', () {
      expect(StatutoryRates.ukNiPrimaryThreshold, 12570.0);
      expect(StatutoryRates.ukNiUpperEarningsLimit, 50270.0);
      expect(StatutoryRates.ukNiBasicRate, 0.08);
      expect(StatutoryRates.ukNiHigherRate, 0.02);
    });
  });

  group('US federal tax (2026)', () {
    test('rates are the seven TCJA rates, made permanent by OBBBA', () {
      expect(
        StatutoryRates.usFederalRates,
        [0.10, 0.12, 0.22, 0.24, 0.32, 0.35, 0.37],
      );
    });

    test('every bracket table has one fewer boundary than there are rates', () {
      // The top rate runs to infinity, so the service walks brackets[i] as the
      // end of band i. A table of the wrong length silently drops a band.
      for (final table in [
        StatutoryRates.usSingleBrackets,
        StatutoryRates.usMarriedBrackets,
        StatutoryRates.usHohBrackets,
      ]) {
        expect(table, hasLength(StatutoryRates.usFederalRates.length - 1));
        expect(
          table,
          orderedEquals(List<double>.from(table)..sort()),
          reason: 'bracket boundaries must ascend',
        );
      }
    });

    test('brackets are the Rev. Proc. 2025-32 figures', () {
      expect(StatutoryRates.usSingleBrackets,
          [12400, 50400, 105700, 201775, 256225, 640600]);
      expect(StatutoryRates.usMarriedBrackets,
          [24800, 100800, 211400, 403550, 512450, 768700]);
      expect(StatutoryRates.usHohBrackets,
          [17700, 67450, 105700, 201750, 256200, 640600]);
    });

    test('head of household has its own schedule, not the single one', () {
      // The regression this guards: HOH used to be approximated with the
      // single brackets, which taxed $17,050 of income at 12% instead of 10%
      // and pushed the 22% band down by $17,050.
      expect(
        StatutoryRates.usHohBrackets,
        isNot(equals(StatutoryRates.usSingleBrackets)),
      );
      expect(StatutoryRates.usHohBrackets[1],
          greaterThan(StatutoryRates.usSingleBrackets[1]));
    });

    test('standard deductions are the 2026 figures', () {
      expect(StatutoryRates.usStandardDeductionSingle, 16100.0);
      expect(StatutoryRates.usStandardDeductionMarried, 32200.0);
      expect(StatutoryRates.usStandardDeductionHOH, 24150.0);
    });

    test('FICA is the 2026 wage base at the statutory rates', () {
      expect(StatutoryRates.usSocialSecurityWageBase, 184500.0);
      expect(StatutoryRates.usSocialSecurityRate, 0.062);
      expect(StatutoryRates.usMedicareRate, 0.0145);
      expect(StatutoryRates.usAdditionalMedicareRate, 0.009);
      expect(StatutoryRates.usAdditionalMedicareThreshold, 200000.0);
    });
  });

  group('Federal WARN Act (statutory, unchanged since 1989)', () {
    test('thresholds match 29 U.S.C. §2101', () {
      expect(StatutoryRates.usWarnEmployeeThreshold, 100);
      expect(StatutoryRates.usWarnLayoffThreshold, 50);
      expect(StatutoryRates.usWarnLargeLayoffThreshold, 500);
      expect(StatutoryRates.usWarnWorkforceShare, 0.33);
      expect(StatutoryRates.usWarnNoticeDays, 60);
    });
  });

  group('the figures reach the calculator', () {
    test('a high earner is capped at the current week\'s pay, not the old one', () {
      // Five complete years, aged 41 throughout, so five years at 1.5 weeks.
      // Under the old £700 cap this returned £5,250.
      final details = EmploymentDetails(
        country: Country.uk,
        startDate: DateTime(2021, 5, 1),
        dateOfBirth: DateTime(1975, 1, 1),
        annualSalary: 120000,
        weeklyPay: 2000,
        redundancyDate: DateTime(2026, 5, 1),
      );

      final result = CalculationService.calculateUKRedundancy(details);

      expect(
        result.statutoryRedundancyAmount,
        closeTo(5 * StatutoryRates.ukRateOver41 * 751.0, 0.01),
      );
      expect(result.statutoryRedundancyAmount, closeTo(5632.50, 0.01));
    });

    test('no calculation can exceed the published maximum', () {
      // 40 years of service at a very high salary: service caps at 20 and pay
      // caps at £751, so the answer is the published ceiling.
      final details = EmploymentDetails(
        country: Country.uk,
        startDate: DateTime(1986, 1, 1),
        dateOfBirth: DateTime(1960, 1, 1),
        annualSalary: 500000,
        weeklyPay: 9615,
        redundancyDate: DateTime(2026, 6, 1),
      );

      final result = CalculationService.calculateUKRedundancy(details);

      expect(
        result.statutoryRedundancyAmount,
        closeTo(StatutoryRates.ukMaxStatutoryRedundancy, 0.01),
      );
    });

    test('a head-of-household filer is taxed on the HOH schedule', () {
      // $60,000 of severance, no other income. After the $24,150 HOH standard
      // deduction, $35,850 is taxable: $17,700 at 10% and $18,150 at 12%.
      final details = EmploymentDetails(
        country: Country.us,
        startDate: DateTime(2020, 1, 1),
        annualSalary: 90000,
        weeklyPay: 1730.77,
        redundancyDate: DateTime(2026, 6, 1),
      );

      final result = CalculationService.calculateUSSeverance(
        details,
        flatSeveranceAmount: 60000,
        filingStatus: 'hoh',
      );

      const expected = 17700 * 0.10 + (35850 - 17700) * 0.12;
      expect(result.taxBreakdown!.totalIncomeTax, closeTo(expected, 0.01));
    });
  });

  group('staleness guards', () {
    test('UK limits have not been superseded by a new April uprating', () {
      expect(
        DateTime.now().isBefore(StatutoryRates.ukRatesReviewDue),
        isTrue,
        reason:
            'The Employment Rights (Increase of Limits) Order takes effect on '
            '${StatutoryRates.ukRatesReviewDue.toIso8601String().split('T').first}. '
            'Re-verify every UK figure against assets/data/SOURCES.md, update '
            'lib/core/constants/statutory_rates.dart and this test, then move '
            'ukRatesReviewDue forward one year. Do not just move the date.',
      );
    });

    test('US figures have not been superseded by a new tax year', () {
      expect(
        DateTime.now().isBefore(StatutoryRates.usRatesReviewDue),
        isTrue,
        reason:
            'Tax year ${StatutoryRates.usTaxYear} has ended. The IRS publishes '
            'the next year\'s brackets and deductions each autumn and the SSA '
            'announces the wage base each October. Re-verify against '
            'assets/data/SOURCES.md, update the constants and this test, then '
            'move usRatesReviewDue forward one year.',
      );
    });

    test('the unfair dismissal qualifying period has not changed under us', () {
      expect(
        DateTime.now().isBefore(StatutoryRates.ukUnfairDismissalChangeDate),
        isTrue,
        reason:
            'Employment Rights Act 2025 s25 is now in force: the ordinary '
            'unfair dismissal qualifying period is six months, not two years, '
            'for terminations on or after '
            '${StatutoryRates.ukUnfairDismissalChangeDate.toIso8601String().split('T').first}, '
            'and the compensatory cap is removed. Update '
            'ukUnfairDismissalQualifyingYears, ukMaxCompensatoryAward and any '
            'UI copy that states two years. Redundancy pay is unaffected — its '
            'two-year rule is ERA 1996 s155 and was not amended.',
      );
    });

    test('the sources file records the same verification date as the code', () {
      // Cheap consistency check: a refresh that touches one and not the other
      // leaves the provenance claiming figures it no longer describes.
      final sources =
          File('assets/data/SOURCES.md').readAsStringSync();
      expect(
        sources,
        contains('Last verified: ${StatutoryRates.lastUpdated}'),
        reason: 'assets/data/SOURCES.md and StatutoryRates.lastUpdated '
            'disagree about when the figures were last checked.',
      );
    });
  });
}
