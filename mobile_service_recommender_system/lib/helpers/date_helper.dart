/// Date/time helpers for ISO strings, DateTime, and relative time calculations.
abstract final class DateHelper {
  /// Parses [DateTime], ISO [String], or epoch ms.
  static DateTime? parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  static DateTime parseDateOrNow(dynamic value) {
    return parseDate(value) ?? DateTime.now();
  }

  static String? toIsoString(DateTime? dateTime) {
    return dateTime?.toIso8601String();
  }

  static String relativeTime(DateTime dateTime, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(dateTime);

    if (diff.isNegative || diff.inSeconds < 60) {
      return 'Just now';
    }
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return m == 1 ? '1 minute ago' : '$m minutes ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return h == 1 ? '1 hour ago' : '$h hours ago';
    }
    if (diff.inDays < 7) {
      final d = diff.inDays;
      return d == 1 ? 'Yesterday' : '$d days ago';
    }
    if (diff.inDays < 30) {
      final w = (diff.inDays / 7).floor();
      return w == 1 ? '1 week ago' : '$w weeks ago';
    }
    if (diff.inDays < 365) {
      final mo = (diff.inDays / 30).floor();
      return mo == 1 ? '1 month ago' : '$mo months ago';
    }
    final y = (diff.inDays / 365).floor();
    return y == 1 ? '1 year ago' : '$y years ago';
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime endOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day, 23, 59, 59, 999);
  }

  /// Inclusive range check: [date] between [start] and [end] (by calendar day).
  static bool isInDateRange(DateTime date, DateTime start, DateTime end) {
    final d = startOfDay(date);
    final s = startOfDay(start);
    final e = startOfDay(end);
    return !d.isBefore(s) && !d.isAfter(e);
  }

  static DateTimeRange weekRange({DateTime? anchor}) {
    final ref = anchor ?? DateTime.now();
    final weekday = ref.weekday;
    final start = startOfDay(ref.subtract(Duration(days: weekday - 1)));
    final end = endOfDay(start.add(const Duration(days: 6)));
    return DateTimeRange(start: start, end: end);
  }

  static DateTimeRange monthRange({DateTime? anchor}) {
    final ref = anchor ?? DateTime.now();
    final start = DateTime(ref.year, ref.month, 1);
    final end = DateTime(ref.year, ref.month + 1, 0, 23, 59, 59, 999);
    return DateTimeRange(start: start, end: end);
  }
}

/// Simple date range holder (avoids importing material in models).
class DateTimeRange {
  const DateTimeRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}
