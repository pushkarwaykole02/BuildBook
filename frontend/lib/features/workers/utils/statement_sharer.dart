import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:buildbook/core/localization/l10n/app_localizations.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/indian_currency.dart';
import '../domain/worker_models.dart';

abstract final class StatementSharer {
  static String buildWhatsAppText({
    required WorkerStatementModel statement,
    required AppLocalizations l10n,
    required String localeCode,
  }) {
    final buf = StringBuffer();
    final monthDisplay = DateFormatter.toMonthDisplay(
      statement.month,
      localeCode,
    );
    final daysStr = statement.totalDaysWorked % 1 == 0
        ? statement.totalDaysWorked.toInt().toString()
        : statement.totalDaysWorked.toString();

    buf.writeln('*${l10n.appName} — ${l10n.statementHeading}*');
    buf.writeln('${statement.worker.name} (${statement.worker.role})');
    buf.writeln(monthDisplay);
    buf.writeln('------------------------');
    buf.writeln(
      '${l10n.daysWorkedLabel}: $daysStr (${l10n.presentHalfSummary(statement.presentDays, statement.halfDays)})',
    );
    buf.writeln(
      '${l10n.dailyWageShort}: ${formatIndianRupees(statement.worker.dailyWagePaise)}',
    );
    buf.writeln(
      '${l10n.totalEarnedLabel}: ${formatIndianRupees(statement.earnedPaise)}',
    );

    if (statement.carryForwardAdvancePaise > 0) {
      buf.writeln(
        '${l10n.advanceCarriedForward}: -${formatIndianRupees(statement.carryForwardAdvancePaise)}',
      );
    } else if (statement.previousUnpaidPaise > 0) {
      buf.writeln(
        '${l10n.previousUnpaidBalance}: +${formatIndianRupees(statement.previousUnpaidPaise)}',
      );
    }

    if (statement.absentDates.isNotEmpty) {
      final dates = statement.absentDates
          .map((d) => DateFormatter.toDisplayDate(d, localeCode))
          .join(', ');
      buf.writeln('${l10n.absentDatesLabel} (${statement.absentDays}): $dates');
    } else {
      buf.writeln('${l10n.daysAbsentLabel}: 0');
    }

    buf.writeln('------------------------');
    buf.writeln('${l10n.advancesTakenTitle}:');
    if (statement.payments.isEmpty) {
      buf.writeln('  - ${l10n.noAdvancesInMonth}');
    } else {
      for (final p in statement.payments) {
        final dateStr = DateFormatter.toDisplayDate(p.date, localeCode);
        final notePart = (p.note != null && p.note!.isNotEmpty)
            ? ' (${p.note})'
            : '';
        buf.writeln(
          '  • $dateStr: ${formatIndianRupees(p.amountPaise)} [${p.type}]$notePart',
        );
      }
    }

    buf.writeln(
      '${l10n.totalTakenLabel}: ${formatIndianRupees(statement.totalPaidPaise)}',
    );
    buf.writeln('------------------------');
    if (statement.isAdvanceGiven) {
      buf.writeln(
        '*${l10n.advanceGivenLabel}: ${formatIndianRupees(statement.advanceGivenPaise)}*',
      );
    } else if (statement.salaryToPayPaise == 0) {
      buf.writeln('*${l10n.settledZeroLabel}*');
    } else {
      buf.writeln(
        '*${l10n.salaryToPayToday}: ${formatIndianRupees(statement.salaryToPayPaise)}*',
      );
    }

    return buf.toString();
  }

  static Future<void> shareWhatsAppText({
    required WorkerStatementModel statement,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final text = buildWhatsAppText(
      statement: statement,
      l10n: l10n,
      localeCode: localeCode,
    );
    await Share.share(text);
  }

  static Future<void> sharePdf({
    required WorkerStatementModel statement,
    required AppLocalizations l10n,
    required String localeCode,
  }) async {
    final regularData = await rootBundle.load(
      'assets/fonts/NotoSans-Regular.ttf',
    );
    final boldData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    final devRegularData = await rootBundle.load(
      'assets/fonts/NotoSansDevanagari-Regular.ttf',
    );
    final devBoldData = await rootBundle.load(
      'assets/fonts/NotoSansDevanagari-Bold.ttf',
    );

    final regularFont = pw.Font.ttf(regularData);
    final boldFont = pw.Font.ttf(boldData);
    final devRegularFont = pw.Font.ttf(devRegularData);
    final devBoldFont = pw.Font.ttf(devBoldData);

    final theme = pw.ThemeData.withFont(
      base: regularFont,
      bold: boldFont,
      fontFallback: [devRegularFont, devBoldFont],
    );

    final monthDisplay = DateFormatter.toMonthDisplay(
      statement.month,
      localeCode,
    );
    final daysStr = statement.totalDaysWorked % 1 == 0
        ? statement.totalDaysWorked.toInt().toString()
        : statement.totalDaysWorked.toString();

    final pdf = pw.Document(theme: theme);
    final navy = PdfColor.fromInt(0xFF001835);
    final orange = PdfColor.fromInt(0xFFA73A00);
    final green = PdfColor.fromInt(0xFF15803D);
    final red = PdfColor.fromInt(0xFFBA1A1A);
    final surface = PdfColor.fromInt(0xFFF4F6FA);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (ctx) => [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              color: navy,
              borderRadius: pw.BorderRadius.circular(12),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      l10n.appName,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      l10n.statementHeading,
                      style: pw.TextStyle(
                        color: PdfColor.fromInt(0xFFD5E3FF),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: pw.BoxDecoration(
                    color: orange,
                    borderRadius: pw.BorderRadius.circular(20),
                  ),
                  child: pw.Text(
                    monthDisplay,
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 12,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Worker Details
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: surface,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      statement.worker.name,
                      style: pw.TextStyle(
                        fontSize: 17,
                        fontWeight: pw.FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    pw.Text(
                      '${statement.worker.role} • ${statement.worker.phone}',
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      l10n.dailyWageShort,
                      style: const pw.TextStyle(fontSize: 11),
                    ),
                    pw.Text(
                      formatIndianRupees(statement.worker.dailyWagePaise),
                      style: pw.TextStyle(
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                        color: navy,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 16),

          // Attendance & Earnings Table
          _pdfRow(
            l10n.daysWorkedLabel,
            '$daysStr (${l10n.presentHalfSummary(statement.presentDays, statement.halfDays)})',
          ),
          _pdfRow(
            l10n.daysAbsentLabel,
            statement.absentDates.isEmpty
                ? '0 (${l10n.noAbsentDays})'
                : '${statement.absentDays} (${statement.absentDates.map((d) => DateFormatter.toDisplayDate(d, localeCode)).join(', ')})',
          ),
          _pdfRow(
            l10n.totalEarnedLabel,
            formatIndianRupees(statement.earnedPaise),
            bold: true,
          ),
          if (statement.carryForwardAdvancePaise > 0)
            _pdfRow(
              l10n.advanceCarriedForward,
              '-${formatIndianRupees(statement.carryForwardAdvancePaise)}',
              valueColor: red,
            ),
          if (statement.previousUnpaidPaise > 0)
            _pdfRow(
              l10n.previousUnpaidBalance,
              '+${formatIndianRupees(statement.previousUnpaidPaise)}',
              valueColor: green,
            ),
          pw.SizedBox(height: 16),

          // Payments Table
          pw.Text(
            l10n.paymentHistoryTitle,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: navy,
            ),
          ),
          pw.SizedBox(height: 8),
          if (statement.payments.isEmpty)
            pw.Text(
              l10n.noWorkerPayments,
              style: const pw.TextStyle(fontSize: 12),
            )
          else
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300),
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: surface),
                  children: [
                    _cell(l10n.paymentDateLabel, bold: true),
                    _cell(l10n.paymentTypeLabel, bold: true),
                    _cell(l10n.noteLabel, bold: true),
                    _cell(l10n.paymentAmountGiveLabel, bold: true, right: true),
                  ],
                ),
                ...statement.payments.map(
                  (p) => pw.TableRow(
                    children: [
                      _cell(DateFormatter.toDisplayDate(p.date, localeCode)),
                      _cell('${p.type} (${p.mode})'),
                      _cell(p.note ?? '—'),
                      _cell(
                        formatIndianRupees(p.amountPaise),
                        right: true,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          pw.SizedBox(height: 14),
          _pdfRow(
            l10n.totalTakenLabel,
            formatIndianRupees(statement.totalPaidPaise),
            bold: true,
          ),
          pw.SizedBox(height: 16),

          // Final Settlement Box
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: statement.isAdvanceGiven
                  ? PdfColor.fromInt(0xFFFFDAD6)
                  : PdfColor.fromInt(0xFFDCFCE7),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  statement.isAdvanceGiven
                      ? l10n.advanceGivenLabel
                      : (statement.salaryToPayPaise == 0
                            ? l10n.settledZeroLabel
                            : l10n.salaryToPayToday),
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                    color: statement.isAdvanceGiven ? red : green,
                  ),
                ),
                pw.Text(
                  statement.isAdvanceGiven
                      ? formatIndianRupees(statement.advanceGivenPaise)
                      : formatIndianRupees(statement.salaryToPayPaise),
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: statement.isAdvanceGiven ? red : green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final safeName = statement.worker.name.replaceAll(
      RegExp(r'[^a-zA-Z0-9]+'),
      '_',
    );
    final file = File(
      '${dir.path}/BuildBook_${safeName}_${statement.month}.pdf',
    );
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles(
      [XFile(file.path)],
      text:
          '${l10n.statementHeading} — ${statement.worker.name} ($monthDisplay)',
    );
  }

  static pw.Widget _pdfRow(
    String label,
    String value, {
    bool bold = false,
    PdfColor? valueColor,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Expanded(
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 12,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _cell(String text, {bool bold = false, bool right = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        textAlign: right ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
