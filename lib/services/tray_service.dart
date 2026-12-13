import 'dart:io';

import 'package:tray_manager/tray_manager.dart';

import 'alarm_scheduler_service.dart';
import 'audio_service.dart';
import 'window_service.dart';

class TrayService with TrayListener {
  TrayService._();

  static final TrayService instance = TrayService._();

  static Future<void> init() async {
    final iconPath = Platform.isWindows
        ? 'assets/icon/tray-icon.ico'
        : 'assets/icon/icon-menu-3.png';
    await trayManager.setIcon(iconPath);
    await trayManager.setToolTip('app-columbina');
    await trayManager.setContextMenu(
      Menu(
        items: [
          MenuItem(key: 'show', label: 'Show'),
          MenuItem.separator(),
          MenuItem(key: 'exit', label: 'Exit'),
        ],
      ),
    );
    trayManager.addListener(instance);
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        WindowService.show();
      case 'exit':
        _exit();
    }
  }

  static Future<void> _exit() async {
    AlarmSchedulerService.instance.dispose();
    await AudioService.dispose();
    await trayManager.destroy();
    await WindowService.exitApp();
  }
}