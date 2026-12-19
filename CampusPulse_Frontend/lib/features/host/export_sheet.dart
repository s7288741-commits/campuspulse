import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/export/file_exporter.dart';
import '../../data/models.dart';
import '../../domain/csv_export.dart';
import '../../domain/pdf_report.dart';
import '../../state/insight_providers.dart';

Future<void> showExportSheet(BuildContext context, Room room) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.deep,
    constraints: const BoxConstraints(maxWidth: 720),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => ExportSheet(room: room),
  );
}

enum _Kind { analytics, summary, results, pdf }

/// Choose a dataset, preview the first rows, then download or copy it.
class ExportSheet extends ConsumerStatefulWidget {
  const ExportSheet({super.key, required this.room});
  final Room room;

  @override
  ConsumerState<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends ConsumerState<ExportSheet> {
  _Kind _kind = _Kind.analytics;
  bool _busy = false;
  String? _message;
  bool _failed = false;

  bool get _isPdf => _kind == _Kind.pdf;

  CsvFile _build() {
    final a = ref.read(sessionAnalyticsProvider(widget.room.id));
    final now = DateTime.now();
    return switch (_kind) {
      _Kind.analytics => CsvExport.sessionAnalytics(widget.room, a, now),
      _Kind.summary => CsvExport.sessionSummary(widget.room, a, now),
      _Kind.results => CsvExport.pollResults(widget.room, a.pollStats, now),
      _Kind.pdf => const CsvFile(name: '', content: '', rows: 0),
    };
  }

  Future<void> _save() async {
    if (_busy) return;
    final a = ref.read(sessionAnalyticsProvider(widget.room.id));
    if (a.isEmpty) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    late final String fileName;
    late final ExportOutcome outcome;
    if (_isPdf) {
      final pdf = await PdfReport.build(
        room: widget.room,
        analytics: a,
        date: DateTime.now(),
        slug: CsvExport.slug(widget.room.name),
      );
      fileName = pdf.name;
      outcome = await saveBytes(pdf.name, pdf.bytes, 'application/pdf');
    } else {
      final file = _build();
      fileName = file.name;
      outcome = await saveCsv(file);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed =
          outcome == ExportOutcome.failed ||
          outcome == ExportOutcome.unsupported;
      _message = switch (outcome) {
        ExportOutcome.downloaded => 'Saved $fileName',
        ExportOutcome.unsupported => 'PDF saving is available in the web build. Use a CSV on this platform.',
        ExportOutcome.copied => 'Copied the CSV to your clipboard. Direct file saving is available in the web build.',
        ExportOutcome.failed =>
          'The export could not be saved. Please try again.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when the session changes while the sheet is open.
    ref.watch(sessionAnalyticsProvider(widget.room.id));
    final analytics = ref.watch(sessionAnalyticsProvider(widget.room.id));
    final file = _build();
    final empty = _isPdf ? analytics.isEmpty : file.isEmpty;
    final lines = file.content.isEmpty
        ? <String>[]
        : file.content.split('\r\n');
    final preview = lines.take(6).toList();

    Widget option(_Kind k, String title, String detail, IconData icon) {
      final on = _kind == k;
      return Semantics(
        button: true,
        selected: on,
        label: title,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() {
            _kind = k;
            _message = null;
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: on ? AppColors.accent : AppColors.line),
              color: on
                  ? AppColors.accent.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.03),
            ),
            child: Row(
              children: [
                Icon(icon, color: on ? AppColors.accent : AppColors.textMuted),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppText.sans(
                          14.5,
                          color: AppColors.text,
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(detail, style: AppText.caption()),
                    ],
                  ),
                ),
                if (on)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.accent,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 26, 26, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Export data', style: AppText.serif(30)),
            const SizedBox(height: 6),
            Text(
              'CSV opens in Excel, Numbers and Sheets. The PDF is a shareable report.',
              style: AppText.body(),
            ),
            const SizedBox(height: 20),
            option(
              _Kind.analytics,
              'Session analytics',
              'One row per poll: response rate, votes, top answer',
              Icons.insights_outlined,
            ),
            const SizedBox(height: 10),
            option(
              _Kind.summary,
              'Session summary',
              'Headline numbers as metric and value',
              Icons.summarize_outlined,
            ),
            const SizedBox(height: 10),
            option(
              _Kind.results,
              'Poll results',
              'One row per answer option, with votes and percentages',
              Icons.poll_outlined,
            ),
            const SizedBox(height: 10),
            option(
              _Kind.pdf,
              'Session report (PDF)',
              'Summary, poll table and vote bars, ready to share',
              Icons.picture_as_pdf_outlined,
            ),
            const SizedBox(height: 22),
            if (empty)
              const InlineBanner(
                message:
                    'Nothing to export yet. Run a poll first, then come back.',
                icon: Icons.inbox_outlined,
              )
            else if (_isPdf) ...[
              Text(
                'A one-page-or-more A4 report with the same figures as the analytics screen. Text outside Latin characters shows as ? until a font is bundled.',
                style: AppText.caption(),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Download PDF',
                icon: Icons.download_rounded,
                expand: true,
                loading: _busy,
                onPressed: _save,
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.code(12.5, color: AppColors.accentLight),
                    ),
                  ),
                  Text('${file.rows} rows', style: AppText.caption()),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.black.withValues(alpha: 0.28),
                  border: Border.all(color: AppColors.line),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < preview.length; i++)
                        Text(
                          preview[i],
                          style: AppText.code(
                            12,
                            color: i == 0
                                ? AppColors.text
                                : AppColors.textMuted,
                            weight: i == 0 ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                label: 'Download CSV',
                icon: Icons.download_rounded,
                expand: true,
                loading: _busy,
                onPressed: _save,
              ),
            ],
            if (_message != null) ...[
              const SizedBox(height: 14),
              InlineBanner(
                message: _message!,
                tone: _failed ? FeedbackTone.error : FeedbackTone.success,
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Demo data is exported as is. Every file comes from this device\u2019s mock session.',
              textAlign: TextAlign.center,
              style: AppText.caption(),
            ),
          ],
        ),
      ),
    );
  }
}
