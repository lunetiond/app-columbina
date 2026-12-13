import 'package:flutter/foundation.dart';
import 'package:local_notifier/local_notifier.dart';

abstract final class NotificationService {
  static Future<void> init() async {
    try {
      await localNotifier.setup(appName: 'app-columbina');
    } catch (error) {
      debugPrint('NotificationService.init failed: $error');
    }
  }

  static Future<void> showReminder() async {
    try {
      await localNotifier.notify(
        LocalNotification(
          title: 'Reminder',
          body: 'Reminder finished, countdown complete',
        ),
      );
    } catch (error) {
      debugPrint('NotificationService.showReminder failed: $error');
    }
  }

  static Future<void> showAlarm(
    int hour,
    int minute, {
    VoidCallback? onSnooze,
    VoidCallback? onClose,
  }) async {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    try {
      final notification = LocalNotification(
        title: 'Alarm',
        body: 'Alarm $h:$m is ringing',
        actions: [
          LocalNotificationAction(text: 'Snooze'),
          LocalNotificationAction(text: 'Close'),
        ],
      );
      notification.onClickAction = (index) {
        if (index == 0) {
          onSnooze?.call();
        } else if (index == 1) {
          onClose?.call();
        }
        notification.close();
      };
      await localNotifier.notify(notification);
    } catch (error) {
      debugPrint('NotificationService.showAlarm failed: $error');
    }
  }
}