import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

class WindowService with WindowListener {
  WindowService._();

  static final WindowService instance = WindowService._();

  static bool _exiting = false;

  static Future<void> init() async {
    await windowManager.ensureInitialized();
    const options = WindowOptions(
      size: Size(1280, 800),
      minimumSize: Size(960, 600),
      center: true,
      title: 'app-columbina',
    );
    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setPreventClose(true);
      await windowManager.show();
      await windowManager.focus();
    });
    windowManager.addListener(instance);
  }

  static Future<void> hideOnClose() => windowManager.hide();

  static Future<void> show() async {
    await windowManager.show();
    await windowManager.focus();
  }

  static Future<void> exitApp() async {
    _exiting = true;
    await windowManager.setPreventClose(false);
    await windowManager.destroy();
  }

  @override
  void onWindowClose() {
    if (_exiting) return;
    hideOnClose();
  }
}