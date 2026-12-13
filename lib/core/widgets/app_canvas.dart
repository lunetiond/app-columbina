import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class AppCanvas extends StatelessWidget {
  const AppCanvas({super.key, required this.child});

  static const double canvasWidth = 1920;
  static const double canvasHeight = 1200;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.canvas,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = math.min(
            constraints.maxWidth / canvasWidth,
            constraints.maxHeight / canvasHeight,
          );
          return Center(
            child: SizedBox(
              width: canvasWidth * scale,
              height: canvasHeight * scale,
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(
                  width: canvasWidth,
                  height: canvasHeight,
                  child: child,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}