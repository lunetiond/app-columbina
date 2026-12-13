import 'package:material_ui/material_ui.dart';

import '../theme/app_text_styles.dart';

class DashedDivider extends StatelessWidget {
  const DashedDivider({super.key, this.dashCount = 12});

  final int dashCount;

  @override
  Widget build(BuildContext context) {
    return Text(
      '-' * dashCount,
      style: AppTextStyles.dashedDivider,
      maxLines: 1,
      softWrap: false,
    );
  }
}