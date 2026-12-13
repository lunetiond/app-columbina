import 'package:flutter_riverpod/legacy.dart';

class CalendarState {
  const CalendarState({required this.month, this.pickerOpen = false});

  final DateTime month;
  final bool pickerOpen;

  CalendarState copyWith({DateTime? month, bool? pickerOpen}) => CalendarState(
        month: month ?? this.month,
        pickerOpen: pickerOpen ?? this.pickerOpen,
      );
}

class CalendarNotifier extends StateNotifier<CalendarState> {
  CalendarNotifier()
      : super(CalendarState(month: _firstOfMonth(DateTime.now())));

  static const int minYear = 1970;
  static const int maxYear = 2100;

  static DateTime _firstOfMonth(DateTime date) =>
      DateTime(date.year, date.month);

  void selectMonth(int year, int month) => state = state.copyWith(
        month: DateTime(year, month),
        pickerOpen: false,
      );

  void shiftYear(int delta) {
    final year = (state.month.year + delta).clamp(minYear, maxYear);
    state = state.copyWith(month: DateTime(year, state.month.month));
  }

  void openPicker() => state = state.copyWith(pickerOpen: true);

  void closePicker() => state = state.copyWith(pickerOpen: false);
}

final calendarProvider =
    StateNotifierProvider<CalendarNotifier, CalendarState>(
  (ref) => CalendarNotifier(),
);

final scheduleFocusProvider = StateProvider<DateTime?>((ref) => null);