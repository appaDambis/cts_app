import 'package:intl/intl.dart';

/// Utility helpers for formatting ISO date strings and [DateTime] objects.
class DateFormatter {
  DateFormatter._();

  /// e.g. "Jun 15, 2026"
  static String formatDate(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return isoString;
    return DateFormat.yMMMd().format(dt);
  }

  /// e.g. "Jun 15, 2026 · 1:40 PM"
  static String formatDateTime(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return isoString;
    return '${DateFormat.yMMMd().format(dt)} · ${DateFormat.jm().format(dt)}';
  }

  /// e.g. "2 hours ago", "Just now"
  static String timeAgo(String isoString) {
    final dt = DateTime.tryParse(isoString);
    if (dt == null) return isoString;
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat.yMMMd().format(dt);
  }
}
