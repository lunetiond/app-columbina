import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/reminder/alarm_provider.dart';
import 'services/alarm_scheduler_service.dart';
import 'services/audio_service.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'services/tray_service.dart';
import 'services/window_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  await WindowService.init();
  await NotificationService.init();
  await TrayService.init();
  await AudioService.warmUp();

  final container = ProviderContainer();
  AlarmSchedulerService.instance.start(
    readAlarms: () => container.read(alarmProvider),
    updateAlarm: (alarm) =>
        container.read(alarmProvider.notifier).update(alarm),
    onRing: (alarm) =>
        container.read(alarmRingingProvider.notifier).state = alarm,
  );

  runApp(UncontrolledProviderScope(container: container, child: const App()));
}