import 'package:flutter_test/flutter_test.dart';

import 'package:app_columbina/core/utils/time_format.dart';
import 'package:app_columbina/features/reminder/alarm_model.dart';
import 'package:app_columbina/features/reminder/alarm_provider.dart';
import 'package:app_columbina/features/reminder/reminder_timer_provider.dart';
import 'package:app_columbina/services/alarm_scheduler_service.dart';

void main() {
  group('TimeFormat', () {
    test('timer mm:ss dan hh:mm:ss di batas 60 menit', () {
      expect(TimeFormat.timer(0), '00:00');
      expect(TimeFormat.timer(59), '00:59');
      expect(TimeFormat.timer(1500), '25:00');
      expect(TimeFormat.timer(3599), '59:59');
      expect(TimeFormat.timer(3600), '01:00:00');
      expect(TimeFormat.timer(5400), '01:30:00');
      expect(TimeFormat.timer(86400), '24:00:00');
    });

    test('hhmm selalu dua digit', () {
      expect(TimeFormat.hhmm(7, 1), '07:01');
      expect(TimeFormat.hhmm(23, 59), '23:59');
    });

    test('nama hari inggris + hari | jam real-time', () {
      final saturday = DateTime(2026, 11, 14, 15, 0);
      expect(TimeFormat.dayName(saturday), 'Saturday');
      expect(TimeFormat.dayTime(saturday), 'Saturday | 15:00');
      expect(TimeFormat.dayIndex(saturday), 6);
      final sunday = DateTime(2026, 11, 15, 0, 5);
      expect(TimeFormat.dayIndex(sunday), 0);
      expect(TimeFormat.dayName(sunday), 'Sunday');
    });
  });

  group('ReminderTimerNotifier', () {
    test('awal idle 00:00', () {
      final notifier = ReminderTimerNotifier();
      addTearDown(notifier.dispose);
      expect(notifier.state.durationDetik, 0);
      expect(notifier.state.remainingDetik, 0);
      expect(notifier.state.status, ReminderStatus.idle);
    });

    test('preset menyetel durasi tanpa auto start', () {
      final notifier = ReminderTimerNotifier();
      addTearDown(notifier.dispose);
      notifier.preset(25);
      expect(notifier.state.durationDetik, 1500);
      expect(notifier.state.remainingDetik, 1500);
      expect(notifier.state.status, ReminderStatus.idle);
    });

    test('start diabaikan bila remaining 0', () {
      final notifier = ReminderTimerNotifier();
      addTearDown(notifier.dispose);
      notifier.start();
      expect(notifier.state.status, ReminderStatus.idle);
    });

    test('start / pause menyimpan remaining', () {
      final notifier = ReminderTimerNotifier();
      addTearDown(notifier.dispose);
      notifier.preset(5);
      notifier.start();
      expect(notifier.state.status, ReminderStatus.running);
      notifier.pause();
      expect(notifier.state.status, ReminderStatus.paused);
      expect(notifier.state.remainingDetik, 300);
    });

    test('reset mengembalikan remaining = duration', () {
      final notifier = ReminderTimerNotifier();
      addTearDown(notifier.dispose);
      notifier.preset(15);
      notifier.start();
      notifier.reset();
      expect(notifier.state.remainingDetik, 900);
      expect(notifier.state.status, ReminderStatus.idle);
    });

    test('input manual dibatasi 1-1440 menit', () {
      final notifier = ReminderTimerNotifier();
      addTearDown(notifier.dispose);
      notifier.setManual(0);
      expect(notifier.state.durationDetik, 0);
      notifier.setManual(1441);
      expect(notifier.state.durationDetik, 0);
      notifier.setManual(1440);
      expect(notifier.state.durationDetik, 86400);
      notifier.setManual(1);
      expect(notifier.state.durationDetik, 60);
    });
  });

  group('AlarmDraftNotifier', () {
    test('draft baru belum tersimpan dan berubah hanya pada draft', () {
      final draft = AlarmDraftNotifier();
      addTearDown(draft.dispose);
      final created = draft.startNew();
      expect(draft.state, isNotNull);
      expect(draft.isNew, isTrue);
      expect(created.days, isEmpty);
      expect(created.isSavable, isFalse);
      draft.updateDraft(created.copyWith(days: [1]));
      expect(draft.state!.days, [1]);
      expect(draft.state!.isSavable, isTrue);
      draft.discard();
      expect(draft.state, isNull);
    });

    test('draft dari alarm lama bukan alarm tersimpan', () {
      final draft = AlarmDraftNotifier();
      addTearDown(draft.dispose);
      const existing = Alarm(
        id: 'keep',
        hour: 8,
        minute: 15,
        days: [2],
        enabled: false,
      );
      draft.startFrom(existing);
      expect(draft.isNew, isFalse);
      draft.updateDraft(existing.copyWith(hour: 9));
      expect(draft.state!.hour, 9);
      expect(draft.state!.enabled, isFalse);
    });

    test('alarm tanpa hari ditolak sebagai savable', () {
      const alarm = Alarm(id: 'x', hour: 7, minute: 0);
      expect(alarm.isSavable, isFalse);
      expect(alarm.copyWith(days: [0]).isSavable, isTrue);
    });
  });

  group('Alarm model', () {
    test('roundtrip map', () {
      const alarm = Alarm(
        id: 'x',
        hour: 7,
        minute: 5,
        days: [1, 3],
        enabled: false,
        soundOn: false,
        snoozeOn: true,
      );
      final copy = Alarm.fromMap(alarm.toMap());
      expect(copy.id, 'x');
      expect(copy.hour, 7);
      expect(copy.minute, 5);
      expect(copy.days, [1, 3]);
      expect(copy.enabled, false);
      expect(copy.soundOn, false);
      expect(copy.snoozeOn, true);
    });
  });

  group('AlarmSchedulerService', () {
    late AlarmSchedulerService scheduler;
    late DateTime now;
    late List<Alarm> alarms;
    late List<Alarm> updated;

    setUp(() {
      scheduler = AlarmSchedulerService.instance;
      scheduler.dispose();
      now = DateTime(2026, 11, 14, 7, 0, 5);
      alarms = [];
      updated = [];
      scheduler.configure(
        readAlarms: () => alarms,
        updateAlarm: updated.add,
        now: () => now,
      );
    });

    tearDown(() {
      scheduler.dispose();
    });

    test('alarm tanpa hari tidak pernah berbunyi', () {
      alarms = [
        const Alarm(id: 'a', hour: 7, minute: 0, soundOn: false),
      ];
      scheduler.checkNow();
      expect(updated, isEmpty);
      expect(scheduler.snoozeCount, 0);
      scheduler.checkNow();
      expect(updated, isEmpty);
    });

    test('alarm berhari cocok tidak auto off', () {
      alarms = [
        const Alarm(
          id: 'b',
          hour: 7,
          minute: 0,
          days: [6],
          soundOn: false,
        ),
      ];
      scheduler.checkNow();
      expect(updated, isEmpty);
    });

    test('hari tidak cocok tidak berbunyi', () {
      alarms = [
        const Alarm(
          id: 'c',
          hour: 7,
          minute: 0,
          days: [1],
          soundOn: false,
        ),
      ];
      scheduler.checkNow();
      expect(updated, isEmpty);
    });

    test('jam tidak cocok tidak berbunyi', () {
      alarms = [
        const Alarm(id: 'd', hour: 8, minute: 0, soundOn: false),
      ];
      scheduler.checkNow();
      expect(updated, isEmpty);
    });

    test('alarm disabled tidak berbunyi', () {
      alarms = [
        const Alarm(
          id: 'e',
          hour: 7,
          minute: 0,
          enabled: false,
          soundOn: false,
        ),
      ];
      scheduler.checkNow();
      expect(updated, isEmpty);
    });

    test('snooze menjadwalkan +10 dan +20 menit maks 2', () {
      alarms = [
        const Alarm(
          id: 'f',
          hour: 7,
          minute: 0,
          days: [6],
          soundOn: false,
          snoozeOn: true,
        ),
      ];
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 2);
      now = DateTime(2026, 11, 14, 7, 10, 2);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 1);
      now = DateTime(2026, 11, 14, 7, 20, 3);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 0);
    });

    test('snooze custom 5 menitx3 terjadwal lalu habis', () {
      alarms = [
        const Alarm(
          id: 's',
          hour: 7,
          minute: 0,
          days: [6],
          soundOn: false,
          snoozeOn: true,
          snoozeMinutes: 5,
          snoozeCount: 3,
        ),
      ];
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 3);
      now = DateTime(2026, 11, 14, 7, 5, 2);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 2);
      now = DateTime(2026, 11, 14, 7, 10, 2);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 1);
      now = DateTime(2026, 11, 14, 7, 15, 2);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 0);
    });

    test('tombol snooze manual tunduk pada batas repetitions', () {
      const alarm = Alarm(
        id: 'm',
        hour: 7,
        minute: 0,
        days: [6],
        soundOn: false,
        snoozeOn: true,
        snoozeMinutes: 15,
        snoozeCount: 1,
      );
      alarms = [alarm];
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 1);
      expect(scheduler.snoozeAlarm(alarm, at: now), isTrue);
      expect(scheduler.snoozeCount, 1);
      now = DateTime(2026, 11, 14, 7, 15, 2);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 0);
      // repetitions sudah habis: snooze manual berikutnya ditolak
      expect(scheduler.snoozeAlarm(alarm, at: now), isFalse);
    });

    test('tombol close membatalkan snooze tertunda', () {
      const alarm = Alarm(
        id: 'c',
        hour: 7,
        minute: 0,
        days: [6],
        soundOn: false,
        snoozeOn: true,
        snoozeMinutes: 10,
        snoozeCount: 2,
      );
      alarms = [alarm];
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 2);
      scheduler.closeAlarm('c');
      expect(scheduler.snoozeCount, 0);
      now = DateTime(2026, 11, 14, 7, 10, 2);
      scheduler.checkNow();
      expect(scheduler.snoozeCount, 0);
    });

    test('hari sesuai dengan snooze tetap terjadwal', () {
      alarms = [
        const Alarm(
          id: 'g',
          hour: 7,
          minute: 0,
          days: [6],
          soundOn: false,
          snoozeOn: true,
        ),
      ];
      scheduler.checkNow();
      expect(updated, isEmpty);
      expect(scheduler.snoozeCount, 2);
    });
  });
}