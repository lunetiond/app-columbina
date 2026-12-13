import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/time_format.dart';
import '../../../core/widgets/dashed_divider.dart';
import '../../../core/widgets/pixel_button.dart';
import '../../../services/audio_service.dart';
import '../reminder_timer_provider.dart';

class ReminderCard extends ConsumerStatefulWidget {
  const ReminderCard({super.key});

  @override
  ConsumerState<ReminderCard> createState() => _ReminderCardState();
}

class _ReminderCardState extends ConsumerState<ReminderCard> {
  final TextEditingController _manualController = TextEditingController();
  bool _finished = false;

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  void _applyManual() {
    final minutes = int.tryParse(_manualController.text.trim());
    if (minutes == null) return;
    ref.read(reminderTimerProvider.notifier).setManual(minutes);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(reminderTimerProvider, (previous, next) {
      if (next.status == ReminderStatus.idle &&
          next.remainingDetik == 0 &&
          next.durationDetik > 0 &&
          previous?.status == ReminderStatus.running) {
        setState(() => _finished = true);
      }
    });
    final timer = ref.watch(reminderTimerProvider);
    final notifier = ref.read(reminderTimerProvider.notifier);
    final showStop = timer.status != ReminderStatus.idle || _finished;
    return Stack(
      children: [
        const Positioned(
          left: 164,
          top: 52,
          child: Text('Reminder', style: AppTextStyles.pageTitle),
        ),
        const Positioned(
          left: 68,
          top: 133,
          child: DashedDivider(),
        ),
        Positioned(
          left: 116,
          top: 214,
          width: 580,
          height: 130,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              TimeFormat.timer(timer.remainingDetik),
              style: AppTextStyles.timer,
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ),
        Positioned(
          left: 41,
          top: 425,
          child: AnimatedScale(
            scale: timer.durationDetik == 25 * 60 && timer.status == ReminderStatus.idle ? 1.07 : 1,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: PixelButton.preset(
              label: '25 Min',
              onPressed: () {
                setState(() => _finished = false);
                notifier.preset(25);
              },
            ),
          ),
        ),
        Positioned(
          left: 266,
          top: 425,
          child: AnimatedScale(
            scale: timer.durationDetik == 15 * 60 && timer.status == ReminderStatus.idle ? 1.07 : 1,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: PixelButton.preset(
              label: '15 Min',
              onPressed: () {
                setState(() => _finished = false);
                notifier.preset(15);
              },
            ),
          ),
        ),
        Positioned(
          left: 491,
          top: 425,
          child: AnimatedScale(
            scale: timer.durationDetik == 5 * 60 && timer.status == ReminderStatus.idle ? 1.07 : 1,
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutBack,
            child: PixelButton.preset(
              label: '5 Min',
              onPressed: () {
                setState(() => _finished = false);
                notifier.preset(5);
              },
            ),
          ),
        ),
        Positioned(
          left: 41,
          top: 545,
          child: PixelButton.control(
            label: 'Start',
            onPressed: () {
              setState(() => _finished = false);
              notifier.start();
            },
          ),
        ),
        Positioned(
          left: 266,
          top: 545,
          child: PixelButton.control(
            label: 'Pause',
            onPressed: notifier.pause,
          ),
        ),
        Positioned(
          left: 491,
          top: 545,
          child: PixelButton.control(
            label: 'Reset',
            onPressed: notifier.reset,
          ),
        ),
        Positioned(
          left: 176,
          top: 689,
          child: Container(
            width: 215,
            height: 70,
            decoration: AppStyles.reminderInput,
            child: TextField(
              enableInteractiveSelection: false,
              controller: _manualController,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              keyboardType: TextInputType.number,
              style: AppTextStyles.reminderInputText,
              textAlign: TextAlign.center,
              textAlignVertical: TextAlignVertical.center,
              cursorColor: AppColors.ink,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ),
        Positioned(
          left: 407,
          top: 689,
          child: PixelButton.preset(
            label: 'Set',
            width: 125,
            onPressed: _applyManual,
          ),
        ),
        if (showStop)
          Positioned(
            left: 552,
            top: 689,
            child: Opacity(
              opacity: _finished ? 1 : 0.55,
              child: _finished
                  ? PixelButton.control(
                      label: 'Stop',
                      width: 125,
                      onPressed: () {
                        AudioService.stopAlarm();
                        notifier.reset();
                        setState(() => _finished = false);
                      },
                    )
                  : PixelButton.preset(
                      label: 'Stop',
                      width: 125,
                      onPressed: () {
                        AudioService.stopAlarm();
                        notifier.reset();
                        setState(() => _finished = false);
                      },
                    ),
            ),
          ),
      ],
    );
  }
}