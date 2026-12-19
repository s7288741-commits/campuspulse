import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import '../../domain/csv_export.dart';
import 'export_outcome.dart';

/// Downloads the CSV as a UTF-8 file. A byte-order mark is added so Excel
/// reads accented names correctly.
Future<ExportOutcome> saveCsv(CsvFile file) async {
  try {
    final blob = web.Blob(
      ['\uFEFF${file.content}'.toJS].toJS,
      web.BlobPropertyBag(type: 'text/csv;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final link = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = file.name;
    link.click();
    web.URL.revokeObjectURL(url);
    return ExportOutcome.downloaded;
  } catch (_) {
    return ExportOutcome.failed;
  }
}

Future<ExportOutcome> saveBytes(
  String name,
  Uint8List bytes,
  String mimeType,
) async {
  try {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(type: mimeType),
    );
    final url = web.URL.createObjectURL(blob);
    final link = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = name;
    link.click();
    web.URL.revokeObjectURL(url);
    return ExportOutcome.downloaded;
  } catch (_) {
    return ExportOutcome.failed;
  }
}
