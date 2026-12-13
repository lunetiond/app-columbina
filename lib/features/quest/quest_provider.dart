import 'package:flutter_riverpod/legacy.dart';

import '../../services/storage_service.dart';
import 'quest_model.dart';

class QuestNotifier extends StateNotifier<List<Quest>> {
  QuestNotifier() : super(_load());

  static List<Quest> _load() {
    final list = StorageService.quests.values
        .map((map) => Quest.fromMap(map))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void add(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final quest = Quest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: trimmed.length > 22 ? trimmed.substring(0, 22) : trimmed,
      isDone: false,
      createdAt: DateTime.now(),
    );
    StorageService.quests.put(quest.id, quest.toMap());
    state = [quest, ...state];
  }

  void toggleDone(String id) {
    state = [
      for (final quest in state)
        if (quest.id == id) _persist(quest.copyWith(isDone: !quest.isDone))
        else quest,
    ];
  }

  void delete(String id) {
    StorageService.quests.delete(id);
    state = state.where((quest) => quest.id != id).toList();
  }

  Quest _persist(Quest quest) {
    StorageService.quests.put(quest.id, quest.toMap());
    return quest;
  }
}

final questProvider = StateNotifierProvider<QuestNotifier, List<Quest>>(
  (ref) => QuestNotifier(),
);