/// Short relative time, e.g. "just now", "12 min ago", "3 days ago".
String timeAgo(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inSeconds < 45) return 'just now';
  if (diff.inMinutes < 60) {
    final m = diff.inMinutes.clamp(1, 59);
    return '$m min ago';
  }
  if (diff.inHours < 24) return '${diff.inHours} hr ago';
  final d = diff.inDays;
  return d == 1 ? 'yesterday' : '$d days ago';
}
