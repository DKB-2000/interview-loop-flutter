import 'package:intl/intl.dart';

// Date formats from the handoffs. Patterns are fixed by the design; the
// weekday name uses the Korean locale data loaded by the Material
// localizations delegate.

/// "2026.12.02".
String formatDate(DateTime date) => DateFormat('yyyy.MM.dd').format(date);

/// "2026.12.20 (일) 14:00".
String formatDateTimeWithWeekday(DateTime dateTime, String locale) =>
    DateFormat('yyyy.MM.dd (E) HH:mm', locale).format(dateTime);

/// "2026.12.20 (일)".
String formatDateWithWeekday(DateTime date, String locale) =>
    DateFormat('yyyy.MM.dd (E)', locale).format(date);

/// "14:05" (24-hour, as in the interview list).
String formatClockTime(int hour, int minute) =>
    '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}';

/// "2026년 12월 20일 일요일 14시 00분" (screen reader form of a date-time).
String formatDateTimeForSemantics(DateTime dateTime, String locale) =>
    DateFormat('y년 M월 d일 EEEE HH시 mm분', locale).format(dateTime);

/// "2026년 12월 21일 월요일" (screen reader form of a date with weekday).
String formatDateWithWeekdayForSemantics(DateTime date, String locale) =>
    DateFormat('y년 M월 d일 EEEE', locale).format(date);

/// "14시 30분" (screen reader form of a time of day).
String formatClockTimeForSemantics(int hour, int minute) => '$hour시 $minute분';

/// "2026년 12월 20일" (screen reader form of a date).
String formatDateForSemantics(DateTime date, String locale) =>
    DateFormat('y년 M월 d일', locale).format(date);

/// "12.17" in the current year of [today], else "2025.12.17" (handoff 11
/// "최근 {date}").
String formatRecentDate(DateTime date, DateTime today) =>
    date.year == today.year
    ? DateFormat('MM.dd').format(date)
    : formatDate(date);

/// "12월 17일" in the current year, else "2025년 12월 17일".
String formatRecentDateForSemantics(DateTime date, DateTime today) =>
    date.year == today.year
    ? DateFormat('M월 d일').format(date)
    : DateFormat('y년 M월 d일').format(date);

/// Joins non-null parts with " · " (context lines).
String joinWithDots(Iterable<String?> parts) => parts.nonNulls.join(' · ');
