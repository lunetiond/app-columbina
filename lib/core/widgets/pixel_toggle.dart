import 'package:material_ui/material_ui.dart';

import '../theme/app_styles.dart';
import 'pressable.dart';

class PixelToggle extends StatelessWidget {
  const PixelToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onChanged(!value),
      child: SizedBox(
        width: 95,
        height: 45,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                decoration: AppStyles.toggleTrack(value),
              ),
            ),
            Positioned.fill(
              child: AnimatedAlign(
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Container(
                    width: 35,
                    height: 35,
                    decoration: AppStyles.toggleKnob,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
