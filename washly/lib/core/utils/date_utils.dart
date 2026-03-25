import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy', 'es').format(date);
  }

  static String formatDateLong(DateTime date) {
    return DateFormat("EEEE, d 'de' MMMM 'de' yyyy", 'es').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('HH:mm', 'es').format(date);
  }

  static String formatMonth(DateTime date) {
    return DateFormat('MMMM yyyy', 'es').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('d MMM', 'es').format(date);
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static DateTime startOfDay(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static int daysBetween(DateTime from, DateTime to) {
    final f = startOfDay(from);
    final t = startOfDay(to);
    return t.difference(f).inDays.abs();
  }

  static String relativeDate(DateTime date) {
    const int daysInWeek = 7;
    const int daysInMonth = 30;
    final now = DateTime.now();
    final diff = daysBetween(date, now);
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    if (diff < daysInWeek) return 'Hace $diff días';
    if (diff < daysInMonth) return 'Hace ${(diff / daysInWeek).floor()} semana(s)';
    return formatDate(date);
  }
}
