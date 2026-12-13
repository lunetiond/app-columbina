import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';

class QuestInput extends StatelessWidget {
  const QuestInput({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 635,
      height: 95,
      alignment: Alignment.center,
      decoration: AppStyles.questInput,
      child: TextField(
        enableInteractiveSelection: false,
        controller: controller,
        inputFormatters: [LengthLimitingTextInputFormatter(22)],
        onSubmitted: onSubmitted,
        style: AppTextStyles.questInputText,
        cursorColor: AppColors.ink,
        textAlignVertical: TextAlignVertical.center,
        strutStyle: const StrutStyle(
          fontFamily: AppTextStyles.fontFamily,
          fontSize: 26,
          height: 1,
          forceStrutHeight: true,
        ),
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          hintText: 'Enter New Quest...',
          hintStyle: AppTextStyles.questPlaceholder,
          contentPadding: EdgeInsets.symmetric(horizontal: 28),
        ),
      ),
    );
  }
}