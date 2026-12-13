import 'package:material_ui/material_ui.dart';

import '../../services/audio_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import 'pressable.dart';

class HamburgerButton extends StatelessWidget {
  const HamburgerButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      sound: ClickSound.icon,
      child: Container(
        width: 105,
        height: 105,
        decoration: AppStyles.navButton,
        alignment: Alignment.center,
        child: const HamburgerLines(size: 80),
      ),
    );
  }
}

class HamburgerLines extends StatelessWidget {
  const HamburgerLines({super.key, this.size = 80});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _HamburgerLinesPainter(),
    );
  }
}

class _HamburgerLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round;
    for (final t in const [0.22, 0.5, 0.78]) {
      final y = size.height * t;
      canvas.drawLine(
        Offset(size.width * 0.08, y),
        Offset(size.width * 0.92, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HamburgerLinesPainter oldDelegate) => false;
}