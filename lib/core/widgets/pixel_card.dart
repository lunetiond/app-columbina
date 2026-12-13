import 'package:material_ui/material_ui.dart';

import '../theme/app_styles.dart';

class PixelCard extends StatelessWidget {
  const PixelCard({
    super.key,
    required this.width,
    required this.height,
    required this.child,
  });

  final double width;
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: AppStyles.card,
      child: child,
    );
  }
}