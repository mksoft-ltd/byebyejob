import 'package:flutter_test/flutter_test.dart';
import 'package:byebyejob/core/constants/statutory_rates.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/models/employment_details.dart';
import 'package:byebyejob/services/calculation_service.dart';

/// The US severance engine: bracket stacking, the three filing schedules, FICA
/// and the wage-base and surtax boundaries.
///
/// Every expected figure was worked out by hand from the Rev. Proc. 2025-32
/// tables for tax year 2026 and the 2026 OASDI wage base, then written down.
///
/// The head-of-household group is the important one. HOH used to borrow the
/// single-filer brackets, which overstated federal tax for every HOH user by
/// hundreds of dollars, and nothing in the suite could tell. These tests are
/// what stops that coming back.
void main() {
  EmploymentDetails us({
    int yearsService = 5,
    double weeklyPay = 2000,
    double annualSalary = 104000,
    double unusedPTODays = 0,
    double pendingBonus = 0,
  }) {
    return EmploymentDetails(
      country: Country.us,
      startDate: DateTime(2026 - yearsService, 6, 1),
      annualSalary: annualSalary,
      weeklyPay: weeklyPay,
      unusedPTODays: unusedPTODays,
      pendingBonus: pendingBonus,
      redundancyDate: DateTime(2026, 6, 1),
    );
  }

  group('what makes up the package', () {
    test('a weeks-per-year formula multiplies out over service', () {
      final result = CalculationService.calculateUSSeverance(
        us(yearsService: 5, weeklyPay: 2000),
        severanceWeeksPerYear: 2,
      );

      expect(result.totalAmount, 5 * 2 * 2000);
      expect(result.lineItems.single.label, 'Severance Pay');
    });

    test('a flat offer is taken at face value', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 25000,
      );

      expect(result.totalAmount, 25000);
    });

    test('a weeks formula wins over a flat amount when both are given', () {
      // The form can hand over both. Silently adding them would double-count
      // the severance.
      final result = CalculationService.calculateUSSeverance(
        us(yearsService: 5, weeklyPay: 2000),
        severanceWeeksPerYear: 1,
        flatSeveranceAmount: 99999,
      );

      expect(result.totalAmount, 5 * 1 * 2000);
    });

    test('unused PTO and a pending bonus are added and are taxable', () {
      final result = CalculationService.calculateUSSeverance(
        us(annualSalary: 104000, unusedPTODays: 10, pendingBonus: 5000),
        flatSeveranceAmount: 20000,
      );

      final pto = 104000 / 260 * 10;
      expect(result.totalAmount, closeTo(20000 + pto + 5000, 0.01));
      expect(result.taxableAmount, closeTo(result.totalAmount, 0.01));
      expect(result.taxFreeAmount, 0,
          reason: 'the US has no equivalent of the £30,000 exemption');
    });

    test('no offer at all yields an empty, harmless result', () {
      // Someone can open the calculator before they have been given numbers.
      // It must render, not throw or produce a phantom payment.
      final result = CalculationService.calculateUSSeverance(us());

      expect(result.totalAmount, 0);
      expect(result.lineItems, isEmpty);
      expect(result.netAmount, 0);
    });
  });

  group('federal bracket stacking', () {
    test('a single filer is taxed band by band, not at one flat rate', () {
      // $100,000 severance, nothing earned yet, $16,100 standard deduction:
      // $83,900 taxable. 12,400 at 10%, 38,000 at 12%, 33,500 at 22%.
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 100000,
        filingStatus: 'single',
      );
      final tax = result.taxBreakdown!;

      expect(tax.standardDeduction, StatutoryRates.usStandardDeductionSingle);
      expect(tax.totalIncomeTax,
          closeTo(12400 * .10 + 38000 * .12 + 33500 * .22, 0.01));
      expect(tax.totalIncomeTax, closeTo(13170, 0.01));
    });

    test('income already earned this year is stacked under the severance', () {
      // $100,000 earned, $50,000 severance. The existing income has already
      // used the deduction and filled the lower brackets, so the severance
      // starts at $83,900 of taxable income: $21,800 of 22% headroom, then
      // $28,200 at 24%.
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 50000,
        filingStatus: 'single',
        incomeToDate: 100000,
      );
      final tax = result.taxBreakdown!;

      expect(tax.totalIncomeTax,
          closeTo(21800 * .22 + 28200 * .24, 0.01));
      expect(tax.totalIncomeTax, closeTo(11564, 0.01));
    });

    test('the standard deduction is only counted once', () {
      // Someone mid-year has already used their deduction against salary.
      // Handing it to them a second time against the severance would
      // understate the tax by roughly $3,500.
      final withNoIncome = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 40000,
      ).taxBreakdown!;
      final withSalary = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 40000,
        incomeToDate: 60000,
      ).taxBreakdown!;

      // No income: 40,000 - 16,100 = 23,900 taxable.
      expect(withNoIncome.totalIncomeTax,
          closeTo(12400 * .10 + 11500 * .12, 0.01));
      // $60,000 already earned: the deduction is spent, all $40,000 is
      // taxable, and it stacks from $43,900.
      expect(withSalary.totalIncomeTax,
          closeTo(6500 * .12 + 33500 * .22, 0.01));
      expect(withSalary.totalIncomeTax,
          greaterThan(withNoIncome.totalIncomeTax));
    });

    test('a very large payment reaches the top bracket', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 800000,
        filingStatus: 'single',
      );
      final tax = result.taxBreakdown!;

      // 800,000 - 16,100 = 783,900 taxable, which runs past the $640,600 top
      // boundary into the 37% band.
      expect(tax.taxByBracket.last, closeTo((783900 - 640600) * .37, 0.01));
      expect(tax.taxByBracket, hasLength(StatutoryRates.usFederalRates.length));
    });
  });

  group('filing status changes the schedule, not just the deduction', () {
    // The same $100,000 severance for all three, so only the tables move.
    double taxFor(String filingStatus) =>
        CalculationService.calculateUSSeverance(
          us(),
          flatSeveranceAmount: 100000,
          filingStatus: filingStatus,
        ).taxBreakdown!.totalIncomeTax;

    test('single', () {
      // 83,900 taxable across 12,400/38,000/33,500.
      expect(taxFor('single'), closeTo(13170, 0.01));
    });

    test('married filing jointly', () {
      // 100,000 - 32,200 = 67,800 taxable: 24,800 at 10%, 43,000 at 12%.
      expect(taxFor('married'),
          closeTo(24800 * .10 + 43000 * .12, 0.01));
      expect(taxFor('married'), closeTo(7640, 0.01));
    });

    test('head of household uses the HOH schedule', () {
      // 100,000 - 24,150 = 75,850 taxable: 17,700 at 10%, 49,750 at 12%,
      // 8,400 at 22%. The 12% band running to $67,450 instead of $50,400 is
      // the whole difference.
      expect(taxFor('hoh'),
          closeTo(17700 * .10 + 49750 * .12 + 8400 * .22, 0.01));
      expect(taxFor('hoh'), closeTo(9588, 0.01));
    });

    test('head of household is taxed less than a single filer, as it must be', () {
      // The regression in one line: HOH borrowing the single table produced a
      // figure at or above the single one for every income.
      expect(taxFor('hoh'), lessThan(taxFor('single')));
    });

    test('an unrecognised status falls back to single rather than crashing', () {
      // The UI only ever sends the three known strings, but a persisted value
      // from an older build reaching the switch must not take the screen down.
      expect(taxFor('civil partnership'), closeTo(taxFor('single'), 0.01));
    });

    test('the status is echoed back for the breakdown to display', () {
      final tax = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 50000,
        filingStatus: 'hoh',
      ).taxBreakdown!;

      expect(tax.filingStatus, 'hoh');
    });
  });

  group('Social Security and the OASDI wage base', () {
    double socialSecurityOn({
      required double incomeToDate,
      required double severance,
    }) =>
        CalculationService.calculateUSSeverance(
          us(),
          flatSeveranceAmount: severance,
          incomeToDate: incomeToDate,
        ).taxBreakdown!.socialSecurityTax;

    test('below the wage base the whole payment is charged', () {
      expect(socialSecurityOn(incomeToDate: 0, severance: 100000),
          closeTo(100000 * 0.062, 0.01));
    });

    test('a payment that straddles the wage base is charged only up to it', () {
      // $174,500 earned leaves $10,000 of headroom under the $184,500 base;
      // the other $10,000 of the payment is free of Social Security.
      expect(socialSecurityOn(incomeToDate: 174500, severance: 20000),
          closeTo(10000 * 0.062, 0.01));
    });

    test('at exactly the wage base nothing further is charged', () {
      expect(socialSecurityOn(
        incomeToDate: StatutoryRates.usSocialSecurityWageBase,
        severance: 20000,
      ), 0);
    });

    test('a dollar under the wage base still charges that dollar', () {
      expect(socialSecurityOn(
        incomeToDate: StatutoryRates.usSocialSecurityWageBase - 1,
        severance: 20000,
      ), closeTo(1 * 0.062, 0.001));
    });

    test('a single payment larger than the whole base is charged only to it', () {
      expect(socialSecurityOn(incomeToDate: 0, severance: 300000),
          closeTo(StatutoryRates.usSocialSecurityWageBase * 0.062, 0.01));
    });
  });

  group('Medicare and the additional Medicare surtax', () {
    double medicareOn({
      required double incomeToDate,
      required double severance,
    }) =>
        CalculationService.calculateUSSeverance(
          us(),
          flatSeveranceAmount: severance,
          incomeToDate: incomeToDate,
        ).taxBreakdown!.medicareTax;

    test('the base rate applies to every dollar', () {
      expect(medicareOn(incomeToDate: 0, severance: 100000),
          closeTo(100000 * 0.0145, 0.01));
    });

    test('exactly at the 200,000 dollar threshold there is no surtax', () {
      // The surtax is on income *over* the threshold. Charging at the
      // threshold itself would be wrong for the most common case of all —
      // someone landing exactly on a round salary figure.
      expect(medicareOn(incomeToDate: 190000, severance: 10000),
          closeTo(10000 * 0.0145, 0.01));
    });

    test('only the dollars above the threshold carry the surtax', () {
      // $195,000 earned plus $10,000: $5,000 of the payment is over the line.
      expect(medicareOn(incomeToDate: 195000, severance: 10000),
          closeTo(10000 * 0.0145 + 5000 * 0.009, 0.01));
    });

    test('a payment made entirely above the threshold is fully surcharged', () {
      expect(medicareOn(incomeToDate: 250000, severance: 10000),
          closeTo(10000 * 0.0145 + 10000 * 0.009, 0.01));
    });

    test('the surtax never exceeds the payment it is charged on', () {
      // The clamp matters: without it, someone with $500,000 of prior income
      // would be surcharged on the whole excess rather than on the severance.
      final tax = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 1000,
        incomeToDate: 500000,
      ).taxBreakdown!;

      expect(tax.medicareTax, closeTo(1000 * 0.0145 + 1000 * 0.009, 0.01));
    });
  });

  group('state tax', () {
    test('is a flat rate on the payment and is reported separately', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 100000,
        stateTaxRate: 0.05,
      );
      final tax = result.taxBreakdown!;

      // The US breakdown reuses taxAtAdditionalRate to carry state tax.
      expect(tax.taxAtAdditionalRate, closeTo(5000, 0.01));
      expect(tax.totalDeductions,
          closeTo(tax.totalIncomeTax + tax.nationalInsurance + 5000, 0.01));
    });

    test('defaults to nothing, since most of the calculator cannot know it', () {
      final tax = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 100000,
      ).taxBreakdown!;

      expect(tax.taxAtAdditionalRate, 0);
    });
  });

  group('what the result tells the user', () {
    test('net is gross less every deduction', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 100000,
        stateTaxRate: 0.04,
      );

      expect(
        result.netAmount,
        closeTo(result.totalAmount - result.taxBreakdown!.totalDeductions, 0.01),
      );
      expect(result.netAmount, lessThan(result.totalAmount));
    });

    test('the notes say this is an annual liability, not take-home pay', () {
      // Bracket maths gives a year's liability; payroll withholds severance at
      // a flat supplemental rate. Without this sentence the headline figure
      // reads as a promise the payslip then breaks.
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 50000,
      );

      expect(result.notes, contains('estimated tax liability'));
      expect(result.notes, contains('not your take-home'));
      expect(result.notes, contains('supplemental'));
    });

    test('the supplemental rate quoted is the one in the rates table', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 50000,
      );

      final expected =
          (StatutoryRates.usSupplementalWithholdingRate * 100).toStringAsFixed(0);
      expect(result.notes, contains('$expected%'));
      expect(expected, '22', reason: 'IRC §3402(g) flat rate for 2026');
    });

    test('the notes name the filing status that was actually used', () {
      expect(
        CalculationService.calculateUSSeverance(us(),
                flatSeveranceAmount: 1000, filingStatus: 'hoh')
            .notes,
        contains('Head of Household'),
      );
      expect(
        CalculationService.calculateUSSeverance(us(),
                flatSeveranceAmount: 1000, filingStatus: 'married')
            .notes,
        contains('Married Filing Jointly'),
      );
      expect(
        CalculationService.calculateUSSeverance(us(),
                flatSeveranceAmount: 1000, filingStatus: 'single')
            .notes,
        contains('Single'),
      );
    });

    test('the notes warn that state tax is not included', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 50000,
      );

      expect(result.notes, contains('State taxes not included'));
    });

    test('the result is stamped US', () {
      final result = CalculationService.calculateUSSeverance(
        us(),
        flatSeveranceAmount: 50000,
      );

      expect(result.country, Country.us);
    });
  });
}
