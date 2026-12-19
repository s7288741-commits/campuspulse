import 'package:flutter/services.dart';

import '../../domain/csv_export.dart';
import 'export_outcome.dart';

Future<ExportOutcome> saveCsv(CsvFile file) async {
  try {
    await Clipboard.setData(ClipboardData(text: file.content));
    return ExportOutcome.copied;
  } catch (_) {
    return ExportOutcome.failed;
  }
}

/// Binary files need a native save/share flow that is not built yet.
Future<ExportOutcome> saveBytes(
  String name,
  Uint8List bytes,
  String mimeType,
) async => ExportOutcome.unsupported;
