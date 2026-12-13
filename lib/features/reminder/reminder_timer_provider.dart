import 'dart:async';

import 'package:flutter_riverpod/legacy.dart';

import '../../services/audio_service.dart';
import '../../services/notification_service.dart';

enum ReminderStatus { idle, running, paused }

class ReminderTimerState {
  const ReminderTimerState({
    this.durationDetik = 0,
    this.remainingDetik = 0,
    this.status = ReminderStatus.idle,
  });

  final int durationDetik;
  final int remainingDetik;
  final ReminderStatus status;

  ReminderTimerState copyWith({
    int? durationDetik,
    int? remainingDetik,
    ReminderStatus? status,
  }) =>
      ReminderTimerState(
        durationDetik: durationDetik ?? this.durationDetik,
        remainingDetik: remainingDetik ?? this.remainingDetik,
        status: status ?? this.status,
      );
}

class ReminderTimerNotifier extends StateNotifier<ReminderTimerState> {
  ReminderTimerNotifier() : super(const ReminderTimerState());

  Timer? _ticker;

  void preset(int minutes) => _setDuration(minutes * 60);

  void setManual(int minutes) {
    if (minutes < 1 || minutes > 1440) return;
    _setDuration(minutes * 60);
  }

  void _setDuration(int seconds) {
    _ticker?.cancel();
    _ticker = null;
    state = ReminderTimerState(
      durationDetik: seconds,
      remainingDetik: seconds,
    );
  }

  void start() {
    if (state.remainingDetik <= 0 ||
        state.status == ReminderStatus.running) {
      return;
    }
    state = state.copyWith(status: ReminderStatus.running);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void pause() {
    if (state.status != ReminderStatus.running) return;
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(status: ReminderStatus.paused);
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    state = state.copyWith(
      remainingDetik: state.durationDetik,
      status: ReminderStatus.idle,
    );
  }

  void _tick() {
    final remaining = state.remainingDetik - 1;
    if (remaining <= 0) {
      _ticker?.cancel();
      _ticker = null;
      state = state.copyWith(
        remainingDetik: 0,
        status: ReminderStatus.idle,
      );
      AudioService.playAlarm();
      NotificationService.showReminder();
    } else {
      state = state.copyWith(remainingDetik: remaining);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final reminderTimerProvider =
    StateNotifierProvider<ReminderTimerNotifier, ReminderTimerState>(
  (ref) => ReminderTimerNotifier(),
);