import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import '../theme/app_text_styles.dart';
import 'pressable.dart';

class PixelButton extends StatelessWidget {
  const PixelButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width = 180,
    this.height = 70,
    this.fill = AppColors.accentControl,
    this.labelStyle = AppTextStyles.buttonLabel,
    this.decoration,
    this.enabled = true,
  });

  const PixelButton.add({Key? key, required VoidCallback onPressed})
      : this(
          key: key,
          label: 'Add',
          onPressed: onPressed,
          width: 218.56,
          height: 120,
          decoration: AppStyles.addButton,
          labelStyle: AppTextStyles.addButtonLabel,
        );

  const PixelButton.ok({Key? key, required VoidCallback onPressed})
      : this(
          key: key,
          label: 'OK',
          onPressed: onPressed,
          width: 69.54,
          height: 60,
          decoration: AppStyles.okButton,
          labelStyle: AppTextStyles.okDellLabel,
        );

  const PixelButton.dell({Key? key, required VoidCallback onPressed})
      : this(
          key: key,
          label: 'DELL',
          onPressed: onPressed,
          width: 104.31,
          height: 60,
          decoration: AppStyles.dellButton,
          labelStyle: AppTextStyles.okDellLabel,
        );

  const PixelButton.preset({
    Key? key,
    required String label,
    required VoidCallback onPressed,
    double width = 180,
    double height = 70,
  }) : this(
          key: key,
          label: label,
          onPressed: onPressed,
          width: width,
          height: height,
          fill: AppColors.accentSoftButton,
        );

  const PixelButton.control({
    Key? key,
    required String label,
    required VoidCallback onPressed,
    double width = 180,
    double height = 70,
    bool enabled = true,
  }) : this(
          key: key,
          label: label,
          onPressed: onPressed,
          width: width,
          height: height,
          fill: AppColors.accentControl,
          enabled: enabled,
        );

  final String label;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final Color fill;
  final TextStyle labelStyle;
  final BoxDecoration? decoration;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: enabled ? onPressed : null,
      animate: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          width: width,
          height: height,
          decoration: decoration ?? AppStyles.controlButton(fill),
          alignment: Alignment.center,
          child: Text(label, style: labelStyle),
        ),
      ),
    );
  }
}