import 'package:flutter_riverpod/legacy.dart';

import '../../services/storage_service.dart';
import 'agenda_model.dart';

class AgendaNotifier extends StateNotifier<Map<String, String>> {
  AgendaNotifier() : super(_load());

  AgendaNotifier.seeded(super.initial);

  static Map<String, String> _load() =>
      Map<String, String>.from(StorageService.agendas.toMap());

  String? textFor(DateTime date) => state[AgendaEntry.keyFor(date)];

  void save(DateTime date, String raw) {
    final key = AgendaEntry.keyFor(date);
    final text = AgendaEntry.normalize(raw);
    if (text.isEmpty) {
      StorageService.agendas.delete(key);
      state = {...state}..remove(key);
    } else {
      StorageService.agendas.put(key, text);
      state = {...state, key: text};
    }
  }

  void delete(DateTime date) {
    final key = AgendaEntry.keyFor(date);
    StorageService.agendas.delete(key);
    state = {...state}..remove(key);
  }
}

final agendaProvider =
    StateNotifierProvider<AgendaNotifier, Map<String, String>>(
  (ref) => AgendaNotifier(),
);