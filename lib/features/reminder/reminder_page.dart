import 'package:material_ui/material_ui.dart';

import '../../core/widgets/pixel_card.dart';
import 'widgets/alarm_card.dart';
import 'widgets/reminder_card.dart';

class ReminderPage extends StatelessWidget {
  const ReminderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        Positioned(
          left: 204,
          top: 175,
          child: PixelCard(
            width: 712,
            height: 850,
            child: ReminderCard(),
          ),
        ),
        Positioned(
          left: 1004,
          top: 175,
          child: PixelCard(
            width: 712,
            height: 850,
            child: AlarmCard(),
          ),
        ),
      ],
    );
  }
}