import 'package:intl/intl.dart';

abstract final class DateFormatter {
  static String toIsoDate(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  static String toDisplayDate(String isoDate, String localeCode) {
    try {
      final dt = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy', localeCode).format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  static String toMonthDisplay(String yearMonth, String localeCode) {
    try {
      final dt = DateTime.parse('$yearMonth-01');
      return DateFormat('MMMM yyyy', localeCode).format(dt);
    } catch (_) {
      return yearMonth;
    }
  }
}
