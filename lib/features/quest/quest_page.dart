import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/dashed_divider.dart';
import '../../core/widgets/pixel_button.dart';
import '../../core/widgets/pixel_card.dart';
import '../../core/widgets/pixel_scrollbar.dart';
import 'quest_provider.dart';
import 'widgets/quest_input.dart';
import 'widgets/quest_row.dart';
import 'widgets/sleeping_character.dart';

class QuestPage extends ConsumerStatefulWidget {
  const QuestPage({super.key});

  @override
  ConsumerState<QuestPage> createState() => _QuestPageState();
}

class _QuestPageState extends ConsumerState<QuestPage> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Set<String> _exitingIds = {};

  static const double _listLeft = 557;
  static const double _listTop = 420;
  static const double _listWidth = 835;
  static const double _listHeight = 500;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _submit(String text) {
    ref.read(questProvider.notifier).add(text);
    _inputController.clear();
  }

  void _deleteAnimated(String id) {
    if (_exitingIds.contains(id)) return;
    setState(() => _exitingIds.add(id));
    Future.delayed(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      ref.read(questProvider.notifier).delete(id);
      setState(() => _exitingIds.remove(id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final quests = ref.watch(questProvider);
    return Stack(
      children: [
        Positioned(
          left: 202,
          top: 117,
          child: PixelCard(
            width: 1515,
            height: 965,
            child: Stack(
              children: [
                const Positioned(
                  left: 487,
                  top: 55,
                  child: Text('Daily Quest', style: AppTextStyles.pageTitle),
                ),
                const Positioned(
                  left: 162,
                  top: 150,
                  child: DashedDivider(dashCount: 24),
                ),
                Positioned(
                  left: _listLeft,
                  top: 244,
                  child: QuestInput(
                    controller: _inputController,
                    onSubmitted: _submit,
                  ),
                ),
                Positioned(
                  left: 1224,
                  top: 232,
                  child: PixelButton.add(
                    onPressed: () => _submit(_inputController.text),
                  ),
                ),
                const Positioned(
                  left: 67.84,
                  top: 408.68,
                  child: SleepingCharacter(),
                ),
                Positioned(
                  left: _listLeft,
                  top: _listTop,
                  width: _listWidth,
                  height: _listHeight,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.zero,
                    itemCount: quests.length,
                    itemBuilder: (context, index) {
                      final quest = quests[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: QuestRow(
                          quest: quest,
                          index: index,
                          exiting: _exitingIds.contains(quest.id),
                          onDone: () =>
                              ref.read(questProvider.notifier).toggleDone(quest.id),
                          onDelete: () => _deleteAnimated(quest.id),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  left: 1418,
                  top: 410,
                  child: PixelScrollbar(
                    controller: _scrollController,
                    height: 510,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}