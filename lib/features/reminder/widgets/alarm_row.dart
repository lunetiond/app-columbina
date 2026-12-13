import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/pixel_toggle.dart';
import '../../../core/widgets/pressable.dart';
import '../alarm_model.dart';

class AlarmRow extends StatelessWidget {
  const AlarmRow({
    super.key,
    required this.alarm,
    required this.onTap,
    required this.onToggle,
  });

  final Alarm alarm;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggle;

  static const String _dayLetters = 'SMTWTFS';

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 596,
        height: 105,
        decoration: AppStyles.alarmRow,
        child: Stack(
          children: [
            Positioned(
              left: 28,
              top: 21,
              child: Text.rich(
                TextSpan(
                  children: [
                    for (int i = 0; i < 7; i++)
                      TextSpan(
                        text: _dayLetters[i],
                        style: alarm.days.contains(i)
                            ? AppTextStyles.alarmDayLetterOn
                            : AppTextStyles.alarmDayLetterOff,
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 28,
              top: 49,
              child: Text(
                '${alarm.hour}:${alarm.minute.toString().padLeft(2, '0')}',
                style: alarm.enabled
                    ? AppTextStyles.alarmTime
                    : AppTextStyles.alarmTimeOff,
              ),
            ),
            Positioned(
              left: 476,
              top: 30,
              child: PixelToggle(
                value: alarm.enabled,
                onChanged: onToggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}