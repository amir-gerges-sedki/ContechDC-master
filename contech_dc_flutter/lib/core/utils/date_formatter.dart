import 'package:intl/intl.dart';

class DateFormatter {
  static String formatShort(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) return '-';
    try {
      final str = dateStr.toString();
      if (str.length >= 10 && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(str)) {
        final parsed = DateTime.parse(str.substring(0, 10));
        return DateFormat('MMM d, y').format(parsed);
      }
      final parsed = DateTime.parse(str);
      return DateFormat('MMM d, y').format(parsed);
    } catch (_) {
      return dateStr.toString();
    }
  }

  static String formatDateTime(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) return '-';
    try {
      final parsed = DateTime.parse(dateStr.toString());
      return DateFormat('MMM d, y • HH:mm').format(parsed.toLocal());
    } catch (_) {
      return dateStr.toString();
    }
  }

  static String todayIsoDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }
}
