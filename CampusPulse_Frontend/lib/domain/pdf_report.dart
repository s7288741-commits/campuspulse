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

/// A line of text drawn as a picture (sizes in PDF points).
class PdfTextImage {
  const PdfTextImage({
    required this.rgba,
    required this.pixelWidth,
    required this.pixelHeight,
    required this.width,
    required this.height,
  });
  final Uint8List rgba;
  final int pixelWidth;
  final int pixelHeight;
  final double width;
  final double height;
}

/// Draws text the built-in PDF fonts cannot show.
typedef PdfTextPainter = Future<PdfTextImage> Function(
  String text, {
  required double size,
  required double maxWidth,
  int? maxLines,
});

/// Builds the one-document session report from [SessionAnalytics].
///
/// The built-in PDF fonts only cover Latin-1. Text in other scripts (Hindi,
/// Marathi, ...) goes through the painter passed to [build]; without one it
/// is shown as "?" rather than silently dropped.
class PdfReport {
  static bool _latin(String s) => !safe(s.replaceAll('?', '')).contains('?');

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

  // Text widths in points, on an A4 page with 40 pt margins.
  static const _page = 515.0;
  static const _question = 200.0;
  static const _top = 110.0;
  static const _label = 130.0;

  /// One row per possible answer. A word cloud has no options: its rows are
  /// the words people gave.
  static List<({String label, int votes, double share})> answerRows(Poll p) =>
      p.kind == PollKind.wordCloud
      ? [
          for (final w in p.words)
            (
              label: w.word,
              votes: w.count,
              share: p.totalVotes == 0 ? 0 : w.count / p.totalVotes,
            ),
        ]
      : [
          for (final o in p.options)
            (
              label: o.isCorrect ?? false
                  ? '${o.label} (right answer)'
                  : o.label,
              votes: o.votes,
              share: p.share(o),
            ),
        ];

  static String topAnswer(PollStat s) =>
      s.votes == 0 ? '-' : s.poll.topAnswer ?? '-';

  static Future<PdfFile> build({
    required Room room,
    required SessionAnalytics analytics,
    required DateTime date,
    required String slug,
    bool demo = true,
    PdfTextPainter? painter,
  }) async {
    final a = analytics;
    // Pictures for text the PDF fonts lack, made before the (synchronous)
    // page layout.
    final pictures = <(String, double, double), PdfTextImage>{};
    Future<void> prepare(
      String s,
      double size,
      double maxWidth, {
      int? maxLines,
    }) async {
      if (painter == null || _latin(s)) return;
      pictures[(s, size, maxWidth)] ??= await painter(
        s,
        size: size,
        maxWidth: maxWidth,
        maxLines: maxLines,
      );
    }

    await prepare(room.name, 24, _page);
    for (final s in a.pollStats) {
      await prepare(s.poll.question, 9, _question);
      await prepare(s.poll.question, 10, _page);
      await prepare(topAnswer(s), 9, _top);
      for (final row in answerRows(s.poll)) {
        await prepare(row.label, 9, _label, maxLines: 1);
      }
    }

    pw.Widget words(
      String s,
      double size,
      double maxWidth, {
      PdfColor? color,
      int? maxLines,
    }) {
      final p = pictures[(s, size, maxWidth)];
      if (p == null) {
        return pw.Text(
          safe(s),
          maxLines: maxLines,
          style: pw.TextStyle(fontSize: size, color: color),
        );
      }
      return pw.Image(
        pw.RawImage(bytes: p.rgba, width: p.pixelWidth, height: p.pixelHeight),
        width: p.width,
        height: p.height,
      );
    }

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
          words(room.name, 24, _page, color: ink),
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
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FixedColumnWidth(_question + 12),
              2: const pw.FixedColumnWidth(40),
              3: const pw.FixedColumnWidth(48),
              4: const pw.FixedColumnWidth(56),
              5: const pw.FixedColumnWidth(_top + 12),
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
                  words(s.poll.question, 9, _question),
                  '${s.votes}',
                  '${s.eligible}',
                  _pct(s.responseRate),
                  words(topAnswer(s), 9, _top),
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
              'Poll ${s.number} \u00b7 ${s.poll.kind.label}',
              style: const pw.TextStyle(fontSize: 8, color: gold),
            ),
            pw.SizedBox(height: 2),
            words(s.poll.question, 10, _page, color: ink),
            pw.SizedBox(height: 2),
            pw.Text(
              '${plural(s.votes, 'vote')}, ${s.unanswered} did not answer',
              style: const pw.TextStyle(fontSize: 8, color: grey),
            ),
            pw.SizedBox(height: 6),
            for (final o in answerRows(s.poll))
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 5),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: _label,
                      child: pw.Align(
                        alignment: pw.Alignment.centerLeft,
                        child: words(o.label, 9, _label, maxLines: 1),
                      ),
                    ),
                    pw.SizedBox(width: 300, child: bar(o.share)),
                    pw.SizedBox(width: 8),
                    pw.Text(
                      '${o.votes} (${_pct(o.share)})',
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
