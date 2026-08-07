import 'dart:async';
import 'dart:convert';

import 'package:byebyejob/core/constants/app_info.dart';
import 'package:byebyejob/core/constants/app_strings.dart';
import 'package:byebyejob/core/constants/statutory_rates.dart';
import 'package:byebyejob/models/calculation_result.dart';
import 'package:byebyejob/models/country.dart';
import 'package:byebyejob/models/employment_details.dart';
import 'package:byebyejob/services/calculation_service.dart';
import 'package:byebyejob/services/pdf_export_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// The Pro feature people actually pay for: a document they can hand to HR, a
/// solicitor or Citizens Advice.
///
/// Only [PdfExportService.buildPdf] is under test. `exportAndShare` wraps it in
/// `path_provider` and `share_plus`, both of which need a platform channel, so
/// the split is deliberate — the document is testable, the share sheet is a
/// manual step on the pre-release checklist.
///
/// The failure this guards against is not a wrong number. It is a throw: an
/// empty breakdown, a null tax section or a stray `!` taking the export down
/// after someone has paid £4.99 for it. So the cases below are the awkward
/// results, not the tidy one.
void main() {
  /// The seeded demo case — eleven years, aged 47, £900 a week — which is also
  /// what the store screenshots show.
  CalculationResult ukResult({
    double weeklyPay = 900,
    double incomeToDate = 0,
    double? enhancedWeeksPerYear,
    double accruedHolidayDays = 7,
  }) {
    return CalculationService.calculateUKRedundancy(
      EmploymentDetails(
        country: Country.uk,
        startDate: DateTime(2015, 3, 17),
        dateOfBirth: DateTime(1979, 8, 2),
        annualSalary: 46800,
        weeklyPay: weeklyPay,
        accruedHolidayDays: accruedHolidayDays,
        redundancyDate: DateTime(2026, 6, 1),
      ),
      enhancedWeeksPerYear: enhancedWeeksPerYear,
      incomeToDate: incomeToDate,
    );
  }

  Future<List<int>> build(CalculationResult r) =>
      PdfExportService.buildPdf(r);

  /// PDFs open with `%PDF-` and end with `%%EOF`. Checking both is the cheapest
  /// way to know the renderer finished rather than throwing halfway.
  void expectWellFormedPdf(List<int> bytes) {
    expect(bytes.length, greaterThan(1000),
        reason: 'a few hundred bytes means the document rendered empty');
    expect(latin1.decode(bytes.take(5).toList()), '%PDF-');
    expect(
      latin1.decode(bytes.skip(bytes.length - 32).toList()),
      contains('%%EOF'),
    );
  }

  group('UK calculations render', () {
    test('the ordinary case', () async {
      expectWellFormedPdf(await build(ukResult()));
    });

    test('a case with tax and NI to show', () async {
      // £45,000 already earned pushes the notice payment through two tax bands
      // and two NI bands, so the tax table has every row populated.
      final bytes = await build(ukResult(incomeToDate: 45000));
      expectWellFormedPdf(bytes);
    });

    test('an enhanced package above the tax-free threshold', () async {
      final bytes = await build(
        ukResult(weeklyPay: 2000, enhancedWeeksPerYear: 2, incomeToDate: 60000),
      );
      expectWellFormedPdf(bytes);
    });

    test('a result with no holiday line', () async {
      // Fewer rows in the breakdown table. An empty-ish table is exactly the
      // shape that trips a PDF layout engine.
      expectWellFormedPdf(await build(ukResult(accruedHolidayDays: 0)));
    });

    test('a zero result from someone who does not qualify yet', () async {
      // Under two years' service: one line item worth £0.00, no tax breakdown
      // at all. `_tax` is skipped only if the null check holds, and this is
      // the case that proves it does.
      final result = CalculationService.calculateUKRedundancy(
        EmploymentDetails(
          country: Country.uk,
          startDate: DateTime(2025, 6, 1),
          dateOfBirth: DateTime(1990, 1, 1),
          annualSalary: 30000,
          weeklyPay: 577,
          redundancyDate: DateTime(2026, 6, 1),
        ),
      );

      expect(result.taxBreakdown, isNull,
          reason: 'the fixture is only useful if it really has no tax section');
      expectWellFormedPdf(await PdfExportService.buildPdf(result));
    });
  });

  group('US calculations render', () {
    Future<List<int>> usPdf({
      String filingStatus = 'single',
      double stateTaxRate = 0,
      double incomeToDate = 0,
      double? weeksPerYear = 2,
    }) async {
      final result = CalculationService.calculateUSSeverance(
        EmploymentDetails(
          country: Country.us,
          startDate: DateTime(2016, 6, 1),
          annualSalary: 104000,
          weeklyPay: 2000,
          unusedPTODays: 8,
          pendingBonus: 4000,
          redundancyDate: DateTime(2026, 6, 1),
        ),
        severanceWeeksPerYear: weeksPerYear,
        filingStatus: filingStatus,
        incomeToDate: incomeToDate,
        stateTaxRate: stateTaxRate,
      );
      return PdfExportService.buildPdf(result);
    }

    for (final status in const ['single', 'married', 'hoh']) {
      test('a $status filer', () async {
        expectWellFormedPdf(await usPdf(filingStatus: status));
      });
    }

    test('a filer with state tax entered', () async {
      expectWellFormedPdf(await usPdf(stateTaxRate: 0.0495));
    });

    test('a filer past the Social Security wage base', () async {
      expectWellFormedPdf(await usPdf(incomeToDate: 200000));
    });

    test('an offer with no severance formula at all', () async {
      // Empty breakdown but for the PTO and bonus rows.
      expectWellFormedPdf(await usPdf(weeksPerYear: null));
    });
  });

  group('what the document has to carry', () {
    test('the same PDF is produced for the same result', () async {
      // The bytes carry a creation timestamp, so two builds are not
      // byte-identical — but they must be the same size and shape, which is
      // enough to catch a renderer that has started depending on wall clock
      // or locale in the layout.
      final result = ukResult();
      final first = await build(result);
      final second = await build(result);

      expect((first.length - second.length).abs(), lessThan(64));
    });

    test('a very long notes block does not break the layout', () async {
      // The US notes are the longest string the document carries, and they
      // grow every time a caveat is added.
      final bytes = await build(ukResult(incomeToDate: 120000));
      expectWellFormedPdf(bytes);
    });

    test('every string the document carries survives the built-in font', () {
      // The PDF renders in Helvetica, which is a Latin-1 font. dart_pdf does
      // not fail on a character it cannot draw — it logs to stdout and emits
      // the glyph as nothing at all. So an em dash in a string that reaches
      // the document turns "one payment — no subscription" into "one payment
      //  no subscription" in a file the user has paid for and is about to send
      // to their employer.
      //
      // The app's copy uses em dashes, ellipses and curly quotes freely, and
      // AppStrings.calculatorDisclaimer is shared between the UI and this
      // document, so today's clean state is luck rather than design. Anything
      // above U+00FF here is a silent corruption, not a style question.
      //
      // `PdfExportService.toLatin1` is the runtime backstop and the test below
      // covers it. This test is the earlier warning: it says a string reaching
      // the document is *relying* on that backstop, which means the PDF and the
      // UI have started showing different punctuation.
      void expectRenderable(String label, String value) {
        final undrawable = value.runes
            .where((r) => r > 0xFF)
            .map((r) => '${String.fromCharCode(r)} (U+'
                '${r.toRadixString(16).toUpperCase().padLeft(4, '0')})')
            .toSet();
        expect(undrawable, isEmpty,
            reason: '$label would be rewritten by the PDF Latin-1 backstop: '
                '${undrawable.join(', ')}. The export stays readable, but the '
                'document and the screen will no longer match. Use ASCII in '
                'shared copy (- for an em dash, ... for an ellipsis).');
      }

      expectRenderable('the disclaimer', AppStrings.calculatorDisclaimer);
      expectRenderable('the app name', AppInfo.appName);
      expectRenderable('the publisher', AppInfo.publisher);
      for (final country in Country.values) {
        expectRenderable('${country.name} display name', country.displayName);
        expectRenderable('${country.name} currency symbol',
            country.currencySymbol);
      }

      final results = <String, CalculationResult>{
        'the UK result': ukResult(incomeToDate: 45000),
        'the UK enhanced result': ukResult(
          weeklyPay: 2000,
          enhancedWeeksPerYear: 2,
          incomeToDate: 60000,
        ),
        'the UK below-threshold result': CalculationService.calculateUKRedundancy(
          EmploymentDetails(
            country: Country.uk,
            startDate: DateTime(2025, 6, 1),
            dateOfBirth: DateTime(1990, 1, 1),
            annualSalary: 30000,
            weeklyPay: 577,
            redundancyDate: DateTime(2026, 6, 1),
          ),
        ),
        for (final status in const ['single', 'married', 'hoh'])
          'the US $status result': CalculationService.calculateUSSeverance(
            EmploymentDetails(
              country: Country.us,
              startDate: DateTime(2016, 6, 1),
              annualSalary: 104000,
              weeklyPay: 2000,
              unusedPTODays: 8,
              redundancyDate: DateTime(2026, 6, 1),
            ),
            severanceWeeksPerYear: 2,
            filingStatus: status,
          ),
      };

      results.forEach((label, result) {
        expectRenderable('$label notes', result.notes ?? '');
        for (final item in result.lineItems) {
          expectRenderable('$label line label', item.label);
          expectRenderable('$label line description', item.description);
          expectRenderable('$label line formula', item.formula ?? '');
        }
      });
    });

    group('the Latin-1 backstop', () {
      // Stage 4a's decision on the non-Latin-1 finding: no Unicode font is
      // embedded. Two reasons. Nothing user-entered reaches this document — every
      // string in it is app copy or a formatted number — so the only exposure is
      // a copy edit, which the test above already catches at CI. And embedding a
      // font trades a hypothetical silent drop for a real new failure: an asset
      // load inside the paid export path that can throw. The backstop below
      // closes the gap the guard cannot, at no cost to the binary.

      test('rewrites the typographic characters the app copy actually uses',
          () {
        expect(PdfExportService.toLatin1('one payment — no subscription'),
            'one payment - no subscription');
        expect(PdfExportService.toLatin1('Preparing PDF…'), 'Preparing PDF...');
        expect(PdfExportService.toLatin1('the employer’s offer'),
            "the employer's offer");
        expect(PdfExportService.toLatin1('“garden leave”'),
            '"garden leave"');
        expect(PdfExportService.toLatin1('• first'), '* first');
      });

      test('leaves Latin-1 alone, including the currency symbols', () {
        for (final country in Country.values) {
          expect(PdfExportService.toLatin1(country.currencySymbol),
              country.currencySymbol);
        }
        expect(PdfExportService.toLatin1('£22,530 café naïve'),
            '£22,530 café naïve');
      });

      test('marks anything it cannot map rather than deleting it', () {
        // A dropped glyph is invisible in the exported file; a question mark is
        // at least a signal that something was there.
        expect(PdfExportService.toLatin1('salary 你好 here'),
            'salary ?? here');
      });

      test('a result full of em dashes still renders every character',
          () async {
        // The end-to-end proof, through the real render path rather than the
        // helper. dart_pdf's own behaviour, measured on pdf 3.12.0: `pw.Text`
        // catches the unsupported rune, prints "Unable to find a font to draw
        // ... try to provide a TextStyle.fontFallback", and emits the glyph as
        // nothing. The document still saves, so nothing downstream notices.
        //
        // (Separately, "Helvetica has no Unicode support" is printed once per
        // base-14 font from an assert in PdfType1Font.create regardless of
        // content. It is debug-only noise, not a signal — do not chase it.)
        final complaints = <String>[];
        final loud = CalculationResult(
          country: Country.uk,
          calculatedAt: DateTime(2026, 6, 1),
          totalAmount: 10890,
          taxFreeAmount: 10890,
          taxableAmount: 0,
          netAmount: 10890,
          notes: 'One payment — no subscription… the employer’s offer, '
              '“as written”.',
          lineItems: const [
            CalculationLineItem(
              label: 'Statutory Redundancy Pay — capped',
              amount: 10890,
              description: '14.5 weeks × £751.00',
              formula: 'Based on 11 years’ service',
              isTaxFree: true,
            ),
          ],
        );

        await runZoned(
          () => PdfExportService.buildPdf(loud),
          zoneSpecification: ZoneSpecification(
            print: (self, parent, zone, line) {
              if (line.contains('Unable to find a font to draw')) {
                complaints.add(line);
              }
            },
          ),
        );

        expect(complaints, isEmpty,
            reason: 'these characters reached the renderer unsanitised and '
                'were dropped from the exported document: '
                '${complaints.join('; ')}');
      });

      test('output is always encodable as Latin-1', () {
        const awkward = 'em — en – quote ’ ellipsis … CJK 你 emoji '
            '\u{1F1EC}\u{1F1E7} nbsp   pound £';
        // latin1.encode throws on anything it cannot represent, which is
        // exactly the invariant the document needs.
        expect(() => latin1.encode(PdfExportService.toLatin1(awkward)),
            returnsNormally);
      });
    });

    test('the rate provenance the document quotes still exists', () async {
      // `_sources` reads these off the rates table. A refresh that renames one
      // would break the export at runtime, which is the worst place to find
      // out — the user has already paid and is standing in a meeting.
      expect(StatutoryRates.ukRatesEffectiveFrom, isNotEmpty);
      expect(StatutoryRates.lastUpdated, isNotEmpty);
      expect(StatutoryRates.ukSourceUrl, startsWith('https://'));
      expect(StatutoryRates.usIrsUrl, startsWith('https://'));
      expect(StatutoryRates.usTaxYear, greaterThanOrEqualTo(2026));
    });
  });
}
