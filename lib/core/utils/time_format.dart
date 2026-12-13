abstract final class TimeFormat {
  static const List<String> _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _monthShortNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String _pad(int n) => n.toString().padLeft(2, '0');

  static String timer(int totalSeconds) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    if (totalSeconds >= 3600) {
      return '${_pad(h)}:${_pad(m)}:${_pad(s)}';
    }
    return '${_pad(m)}:${_pad(s)}';
  }

  static String hhmm(int hour, int minute) => '${_pad(hour)}:${_pad(minute)}';

  static String dayName(DateTime date) => _dayNames[date.weekday - 1];

  static String monthName(int month) => _monthNames[month - 1];

  static String monthShortName(int month) => _monthShortNames[month - 1];

  static int dayIndex(DateTime date) => date.weekday % 7;

  static String dayTime(DateTime date) =>
      '${dayName(date)} | ${_pad(date.hour)}:${_pad(date.minute)}';
}