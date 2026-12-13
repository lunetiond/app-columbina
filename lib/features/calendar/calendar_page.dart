import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/dashed_divider.dart';
import '../../core/widgets/pixel_card.dart';
import '../../core/widgets/pressable.dart';
import '../../state/navigation_provider.dart';
import 'calendar_provider.dart';
import 'widgets/month_grid.dart';
import 'widgets/month_year_picker.dart';

class CalendarPage extends ConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(calendarProvider);
    return Stack(
      children: [
        Positioned(
          left: 235,
          top: 75,
          child: PixelCard(
            width: 1450,
            height: 1050,
            child: Stack(
              children: [
                Positioned(
                  left: 85,
                  top: 46,
                  child: Image.asset(
                    'assets/icon/icon-menu-3.png',
                    width: 380,
                    height: 382,
                    fit: BoxFit.fill,
                  ),
                ),
                const Positioned(
                  left: 703,
                  top: 59,
                  child: Text('Calender', style: AppTextStyles.pageTitle),
                ),
                const Positioned(
                  left: 539,
                  top: 153,
                  child: DashedDivider(dashCount: 17),
                ),
                Positioned(
                  left: 1002,
                  top: 260,
                  child: _openPicker(
                    ref,
                    Text('${state.month.year}', style: AppTextStyles.year),
                  ),
                ),
                Positioned(
                  left: 577,
                  top: 303,
                  child: _openPicker(
                    ref,
                    Text(
                      TimeFormat.monthName(state.month.month),
                      style: AppTextStyles.monthName,
                    ),
                  ),
                ),
                Positioned(
                  left: 85,
                  top: 424,
                  width: 1300,
                  child: Row(
                    children: [
                      for (final letter in 'SMTWTFS'.split(''))
                        Expanded(
                          child: Center(
                            child: Text(
                              letter,
                              style: AppTextStyles.pickerMonthLabel,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: 85,
                  top: 471,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(
                      '${state.month.year}-${state.month.month}',
                    ),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    builder: (context, t, child) {
                      return Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, (1 - t) * 12),
                          child: child,
                        ),
                      );
                    },
                    child: MonthGrid(
                      month: state.month,
                      onTapDate: (date) {
                        ref.read(scheduleFocusProvider.notifier).state = date;
                        ref
                            .read(navigationProvider.notifier)
                            .push(SubPage.schedule);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (state.pickerOpen) const MonthYearPicker(),
      ],
    );
  }

  Widget _openPicker(WidgetRef ref, Widget child) {
    return Pressable(
      onTap: () => ref.read(calendarProvider.notifier).openPicker(),
      child: child,
    );
  }
}