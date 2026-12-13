import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/dashed_divider.dart';
import '../../../core/widgets/pressable.dart';
import '../../../state/navigation_provider.dart';
import '../alarm_provider.dart';
import '../clock_provider.dart';
import 'alarm_row.dart';

class AlarmCard extends ConsumerWidget {
  const AlarmCard({super.key});

  void _openSettings(WidgetRef ref, String alarmId) {
    final alarm = ref
        .read(alarmProvider)
        .where((a) => a.id == alarmId)
        .firstOrNull;
    if (alarm == null) return;
    ref.read(alarmDraftProvider.notifier).startFrom(alarm);
    ref.read(navigationProvider.notifier).push(SubPage.alarmSettings);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(alarmProvider);
    final now = ref.watch(clockProvider).value ?? DateTime.now();
    return Stack(
      children: [
        const Positioned(
          left: 236,
          top: 52,
          child: Text('Alarm', style: AppTextStyles.pageTitle),
        ),
        const Positioned(
          left: 68,
          top: 133,
          child: DashedDivider(),
        ),
        Positioned(
          left: 58,
          top: 206,
          width: 596,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: const [
              Text('Today', style: AppTextStyles.today),
              SizedBox(width: 18),
              Text('>_<', style: AppTextStyles.faceGlyph),
            ],
          ),
        ),
        Positioned(
          left: 58,
          top: 322,
          child: Text(
            TimeFormat.dayTime(now),
            style: AppTextStyles.dayTime,
          ),
        ),
        Positioned(
          right: 58,
          top: 330,
          child: Pressable(
            onTap: () {
              ref.read(alarmDraftProvider.notifier).startNew();
              ref
                  .read(navigationProvider.notifier)
                  .push(SubPage.alarmSettings);
            },
            child: const SizedBox(
              width: 60,
              height: 60,
              child: Center(
                child: Text('+', style: AppTextStyles.plusGlyph),
              ),
            ),
          ),
        ),
        Positioned(
          left: 58,
          top: 420,
          width: 596,
          height: 410,
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: alarms.length,
            itemBuilder: (context, index) {
              final alarm = alarms[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 26),
                child: _AlarmRowEntrance(
                  index: index,
                  child: AlarmRow(
                    alarm: alarm,
                    onTap: () => _openSettings(ref, alarm.id),
                    onToggle: (_) =>
                        ref.read(alarmProvider.notifier).toggle(alarm.id),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AlarmRowEntrance extends StatelessWidget {
  const _AlarmRowEntrance({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const step = 220;
    const delay = 55;
    final total = step + index * delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, t, child) {
        final local = ((t * total - index * delay) / step).clamp(0.0, 1.0);
        return Opacity(
          opacity: local,
          child: Transform.translate(
            offset: Offset(0, (1 - local) * 18),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
