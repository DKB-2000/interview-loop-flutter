// Date encodings for request bodies. The backend uses `LocalDate` and
// `LocalDateTime` without a time zone, so `DateTime.toIso8601String()`
// (which adds milliseconds, and `Z` for UTC values) is not used.

/// `LocalDate`: "2026-12-31".
String formatApiDate(DateTime date) =>
    '${_pad(date.year, 4)}-${_pad(date.month)}-${_pad(date.day)}';

/// `LocalDateTime`: "2026-12-20T14:00:00" (local wall-clock time).
String formatApiDateTime(DateTime dateTime) =>
    '${formatApiDate(dateTime)}T${_pad(dateTime.hour)}:'
    '${_pad(dateTime.minute)}:${_pad(dateTime.second)}';

String _pad(int value, [int width = 2]) => '$value'.padLeft(width, '0');
