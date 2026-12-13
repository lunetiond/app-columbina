import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/pixel_button.dart';
import '../../../core/widgets/pixel_card.dart';
import '../../../core/widgets/pressable.dart';
import '../calendar_provider.dart';

class MonthYearPicker extends ConsumerWidget {
  const MonthYearPicker({super.key});

  static const double cardWidth = 700;
  static const double cardHeight = 520;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    final notifier = ref.read(calendarProvider.notifier);
    return Positioned.fill(
      child: GestureDetector(
        onTap: notifier.closePicker,
        child: ColoredBox(
          color: AppColors.overlayPicker,
          child: Center(
            child: GestureDetector(
              onTap: () {},
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutBack,
                builder: (context, t, child) {
                  return Opacity(
                    opacity: t.clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: 0.9 + 0.1 * t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 12),
                        child: child,
                      ),
                    ),
                  );
                },
                child: PixelCard(
                  width: cardWidth,
                  height: cardHeight,
                  child: Stack(
                  children: [
                    Positioned(
                      left: 40,
                      top: 40,
                      child: PixelButton.preset(
                        label: '<',
                        width: 60,
                        height: 60,
                        onPressed: () => notifier.shiftYear(-1),
                      ),
                    ),
                    Positioned(
                      left: cardWidth - 100,
                      top: 40,
                      child: PixelButton.preset(
                        label: '>',
                        width: 60,
                        height: 60,
                        onPressed: () => notifier.shiftYear(1),
                      ),
                    ),
                    Positioned(
                      left: 110,
                      top: 40,
                      width: cardWidth - 220,
                      height: 60,
                      child: Center(
                        child: Text(
                          '${state.month.year}',
                          style: AppTextStyles.year,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 40,
                      top: 140,
                      width: cardWidth - 80,
                      height: 340,
                      child: Column(
                        children: [
                          for (var row = 0; row < 3; row++)
                            Expanded(
                              child: Row(
                                children: [
                                  for (var col = 0; col < 4; col++)
                                    Expanded(
                                      child: _monthCell(
                                        row * 4 + col + 1,
                                        state,
                                        notifier,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _monthCell(
    int month,
    CalendarState state,
    CalendarNotifier notifier,
  ) {
    final selected = state.month.month == month;
    return Pressable(
      behavior: HitTestBehavior.opaque,
      onTap: () => notifier.selectMonth(state.month.year, month),
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: selected ? AppStyles.pickerSelected : null,
        alignment: Alignment.center,
        child: Text(
          TimeFormat.monthShortName(month),
          style: AppTextStyles.pickerMonthLabel,
        ),
      ),
    );
  }
}