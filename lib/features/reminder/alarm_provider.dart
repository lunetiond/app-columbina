import 'package:flutter_riverpod/legacy.dart';

import '../../services/storage_service.dart';
import 'alarm_model.dart';

class AlarmNotifier extends StateNotifier<List<Alarm>> {
  AlarmNotifier() : super(_load());

  static List<Alarm> _load() => StorageService.alarms.values
      .map((map) => Alarm.fromMap(map))
      // Legacy alarms stored without any weekday can never ring. They stay
      // visible in the list, normalized to inactive when loaded.
      .map((alarm) => alarm.days.isEmpty ? alarm.copyWith(enabled: false) : alarm)
      .toList();

  /// Builds a brand-new alarm draft. Nothing is written to hive and the saved
  /// list is untouched until the draft is explicitly saved.
  Alarm create() {
    final now = DateTime.now();
    return Alarm(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      hour: now.hour,
      minute: now.minute,
    );
  }

  /// Persists [alarm] into hive and the saved list. New alarms are appended;
  /// existing alarms are replaced in place.
  void save(Alarm alarm, {required bool isNew}) {
    StorageService.alarms.put(alarm.id, alarm.toMap());
    state = isNew
        ? [...state, alarm]
        : [
            for (final item in state)
              if (item.id == alarm.id) alarm else item,
          ];
  }

  void update(Alarm alarm) {
    StorageService.alarms.put(alarm.id, alarm.toMap());
    state = [
      for (final item in state)
        if (item.id == alarm.id) alarm else item,
    ];
  }

  void delete(String id) {
    StorageService.alarms.delete(id);
    state = state.where((alarm) => alarm.id != id).toList();
  }

  void toggle(String id) {
    state = [
      for (final alarm in state)
        if (alarm.id == id) _persist(alarm.copyWith(enabled: !alarm.enabled))
        else alarm,
    ];
  }

  Alarm _persist(Alarm alarm) {
    StorageService.alarms.put(alarm.id, alarm.toMap());
    return alarm;
  }
}

/// Holds the alarm currently being edited. The settings page and the time
/// wheel only ever mutate this draft; the saved list (and hive) changes
/// exclusively through an explicit save.
class AlarmDraftNotifier extends StateNotifier<Alarm?> {
  AlarmDraftNotifier() : super(null);

  bool isNew = true;

  Alarm startNew() {
    final now = DateTime.now();
    isNew = true;
    state = Alarm(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      hour: now.hour,
      minute: now.minute,
    );
    return state!;
  }

  void startFrom(Alarm alarm) {
    isNew = false;
    state = alarm.copyWith(days: [...alarm.days]);
  }

  void updateDraft(Alarm alarm) {
    if (state != null && state!.id == alarm.id) {
      state = alarm;
    }
  }

  void discard() {
    state = null;
  }
}

final alarmProvider = StateNotifierProvider<AlarmNotifier, List<Alarm>>(
  (ref) => AlarmNotifier(),
);

final alarmDraftProvider =
    StateNotifierProvider<AlarmDraftNotifier, Alarm?>(
  (ref) => AlarmDraftNotifier(),
);

final alarmEditingProvider = StateProvider<String?>((ref) => null);

/// The alarm currently ringing (for the in-app ringing banner with
/// Snooze/Close actions). Set by the scheduler through its onRing callback.
final alarmRingingProvider = StateProvider<Alarm?>((ref) => null);
