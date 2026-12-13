import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';

class SleepingCharacter extends StatelessWidget {
  const SleepingCharacter({super.key});

  static const double width = 433.40;
  static const double height = 409.82;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/icon/icon-menu-1.png',
              fit: BoxFit.fill,
            ),
          ),
          const Positioned(
            left: 217.28,
            top: 16.32,
            child: Text('.', style: AppTextStyles.sleepGlyph),
          ),
          const Positioned(
            left: 241.12,
            top: -13.68,
            child: Text('.', style: AppTextStyles.sleepGlyph),
          ),
          const Positioned(
            left: 264.96,
            top: -42.68,
            child: Text('z', style: AppTextStyles.sleepGlyph),
          ),
          Positioned(
            left: 300.73,
            top: -76.68,
            child: Text(
              'z',
              style: AppTextStyles.sleepGlyph.copyWith(fontSize: 40),
            ),
          ),
          Positioned(
            left: 329.54,
            top: -102.68,
            child: Text(
              'z',
              style: AppTextStyles.sleepGlyph.copyWith(fontSize: 32),
            ),
          ),
        ],
      ),
    );
  }
}