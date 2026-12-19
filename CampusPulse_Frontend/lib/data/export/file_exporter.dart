/// Saves a CSV for the person using the app. On the web it downloads a file;
/// elsewhere it copies the text to the clipboard (no extra packages needed,
/// and the share/save flow can be added when a native target is built).
library;

export 'export_outcome.dart';
export 'file_exporter_stub.dart'
    if (dart.library.js_interop) 'file_exporter_web.dart';
