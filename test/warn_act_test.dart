import 'package:flutter_test/flutter_test.dart';
import 'package:byebyejob/core/constants/statutory_rates.dart';
import 'package:byebyejob/services/calculation_service.dart';

/// The federal WARN Act coverage test (29 U.S.C. §2101(a)(3)).
///
/// This check used to read "100+ employees and 50+ laid off", which is only
/// half the statute: below 500 employment losses, a mass layoff also has to
/// reach a third of the site's active workforce. The old version told someone
/// laid off with 59 others from a 1,000-person site that their employer owed
/// them 60 days' notice. It did not.
///
/// The rule the tests below encode:
///
/// - employer must have 100+ employees, always; and
/// - the layoff must be 500+ **or** (50+ **and** at least a third of the site).
void main() {
  bool covered({required int employerSize, required int layoffSize}) =>
      CalculationService.checkWarnAct(
        employerSize: employerSize,
        layoffSize: layoffSize,
        is60DayNoticeGiven: false,
      ).isApplicable;

  group('employer coverage', () {
    test('an employer under 100 is never covered', () {
      // Even a layoff that would clear every other test.
      expect(covered(employerSize: 99, layoffSize: 99), isFalse);
    });

    test('exactly 100 employees is covered', () {
      expect(covered(employerSize: 100, layoffSize: 60), isTrue);
    });

    test('the small-employer answer is reported as the employer test failing',
        () {
      final result = CalculationService.checkWarnAct(
        employerSize: 40,
        layoffSize: 30,
        is60DayNoticeGiven: false,
      );

      expect(result.employerMeetsThreshold, isFalse);
      expect(result.isApplicable, isFalse);
      expect(result.potentialViolation, isFalse,
          reason: 'no duty means no violation to report');
    });
  });

  group('the 50-employee floor', () {
    test('49 losses is below the floor', () {
      // A third of 100 is 33, so 49 clears the share test comfortably — the
      // floor is the only thing stopping it.
      expect(covered(employerSize: 100, layoffSize: 49), isFalse);
    });

    test('exactly 50 losses clears the floor', () {
      expect(covered(employerSize: 100, layoffSize: 50), isTrue);
    });
  });

  group('the one-third-of-site test', () {
    test('a small share of a large site is not a federal mass layoff', () {
      // The regression in one case: 60 people out of 1,000. Over the 50
      // floor, at a covered employer, and not covered — a third of 1,000 is
      // 330.
      expect(covered(employerSize: 1000, layoffSize: 60), isFalse);
    });

    test('a third of the site is covered', () {
      expect(covered(employerSize: 1000, layoffSize: 330), isTrue);
    });

    test('exactly on the boundary is covered', () {
      // A third of 300 is 99 exactly, so 99 is in.
      expect(covered(employerSize: 300, layoffSize: 99), isTrue);
    });

    test('one below the boundary is not', () {
      // The pair above and this one are the whole point: they differ by one
      // person and must give different answers.
      expect(covered(employerSize: 300, layoffSize: 98), isFalse);
    });

    test('the share used is a third, from the rates table', () {
      expect(StatutoryRates.usWarnWorkforceShare, 0.33);
    });
  });

  group('the 500-loss route', () {
    test('500 losses is covered whatever the share', () {
      // 500 out of 10,000 is 5% of the site — far below a third — and still
      // covered, because the statute has a second, absolute route.
      expect(covered(employerSize: 10000, layoffSize: 500), isTrue);
    });

    test('499 losses at the same employer is not', () {
      expect(covered(employerSize: 10000, layoffSize: 499), isFalse);
    });

    test('the large-layoff route is reported as satisfying the share test', () {
      final result = CalculationService.checkWarnAct(
        employerSize: 10000,
        layoffSize: 500,
        is60DayNoticeGiven: true,
      );

      expect(result.meetsWorkforceShare, isTrue,
          reason: 'the UI uses this to decide whether to explain the '
              'one-third rule, and a 500+ layoff never needs it explained');
    });

    test('the near-miss is reported so the UI can explain why', () {
      // A big employer shedding 60 people. The user needs to be told *which*
      // test they failed, because a state mini-WARN may still cover them.
      final result = CalculationService.checkWarnAct(
        employerSize: 1000,
        layoffSize: 60,
        is60DayNoticeGiven: false,
      );

      expect(result.employerMeetsThreshold, isTrue);
      expect(result.meetsWorkforceShare, isFalse);
      expect(result.layoffMeetsThreshold, isFalse);
      expect(result.isApplicable, isFalse);
    });
  });

  group('notice and violations', () {
    test('a covered layoff without 60 days notice is a potential violation', () {
      final result = CalculationService.checkWarnAct(
        employerSize: 150,
        layoffSize: 75,
        is60DayNoticeGiven: false,
      );

      expect(result.isApplicable, isTrue);
      expect(result.potentialViolation, isTrue);
    });

    test('a covered layoff with notice given is compliant', () {
      final result = CalculationService.checkWarnAct(
        employerSize: 150,
        layoffSize: 75,
        is60DayNoticeGiven: true,
      );

      expect(result.isApplicable, isTrue);
      expect(result.noticeProvided, isTrue);
      expect(result.potentialViolation, isFalse);
    });

    test('an uncovered layoff without notice is not a violation', () {
      // Reporting one would send someone to an employment lawyer over a claim
      // they do not have.
      final result = CalculationService.checkWarnAct(
        employerSize: 1000,
        layoffSize: 60,
        is60DayNoticeGiven: false,
      );

      expect(result.potentialViolation, isFalse);
    });

    test('the notice period is the statutory 60 days', () {
      expect(StatutoryRates.usWarnNoticeDays, 60);
    });
  });

  group('degenerate inputs', () {
    test('a zero-employee employer does not divide by zero', () {
      // The eligibility screener can hand over defaults before the user has
      // typed anything.
      final result = CalculationService.checkWarnAct(
        employerSize: 0,
        layoffSize: 0,
        is60DayNoticeGiven: false,
      );

      expect(result.isApplicable, isFalse);
      expect(result.meetsWorkforceShare, isFalse);
    });

    test('a layoff larger than the employer is still answered', () {
      final result = CalculationService.checkWarnAct(
        employerSize: 100,
        layoffSize: 200,
        is60DayNoticeGiven: false,
      );

      expect(result.isApplicable, isTrue);
    });
  });
}
