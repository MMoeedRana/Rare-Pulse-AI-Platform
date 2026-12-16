import 'package:intl/intl.dart';

/// Date and number formatting helpers.
class Fmt {
  Fmt._();

  static String dateTime(DateTime d) => DateFormat('d MMM y, h:mm a').format(d);
  static String date(DateTime d) => DateFormat('d MMM y').format(d);
  static String weekday(DateTime d) => DateFormat('E').format(d);

  static String ago(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    if (diff.inDays < 7) return '${diff.inDays} d ago';
    return date(d);
  }

  static String percent(double v) {
    final p = (v * 100).round();
    return '${p >= 0 ? '+' : ''}$p%';
  }

  static String greeting([DateTime? now]) {
    final h = (now ?? DateTime.now()).hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
