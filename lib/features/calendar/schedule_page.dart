import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/dashed_divider.dart';
import '../../core/widgets/pixel_card.dart';
import '../../core/widgets/pixel_scrollbar.dart';
import 'agenda_model.dart';
import 'agenda_provider.dart';
import 'calendar_provider.dart';
import 'widgets/month_grid.dart';
import 'widgets/schedule_row.dart';

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  late final DateTime _month;
  late final int _days;
  late final ScrollController _scrollController;
  DateTime? _editingDate;

  static const double _viewportLeft = 65;
  static const double _viewportTop = 305;
  static const double _viewportWidth = 1345;
  static const double _viewportHeight = 725;

  @override
  void initState() {
    super.initState();
    final focus = ref.read(scheduleFocusProvider);
    final base = focus ?? ref.read(calendarProvider).month;
    _month = DateTime(base.year, base.month);
    _days = MonthGrid.daysInMonth(_month);
    final maxOffset = math.max(
      0.0,
      _days * ScheduleRow.rowHeight - _viewportHeight,
    );
    _scrollController = ScrollController(
      initialScrollOffset: math.min(
        ((focus?.day ?? 1) - 1) * ScheduleRow.rowHeight,
        maxOffset,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _submit(DateTime date, String text) {
    ref.read(agendaProvider.notifier).save(date, text);
    setState(() => _editingDate = null);
  }

  @override
  Widget build(BuildContext context) {
    final agendas = ref.watch(agendaProvider);
    final today = DateTime.now();
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _editingDate = null),
          ),
        ),
        Positioned(
          left: 235,
          top: 75,
          child: PixelCard(
            width: 1450,
            height: 1050,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                  ),
                ),
                const Positioned(
                  left: 317,
                  top: 59,
                  child: Text(
                    'Calender Schedule',
                    style: AppTextStyles.pageTitle,
                  ),
                ),
                const Positioned(
                  left: 173,
                  top: 153,
                  child: DashedDivider(dashCount: 23),
                ),
                Positioned(
                  left: _viewportLeft,
                  top: _viewportTop,
                  width: _viewportWidth,
                  height: _viewportHeight,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: EdgeInsets.zero,
                    itemExtent: ScheduleRow.rowHeight,
                    itemCount: _days,
                    itemBuilder: (context, index) {
                      final date = DateTime(_month.year, _month.month, index + 1);
                      final isToday = date.year == today.year &&
                          date.month == today.month &&
                          date.day == today.day;
                      return ScheduleRow(
                        date: date,
                        isToday: isToday,
                        agendaText: agendas[AgendaEntry.keyFor(date)],
                        editing: _editingDate == date,
                        onTap: () => setState(() => _editingDate = date),
                        onSubmit: (text) => _submit(date, text),
                      );
                    },
                  ),
                ),
                Positioned(
                  left: 1385,
                  top: _viewportTop,
                  child: PixelScrollbar(
                    controller: _scrollController,
                    height: _viewportHeight,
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