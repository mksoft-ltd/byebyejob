import 'dart:io';
import 'dart:ui' show Rect;

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../core/constants/app_info.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/statutory_rates.dart';
import '../models/calculation_result.dart';
import '../models/country.dart';

/// Turns a calculation into a document someone can send to their employer, a
/// solicitor or Citizens Advice.
///
/// Deliberately plain: the value is in the figures being written down with the
/// rules and the date they were calculated under, not in the styling. A
/// consultation meeting is the moment this gets printed.
class PdfExportService {
  PdfExportService._();

  /// Typographic characters the app's copy uses, mapped to something the
  /// document's built-in font can actually draw.
  ///
  /// The document renders in Helvetica, which is Latin-1. dart_pdf does not
  /// fail on a glyph it cannot draw — it logs to stdout and emits nothing — so
  /// an em dash in a string that reaches this file turns "one payment — no
  /// subscription" into "one payment  no subscription" in a document the user
  /// has paid for and is about to send to their employer.
  ///
  /// `test/pdf_export_service_test.dart` fails if any string reaching the
  /// document needs this, so it should never fire in a shipped build. It exists
  /// because the guard can only check the strings it knows to look at, and
  /// `AppStrings.calculatorDisclaimer` is shared with the UI — a copy edit is
  /// one curly apostrophe away from a silently truncated paid export. Degrading
  /// to ASCII is recoverable; deleting the character is not.
  static const Map<String, String> _substitutions = {
    '—': '-', // em dash
    '–': '-', // en dash
    '‘': "'", // left single quote
    '’': "'", // right single quote / apostrophe
    '“': '"', // left double quote
    '”': '"', // right double quote
    '…': '...', // ellipsis
    '•': '*', // bullet
    ' ': ' ', // non-breaking space
    '−': '-', // minus sign
    '×': 'x', // multiplication sign
    '≈': '~', // almost equal to
  };

  /// Everything written into the document goes through here.
  ///
  /// Visible for testing so the guard can assert on the output rather than the
  /// input — the invariant that matters is what lands in the PDF.
  static String toLatin1(String value) {
    var out = value;
    _substitutions.forEach((from, to) => out = out.replaceAll(from, to));
    // Anything still above U+00FF would be dropped without trace. A question
    // mark at least shows the reader that something was there.
    return String.fromCharCodes(
      out.runes.map((r) => r > 0xFF ? 0x3F : r),
    );
  }

  /// [pw.Text] with the Latin-1 backstop applied.
  static pw.Text _text(String data, {pw.TextStyle? style}) =>
      pw.Text(toLatin1(data), style: style);

  /// Filename stem for every export, so [clearCache] can recognise its own
  /// files and never touch anything else in the shared temp directory.
  static const String _exportPrefix = 'byebyejob-calculation-';

  /// Builds the PDF and hands it to the system share sheet.
  ///
  /// [shareOrigin] is the on-screen rectangle the share sheet should point at;
  /// iPad shows the sheet as a popover and needs somewhere to anchor it.
  static Future<void> exportAndShare({
    required CalculationResult result,
    Rect? shareOrigin,
  }) async {
    final bytes = await buildPdf(result);

    // The system temp directory, not documents: this file exists only to hand
    // to the share sheet, and leaving copies of someone's redundancy figures
    // lying around in app storage is not something to do casually.
    final dir = await getTemporaryDirectory();

    // Sweep earlier exports before writing this one. Without it every export
    // left a permanent file — the name is stamped with the calculation date, so
    // exporting on different days accumulated a full salary and severance
    // history in the cache directory, kept until the OS reclaimed it.
    //
    // Sweeping *before* the write, rather than deleting after the share sheet
    // closes, is deliberate: on Android the receiving app reads the file
    // through a content URI that may outlive the future below, so deleting the
    // file we just handed over can truncate the user's own attachment.
    await clearCache();

    final stamp = DateFormat('yyyy-MM-dd').format(result.calculatedAt);
    final file = File('${dir.path}/$_exportPrefix$stamp.pdf');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: 'Redundancy calculation — $stamp',
      sharePositionOrigin: shareOrigin,
    );
  }

  /// Deletes every exported PDF left in the temp directory.
  ///
  /// Called before each export and once at startup (`main.dart`), which
  /// together mean an exported calculation survives at most until the next
  /// launch instead of indefinitely. Best-effort by design: a file the platform
  /// is still holding open must not take the export path or app launch down
  /// with it.
  static Future<void> clearCache() async {
    try {
      final dir = await getTemporaryDirectory();
      if (!dir.existsSync()) return;
      for (final entity in dir.listSync()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (!name.startsWith(_exportPrefix) || !name.endsWith('.pdf')) continue;
        try {
          entity.deleteSync();
        } catch (_) {
          // Locked or already gone; the next sweep will get it.
        }
      }
    } catch (_) {
      // No temp directory to sweep (desktop debug run, widget test).
    }
  }

  static Future<List<int>> buildPdf(CalculationResult result) async {
    final doc = pw.Document(
      title: 'ByeByeJob calculation',
      author: AppInfo.publisher,
    );

    final country = result.country;
    final money = NumberFormat.currency(
      locale: country == Country.uk ? 'en_GB' : 'en_US',
      symbol: country.currencySymbol,
      decimalDigits: 2,
    );
    final calculatedOn =
        DateFormat('d MMMM yyyy').format(result.calculatedAt);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(40, 44, 40, 44),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 12),
          child: _text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          _header(country, calculatedOn),
          pw.SizedBox(height: 20),
          _headline(result, money),
          pw.SizedBox(height: 20),
          _breakdown(result, money),
          if (result.taxBreakdown != null) ...[
            pw.SizedBox(height: 20),
            _tax(result, money),
          ],
          if (result.notes != null && result.notes!.isNotEmpty) ...[
            pw.SizedBox(height: 20),
            _notes(result.notes!),
          ],
          pw.SizedBox(height: 24),
          _sources(country),
          pw.SizedBox(height: 16),
          _disclaimer(),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _header(Country country, String calculatedOn) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            _text(
              country == Country.uk
                  ? 'Redundancy pay calculation'
                  : 'Severance estimate',
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            _text(
              AppInfo.appName,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blueGrey700,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        _text(
          'Calculated $calculatedOn using ${country.displayName} figures '
          'in force at that date.',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 12),
        pw.Divider(color: PdfColors.grey400, height: 1),
      ],
    );
  }

  static pw.Widget _headline(CalculationResult result, NumberFormat money) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.blueGrey50,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _figure('Total gross', money.format(result.totalAmount)),
          _figure('Tax-free', money.format(result.taxFreeAmount)),
          _figure('Estimated deductions',
              money.format(result.totalAmount - result.netAmount)),
          _figure('Estimated net', money.format(result.netAmount),
              emphasis: true),
        ],
      ),
    );
  }

  static pw.Widget _figure(String label, String value,
      {bool emphasis = false}) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _text(
          label,
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 3),
        _text(
          value,
          style: pw.TextStyle(
            fontSize: emphasis ? 15 : 13,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    );
  }

  static pw.Widget _breakdown(CalculationResult result, NumberFormat money) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Breakdown'),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: ['Item', 'Detail', 'Amount'],
          headerStyle: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
          headerDecoration:
              const pw.BoxDecoration(color: PdfColors.blueGrey100),
          cellStyle: const pw.TextStyle(fontSize: 10),
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerRight,
          },
          columnWidths: {
            0: const pw.FlexColumnWidth(3),
            1: const pw.FlexColumnWidth(4),
            2: const pw.FlexColumnWidth(2),
          },
          // TableHelper builds its own Text widgets, so the cells cannot go
          // through [_text] — they are sanitised here instead.
          data: [
            for (final item in result.lineItems)
              [
                toLatin1(item.label),
                toLatin1([
                  item.description,
                  if (item.formula != null) item.formula!,
                ].join('\n')),
                toLatin1(money.format(item.amount)),
              ],
            ['Total gross', '', toLatin1(money.format(result.totalAmount))],
          ],
        ),
      ],
    );
  }

  static pw.Widget _tax(CalculationResult result, NumberFormat money) {
    final tax = result.taxBreakdown!;
    final isUk = result.country == Country.uk;

    final rows = <List<String>>[
      if (isUk) ...[
        ['Personal allowance applied', money.format(tax.personalAllowance)],
        ['Income tax (basic rate)', money.format(tax.taxAtBasicRate)],
        ['Income tax (higher rate)', money.format(tax.taxAtHigherRate)],
        ['Income tax (additional rate)', money.format(tax.taxAtAdditionalRate)],
        ['National Insurance', money.format(tax.nationalInsurance)],
      ] else ...[
        ['Standard deduction applied', money.format(tax.standardDeduction)],
        ['Federal income tax', money.format(tax.totalIncomeTax)],
        ['Social Security', money.format(tax.socialSecurityTax)],
        ['Medicare', money.format(tax.medicareTax)],
        ['State tax entered', money.format(tax.taxAtAdditionalRate)],
      ],
      ['Total deductions', money.format(tax.totalDeductions)],
    ].map((row) => row.map(toLatin1).toList()).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Estimated tax'),
        pw.SizedBox(height: 8),
        pw.TableHelper.fromTextArray(
          headers: const ['', 'Amount'],
          headerStyle: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
          ),
          headerDecoration:
              const pw.BoxDecoration(color: PdfColors.blueGrey100),
          cellStyle: const pw.TextStyle(fontSize: 10),
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerRight,
          },
          columnWidths: {
            0: const pw.FlexColumnWidth(5),
            1: const pw.FlexColumnWidth(2),
          },
          data: rows,
        ),
      ],
    );
  }

  static pw.Widget _notes(String notes) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Notes'),
        pw.SizedBox(height: 6),
        _text(notes, style: const pw.TextStyle(fontSize: 10, lineSpacing: 2)),
      ],
    );
  }

  static pw.Widget _sources(Country country) {
    // The figures are worth nothing to a solicitor or an employer without
    // knowing which year's rules produced them, so the version stamp travels
    // with the document.
    final lines = country == Country.uk
        ? <String>[
            'UK statutory figures in force from '
                '${StatutoryRates.ukRatesEffectiveFrom}: '
                'week\'s pay cap '
                '${StatutoryRates.ukWeeklyPayCap.toStringAsFixed(0)}, '
                'maximum statutory redundancy '
                '${StatutoryRates.ukMaxStatutoryRedundancy.toStringAsFixed(0)}, '
                'first ${StatutoryRates.ukTaxFreeLimit.toStringAsFixed(0)} '
                'of redundancy pay tax-free.',
            StatutoryRates.ukSourceUrl,
            StatutoryRates.ukTaxUrl,
            StatutoryRates.acasUrl,
          ]
        : <String>[
            'US federal figures for tax year ${StatutoryRates.usTaxYear}. '
                'There is no federal requirement for severance pay; any '
                'severance comes from company policy or negotiation.',
            StatutoryRates.usIrsUrl,
            StatutoryRates.usSeverancePayUrl,
            StatutoryRates.usWarnUrl,
          ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sectionTitle('Figures and sources'),
        pw.SizedBox(height: 6),
        for (final line in lines)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 3),
            child: _text(
              line,
              style: const pw.TextStyle(
                fontSize: 9,
                color: PdfColors.grey800,
                lineSpacing: 1.5,
              ),
            ),
          ),
        pw.SizedBox(height: 4),
        _text(
          'Rates last verified ${StatutoryRates.lastUpdated}.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
        ),
      ],
    );
  }

  static pw.Widget _disclaimer() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: _text(
        AppStrings.calculatorDisclaimer,
        style: const pw.TextStyle(
          fontSize: 9,
          color: PdfColors.grey700,
          lineSpacing: 1.5,
        ),
      ),
    );
  }

  static pw.Widget _sectionTitle(String text) {
    return _text(
      text,
      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
    );
  }
}
