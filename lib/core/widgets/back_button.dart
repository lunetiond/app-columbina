import 'package:material_ui/material_ui.dart';

import '../../services/audio_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import 'pressable.dart';

class BackButton extends StatelessWidget {
  const BackButton({super.key, required this.onTap});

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
        child: CustomPaint(
          size: const Size(80, 80),
          painter: _BackArrowPainter(),
        ),
      ),
    );
  }
}

class _BackArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.09
      ..strokeCap = StrokeCap.round;
    final curve = Path()
      ..moveTo(w * 0.74, h * 0.74)
      ..quadraticBezierTo(w * 0.80, h * 0.30, w * 0.36, h * 0.40);
    canvas.drawPath(curve, stroke);

    final head = Path()
      ..moveTo(w * 0.16, h * 0.42)
      ..lineTo(w * 0.44, h * 0.24)
      ..lineTo(w * 0.44, h * 0.58)
      ..close();
    canvas.drawPath(head, Paint()..color = AppColors.ink);
  }

  @override
  bool shouldRepaint(covariant _BackArrowPainter oldDelegate) => false;
}