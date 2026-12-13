import 'package:hive_flutter/hive_flutter.dart';

abstract final class StorageService {
  static const String questsName = 'quests';
  static const String alarmsName = 'alarms';
  static const String agendasName = 'agendas';
  static const String settingsName = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox<Map>(questsName),
      Hive.openBox<Map>(alarmsName),
      Hive.openBox<String>(agendasName),
      Hive.openBox<dynamic>(settingsName),
    ]);
  }

  static Box<Map> get quests => Hive.box<Map>(questsName);
  static Box<Map> get alarms => Hive.box<Map>(alarmsName);
  static Box<String> get agendas => Hive.box<String>(agendasName);
  static Box<dynamic> get settings => Hive.box<dynamic>(settingsName);
}