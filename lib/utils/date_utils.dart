import 'package:intl/intl.dart';

class DateUtils {
  // Week starts on Monday
  static const int weekStartDay = DateTime.monday;

  // Format date as YYYY-MM-DD
  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // Parse YYYY-MM-DD to DateTime
  static DateTime parseDate(String dateStr) {
    return DateFormat('yyyy-MM-dd').parse(dateStr);
  }

  // Get the start of the week (Monday)
  static DateTime getWeekStart(DateTime date) {
    // Calculate days since Monday (DateTime.monday = 1, Sunday = 7)
    final daysFromMonday = (date.weekday - weekStartDay) % 7;
    final monday = date.subtract(Duration(days: daysFromMonday));
    return DateTime(monday.year, monday.month, monday.day);
  }

  // Get the end of the week (Sunday) for a given date
  static DateTime getWeekEnd(DateTime date) {
    final weekStart = getWeekStart(date);
    return weekStart.add(const Duration(days: 6));
  }

  // Get week start as formatted string
  static String getWeekStartString(DateTime date) {
    return formatDate(getWeekStart(date));
  }

  // Get week end as formatted string
  static String getWeekEndString(DateTime date) {
    return formatDate(getWeekEnd(date));
  }

  // Get current week start (Monday of current week)
  static String getCurrentWeekStart() {
    return formatDate(getWeekStart(DateTime.now()));
  }

  // Get current week end
  static String getCurrentWeekEnd() {
    return getWeekEndString(DateTime.now());
  }

  // Get all dates in a week range
  static List<DateTime> getDatesInWeek(DateTime weekStart) {
    return List.generate(7, (index) => weekStart.add(Duration(days: index)));
  }

  // Format date range for display (e.g., "Dec 2 – Dec 8, 2025")
  static String formatWeekRange(DateTime weekStart, DateTime weekEnd) {
    final startMonth = DateFormat('MMM').format(weekStart);
    final startDay = weekStart.day;
    final endMonth = DateFormat('MMM').format(weekEnd);
    final endDay = weekEnd.day;
    final year = weekEnd.year;

    if (startMonth == endMonth) {
      return '$startMonth $startDay – $endDay, $year';
    } else {
      return '$startMonth $startDay – $endMonth $endDay, $year';
    }
  }

  // Format date for display (e.g., "Mon 02")
  static String formatDayLabel(DateTime date) {
    final weekday = DateFormat('E').format(date); // Mon, Tue, etc.
    final day = DateFormat('dd').format(date);
    return '$weekday $day';
  }

  // Format date for display in Chinese (e.g., "周一 12/02")
  static String formatDayLabelChinese(DateTime date) {
    const weekdayNames = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    final weekday = weekdayNames[date.weekday % 7];
    final month = DateFormat('MM').format(date);
    final day = DateFormat('dd').format(date);
    return '$weekday $month/$day';
  }

  // Check if a date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  // Get today's date as formatted string
  static String getTodayString() {
    return formatDate(DateTime.now());
  }
}
