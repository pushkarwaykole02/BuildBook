import 'package:intl/intl.dart';

final NumberFormat _indianWholeFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

final NumberFormat _indianDecimalFormat = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

/// Format integer paise in Indian numbering style (e.g. 14250000 -> ₹1,42,500).
String formatIndianRupees(int paise, {bool showPlusSign = false}) {
  final isNegative = paise < 0;
  final absPaise = paise.abs();
  final rupees = absPaise / 100.0;
  final formatted = (absPaise % 100 == 0)
      ? _indianWholeFormat.format(absPaise ~/ 100)
      : _indianDecimalFormat.format(rupees);

  if (isNegative) return '-$formatted';
  if (showPlusSign && paise > 0) return '+$formatted';
  return formatted;
}
