import 'dart:async';

import 'package:flutter/foundation.dart';

import '../features/reminder/alarm_model.dart';
import 'audio_service.dart';
import 'notification_service.dart';

class AlarmSchedulerService {
  AlarmSchedulerService._();

  static final AlarmSchedulerService instance = AlarmSchedulerService._();

  Timer? _timer;
  List<Alarm> Function()? _readAlarms;
  void Function(Alarm)? _updateAlarm;
  void Function(Alarm)? _onRing;
  DateTime Function()? _now;

  final Map<String, String> _firedKeys = {};

  final Map<String, List<DateTime>> _snoozes = {};
  final Map<String, int> _snoozeUsed = {};

  void start({
    required List<Alarm> Function() readAlarms,
    required void Function(Alarm) updateAlarm,
    DateTime Function()? now,
    void Function(Alarm)? onRing,
  }) {
    configure(
      readAlarms: readAlarms,
      updateAlarm: updateAlarm,
      now: now,
      onRing: onRing,
    );
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => checkNow());
  }

  @visibleForTesting
  void configure({
    required List<Alarm> Function() readAlarms,
    required void Function(Alarm) updateAlarm,
    DateTime Function()? now,
    void Function(Alarm)? onRing,
  }) {
    _readAlarms = readAlarms;
    _updateAlarm = updateAlarm;
    _now = now;
    _onRing = onRing;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _snoozes.clear();
    _snoozeUsed.clear();
    _firedKeys.clear();
  }

  @visibleForTesting
  int get snoozeCount =>
      _snoozes.values.fold(0, (total, times) => total + times.length);

  @visibleForTesting
  void checkNow() => _tick();

  void _tick() {
    final now = _now?.call() ?? DateTime.now();
    final alarms = _readAlarms?.call() ?? const [];
    for (final alarm in alarms) {
      _checkSnoozes(alarm, now);
      if (!alarm.enabled) continue;
      final dayIndex = now.weekday % 7;
      // An alarm only ever rings on a selected weekday. Alarms without any
      // day (including legacy ones) never match.
      final dayMatch = alarm.days.contains(dayIndex);
      if (alarm.hour != now.hour || alarm.minute != now.minute || !dayMatch) {
        continue;
      }
      final key = '${now.year}-${now.month}-${now.day} ${now.hour}:${now.minute}';
      if (_firedKeys[alarm.id] == key) continue;
      _firedKeys[alarm.id] = key;
      _fire(alarm, now);
    }
  }

  void _ring(Alarm alarm) {
    if (alarm.soundOn) AudioService.playAlarm();
    NotificationService.showAlarm(
      alarm.hour,
      alarm.minute,
      onSnooze: () => snoozeAlarm(alarm),
      onClose: () => closeAlarm(alarm.id),
    );
    _onRing?.call(alarm);
  }

  void _fire(Alarm alarm, DateTime now) {
    _ring(alarm);
    _snoozeUsed[alarm.id] = 0;
    if (alarm.snoozeOn) {
      _snoozes[alarm.id] = [
        for (int i = 1; i <= alarm.snoozeCount; i++)
          now.add(Duration(minutes: alarm.snoozeMinutes * i)),
      ];
    }
  }

  /// Snooze button action (in-app banner and system notification): stops the
  /// sound and schedules the next ring after the configured delay, up to the
  /// configured number of repetitions. Returns false once the limit is hit.
  bool snoozeAlarm(Alarm alarm, {DateTime? at}) {
    AudioService.stopAlarm();
    final used = _snoozeUsed[alarm.id] ?? 0;
    if (used >= alarm.snoozeCount) return false;
    final base = at ?? _now?.call() ?? DateTime.now();
    _snoozes[alarm.id] = [
      base.add(Duration(minutes: alarm.snoozeMinutes)),
    ];
    // The used counter advances when the snoozed alarm actually rings again.
    return true;
  }

  /// Close button action (in-app banner and system notification): stops the
  /// sound and cancels every pending snooze for this alarm.
  void closeAlarm(String id) {
    _snoozes.remove(id);
    _snoozeUsed.remove(id);
    AudioService.stopAlarm();
  }

  void _checkSnoozes(Alarm alarm, DateTime now) {
    final due = _snoozes[alarm.id];
    if (due == null || due.isEmpty) return;
    final remaining = <DateTime>[];
    for (final time in due) {
      final reached = time.isBefore(now) ||
          (time.hour == now.hour && time.minute == now.minute);
      if (reached) {
        _snoozeUsed[alarm.id] = (_snoozeUsed[alarm.id] ?? 0) + 1;
        _ring(alarm);
      } else {
        remaining.add(time);
      }
    }
    if (remaining.isEmpty) {
      _snoozes.remove(alarm.id);
    } else {
      _snoozes[alarm.id] = remaining;
    }
  }
}