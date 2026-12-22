/// A small RFC 4180 CSV writer.
///
/// * Cells holding a comma, a double quote, CR or LF are quoted, and quotes
///   inside are doubled.
/// * Lines end with CRLF.
/// * Text that a spreadsheet would run as a formula (starting with `=`,
///   `+`, `-`, `@`, tab or CR) gets a leading apostrophe. Participants type
///   nicknames and word-cloud answers, so this matters (CSV injection).
///   Numbers are written as numbers and never get the apostrophe, so a
///   negative number stays a number.
abstract final class Csv {
  static String cell(Object? value) {
    if (value == null) return '';
    if (value is num) return '$value';
    var t = value is DateTime ? value.toUtc().toIso8601String() : '$value';
    if (t.isNotEmpty && '=+-@\t\r'.contains(t[0])) t = "'$t";
    if (t.contains(RegExp(r'[",\r\n]'))) {
      t = '"${t.replaceAll('"', '""')}"';
    }
    return t;
  }

  static String encode(List<List<Object?>> rows) =>
      rows.map((r) => r.map(cell).join(',')).join('\r\n');
}
