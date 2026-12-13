import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/pixel_card.dart';
import 'alarm_provider.dart';
import 'widgets/time_wheel.dart';

class TimeWheelPage extends ConsumerWidget {
  const TimeWheelPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(alarmDraftProvider);
    if (draft == null) return const SizedBox.expand();

    final notifier = ref.read(alarmDraftProvider.notifier);
    return Stack(
      children: [
        Positioned(
          left: 604,
          top: 175,
          child: PixelCard(
            width: 712,
            height: 850,
            child: Stack(
              children: [
                Positioned(
                  left: 106,
                  top: 75,
                  child: TimeWheel(
                    itemCount: 24,
                    initialValue: draft.hour,
                    onChanged: (hour) =>
                        notifier.updateDraft(draft.copyWith(hour: hour)),
                  ),
                ),
                Positioned(
                  left: 366,
                  top: 75,
                  child: TimeWheel(
                    itemCount: 60,
                    initialValue: draft.minute,
                    onChanged: (minute) =>
                        notifier.updateDraft(draft.copyWith(minute: minute)),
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
