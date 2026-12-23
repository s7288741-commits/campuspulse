import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/pdf_report.dart';

const _family = 'NotoSansDevanagariPdf';
Future<void>? _loading;

Future<void> _loadFont() => _loading ??=
    (FontLoader(_family)..addFont(
          rootBundle.load('assets/fonts/NotoSansDevanagari-Regular.ttf'),
        ))
        .load();

/// Devanagari and plain Latin are in the bundled font. Any other script
/// uses whatever font the browser build can fetch.
bool _bundled(String s) =>
    s.runes.every((r) => r < 0x250 || (r >= 0x900 && r <= 0x97F));

/// Draws [text] with Flutter's own text engine, which joins and orders
/// Devanagari letters correctly (the PDF library does not), as a picture
/// for the PDF.
Future<PdfTextImage> paintPdfText(
  String text, {
  required double size,
  required double maxWidth,
  int? maxLines,
}) async {
  await _loadFont();
  const scale = 4.0;
  TextPainter layout() => TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: _family,
        fontSize: size,
        height: 1.35,
        color: const Color(0xFF1B2540),
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '\u2026',
  )..layout(maxWidth: maxWidth);

  var painter = layout();
  if (!_bundled(text)) {
    // The first use of another script makes the engine fetch a font for
    // it; wait for that, but not for long.
    final ready = Completer<void>();
    void done() {
      if (!ready.isCompleted) ready.complete();
    }

    final fonts = PaintingBinding.instance.systemFonts..addListener(done);
    await ready.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    fonts.removeListener(done);
    painter.dispose();
    painter = layout();
  }
  final width = (painter.width * scale).ceil().clamp(1, 8192);
  final height = (painter.height * scale).ceil().clamp(1, 8192);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  painter.paint(canvas, Offset.zero);
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  image.dispose();
  picture.dispose();
  painter.dispose();
  return PdfTextImage(
    rgba: data!.buffer.asUint8List(),
    pixelWidth: width,
    pixelHeight: height,
    width: width / scale,
    height: height / scale,
  );
}
