import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/pressable.dart';
import '../agenda_model.dart';
import '../agenda_provider.dart';

class MonthGrid extends ConsumerWidget {
  const MonthGrid({super.key, required this.month, required this.onTapDate});

  final DateTime month;
  final ValueChanged<DateTime> onTapDate;

  static const double width = 1300;
  static const double height = 574;
  static const double circleSize = 115;

  static int offsetFor(DateTime month) =>
      DateTime(month.year, month.month, 1).weekday % 7;

  static int daysInMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 0).day;

  static int rowCountFor(DateTime month) =>
      ((offsetFor(month) + daysInMonth(month)) / 7).ceil();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agendas = ref.watch(agendaProvider);
    final today = DateTime.now();
    final offset = offsetFor(month);
    final days = daysInMonth(month);
    const pitchX = width / 7;
    final pitchY = height / rowCountFor(month);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          for (var day = 1; day <= days; day++)
            _cell(day, offset, pitchX, pitchY, agendas, today),
        ],
      ),
    );
  }

  Widget _cell(
    int day,
    int offset,
    double pitchX,
    double pitchY,
    Map<String, String> agendas,
    DateTime today,
  ) {
    final index = offset + day - 1;
    final date = DateTime(month.year, month.month, day);
    final hasAgenda = agendas.containsKey(AgendaEntry.keyFor(date));
    final isToday = date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
    return Positioned(
      left: (index % 7) * pitchX,
      top: (index ~/ 7) * pitchY,
      width: pitchX,
      height: pitchY,
      child: Pressable(
        behavior: HitTestBehavior.opaque,
        hoverScale: 1.06,
        onTap: () => onTapDate(date),
        child: Center(
          child: TweenAnimationBuilder<double>(
            key: ValueKey('agenda-$day-$hasAgenda'),
            tween: Tween(begin: hasAgenda ? 0 : 1, end: 1),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutBack,
            builder: (context, t, _) {
              return Transform.scale(
                scale: 0.7 + 0.3 * t,
                child: Container(
                  width: circleSize,
                  height: circleSize,
                  decoration: hasAgenda
                      ? AppStyles.agendaCircle
                      : isToday
                          ? AppStyles.todayCircle
                          : null,
                  alignment: Alignment.center,
                  child: Text('$day', style: AppTextStyles.dateNumber),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}