import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final _date = DateFormat('dd/MM/yyyy');
  static final _monthYear = DateFormat('MMMM yyyy', 'pt_BR');
  static final _shortMonthYear = DateFormat('MMM/yy', 'pt_BR');
  static final _dayMonth = DateFormat('dd MMM', 'pt_BR');

  static String formatDate(DateTime date) => _date.format(date);

  static String formatMonthYear(DateTime date) {
    final formatted = _monthYear.format(date);
    return formatted[0].toUpperCase() + formatted.substring(1);
  }

  static String formatShortMonthYear(DateTime date) =>
      _shortMonthYear.format(date);

  static String formatDayMonth(DateTime date) => _dayMonth.format(date);

  /// Returns "Hoje", "Ontem" or the formatted date.
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Hoje';
    if (dateOnly == today.subtract(const Duration(days: 1))) return 'Ontem';
    return formatDate(date);
  }
}

