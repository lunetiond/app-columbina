import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_styles.dart';

class PixelScrollbar extends StatelessWidget {
  const PixelScrollbar({
    super.key,
    required this.controller,
    required this.height,
    this.width = 25,
  });

  final ScrollController controller;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          double thumbFraction = 1;
          double scrollFraction = 0;
          if (controller.hasClients &&
              controller.position.hasContentDimensions) {
            final position = controller.position;
            final max = position.maxScrollExtent;
            final viewport = position.viewportDimension;
            final content = viewport + max;
            thumbFraction =
                content > 0 ? (viewport / content).clamp(0.0, 1.0) : 1.0;
            scrollFraction =
                max > 0 ? (position.pixels / max).clamp(0.0, 1.0) : 0.0;
          }
          final thumbHeight = math.max(20.0, height * thumbFraction);
          final thumbTop = (height - thumbHeight) * scrollFraction;
          return Stack(
            children: [
              Positioned.fill(
                child: Container(decoration: AppStyles.scrollbarTrack),
              ),
              Positioned(
                top: thumbTop,
                left: 0,
                width: width,
                height: thumbHeight,
                child: Container(decoration: AppStyles.scrollbarThumb),
              ),
            ],
          );
        },
      ),
    );
  }
}