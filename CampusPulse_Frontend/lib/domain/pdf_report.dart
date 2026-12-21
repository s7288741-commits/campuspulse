import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/models.dart';
import 'analytics.dart';
import '../core/utils/plural.dart';

/// A generated PDF and its file name.
class PdfFile {
  const PdfFile({required this.name, required this.bytes});
  final String name;
  final Uint8List bytes;
}

/// Builds the one-document session report from [SessionAnalytics].
///
/// The built-in PDF fonts only cover Latin-1, so other scripts are shown as
/// "?" rather than silently dropped. Bundle a font before shipping this to
/// audiences that use other scripts.
class PdfReport {
  static String safe(String s) {
    final b = StringBuffer();
    for (final r in s.runes) {
      b.write(
        r >= 0x20 && r <= 0xFF && !(r >= 0x7F && r < 0xA0)
            ? String.fromCharCode(r)
            : (r == 0x2019 ? "'" : '?'),
      );
    }
    return b.toString();
  }

  static String _pct(double v) => '${(v * 100).toStringAsFixed(1)}%';

  static String fileName(String slug, String code, DateTime d) {
    final date =
        '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
    return 'campuspulse_${slug}_${code.toLowerCase()}_session-report_$date.pdf';
  }

  static Future<PdfFile> build({
    required Room room,
    required SessionAnalytics analytics,
    required DateTime date,
    required String slug,
    bool demo = true,
  }) async {
    final a = analytics;
    final doc = pw.Document(
      title: 'CampusPulse session report',
      author: 'CampusPulse',
    );
    const ink = PdfColor.fromInt(0xFF1B2540);
    const gold = PdfColor.fromInt(0xFFB8893A);
    const grey = PdfColor.fromInt(0xFF6B7385);

    pw.Widget metric(String v, String l) => pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        margin: const pw.EdgeInsets.only(right: 8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey400),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(v, style: pw.TextStyle(fontSize: 18, color: ink)),
            pw.SizedBox(height: 3),
            pw.Text(l, style: const pw.TextStyle(fontSize: 8, color: grey)),
          ],
        ),
      ),
    );

    pw.Widget bar(double share) => pw.Stack(
      children: [
        pw.Container(height: 6, color: PdfColors.grey200),
        pw.Container(height: 6, width: 300 * share.clamp(0, 1), color: gold),
      ],
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        footer: (c) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Page ${c.pageNumber} of ${c.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: grey),
          ),
        ),
        build: (c) => [
          pw.Text(
            'SESSION REPORT',
            style: pw.TextStyle(fontSize: 9, color: gold, letterSpacing: 2),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            safe(room.name),
            style: pw.TextStyle(fontSize: 24, color: ink),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Room code ${room.code}  |  Generated ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
            style: const pw.TextStyle(fontSize: 10, color: grey),
          ),
          if (demo) ...[
            pw.SizedBox(height: 10),
            pw.Text(
              'Demo data: calculated from a local mock session, not stored server data.',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.red800),
            ),
          ],
          pw.SizedBox(height: 18),
          pw.Row(
            children: [
              metric('${a.totalParticipants}', 'PARTICIPANTS'),
              metric('${a.totalPolls}', 'POLLS'),
              metric('${a.totalVotes}', 'VOTES'),
              metric(_pct(a.avgResponseRate), 'AVG PARTICIPATION'),
              metric(_pct(a.engagementRate), 'ENGAGEMENT'),
            ],
          ),
          pw.SizedBox(height: 22),
          pw.Text(
            'Poll comparison',
            style: pw.TextStyle(fontSize: 14, color: ink),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(fontSize: 9, color: ink),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
            },
            headers: [
              '#',
              'Question',
              'Votes',
              'Eligible',
              'Response',
              'Top answer',
            ],
            data: [
              for (final s in a.pollStats)
                [
                  '${s.number}',
                  safe(s.poll.question),
                  '${s.votes}',
                  '${s.eligible}',
                  _pct(s.responseRate),
                  s.top == null ? '-' : safe(s.top!.label),
                ],
            ],
          ),
          pw.SizedBox(height: 22),
          pw.Text(
            'Vote distribution',
            style: pw.TextStyle(fontSize: 14, color: ink),
          ),
          for (final s in a.pollStats) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              'Poll ${s.number}: ${safe(s.poll.question)}',
              style: pw.TextStyle(fontSize: 10, color: ink),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              '${plural(s.votes, 'vote')}, ${s.unanswered} did not answer',
              style: const pw.TextStyle(fontSize: 8, color: grey),
            ),
            pw.SizedBox(height: 6),
            for (final o in s.poll.options)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 5),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: 130,
                      child: pw.Text(
                        safe(o.label),
                        maxLines: 1,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                    pw.SizedBox(width: 300, child: bar(s.poll.share(o))),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '${o.votes} (${_pct(s.poll.share(o))})',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );

    return PdfFile(
      name: fileName(slug, room.code, date),
      bytes: Uint8List.fromList(await doc.save()),
    );
  }
}
