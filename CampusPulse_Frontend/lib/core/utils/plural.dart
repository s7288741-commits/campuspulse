/// "1 vote", "2 votes", "1 person", "3 people".
///
/// Every count shown to a person goes through this, so no screen ever
/// says "1 votes" or "1 people".
String plural(int count, String one, [String? many]) =>
    '$count ${count == 1 ? one : (many ?? '${one}s')}';

/// The word alone, for text where the number is shown elsewhere.
String pluralWord(int count, String one, [String? many]) =>
    count == 1 ? one : (many ?? '${one}s');
