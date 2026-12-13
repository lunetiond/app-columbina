import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  static const String fontFamily = 'PressStart2P';

  static const Shadow pinkShadow = Shadow(
    offset: Offset(5, 8),
    blurRadius: 5,
    color: AppColors.textShadowPink,
  );
  static const Shadow pinkShadowSmall = Shadow(
    offset: Offset(4, 4),
    blurRadius: 5,
    color: AppColors.textShadowPink,
  );
  static const Shadow labelShadow = Shadow(
    offset: Offset(2, 2),
    blurRadius: 5,
    color: AppColors.labelShadowBlack,
  );

  static const TextStyle _base = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.title,
  );
  static const TextStyle dashedDivider = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.ink,
  );

  static const TextStyle timer = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 96,
    color: AppColors.ink95,
    shadows: [pinkShadow],
  );

  static const TextStyle today = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 75,
    color: AppColors.ink95,
    shadows: [pinkShadow],
  );
  static const TextStyle bigClock = today;
  static const TextStyle faceGlyph = today;
  static const TextStyle wheelSelected = today;

  static const TextStyle monthName = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 85,
    color: AppColors.ink95,
    shadows: [pinkShadow],
  );
  static const TextStyle year = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 42.5,
    color: AppColors.ink95,
    shadows: [pinkShadow],
  );
  static const TextStyle dateNumber = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.ink85,
  );
  static const TextStyle scheduleDateNumber = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.ink90,
  );

  static const TextStyle dayTime = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 25,
    color: AppColors.ink85,
    shadows: [pinkShadowSmall],
  );

  static const TextStyle plusGlyph = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.ink,
  );

  static const TextStyle alarmTime = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 35,
    color: AppColors.ink95,
  );
  static const TextStyle alarmTimeOff = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 35,
    color: AppColors.ink45,
  );
  static const TextStyle alarmDayLetterOn = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: AppColors.ink85,
  );
  static const TextStyle alarmDayLetterOff = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: AppColors.ink45,
  );

  static const TextStyle settingsDayLetterOn = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 35,
    color: AppColors.ink85,
    shadows: [pinkShadowSmall],
  );
  static const TextStyle settingsDayLetterOff = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 35,
    color: AppColors.ink25,
  );

  static const TextStyle wheelNeighbor = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 45,
    color: AppColors.ink35,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    color: AppColors.white,
    shadows: [labelShadow],
  );
  static const TextStyle addButtonLabel = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.white,
    shadows: [labelShadow],
  );
  static const TextStyle okDellLabel = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: AppColors.white,
    shadows: [labelShadow],
  );

  static const TextStyle questText = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 22,
    color: AppColors.ink85,
  );
  static const TextStyle questTextDone = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 22,
    color: AppColors.ink85,
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.ink85,
  );
  static const TextStyle questPlaceholder = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 26,
    color: AppColors.ink55,
  );
  static const TextStyle questInputText = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 26,
    color: AppColors.ink,
  );
  static const TextStyle reminderInputText = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 23,
    color: AppColors.ink85,
  );

  static const TextStyle settingsLabel = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 24,
    color: AppColors.ink95,
  );
  static const TextStyle settingsSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.ink45,
  );

  static const TextStyle agendaText = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 30,
    color: AppColors.ink85,
  );
  static const TextStyle scheduleDash = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 32,
    color: AppColors.ink85,
  );

  static const TextStyle pickerMonthLabel = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: AppColors.ink85,
  );

  static const TextStyle sidebarLabel = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 20,
    color: AppColors.ink,
  );

  static const TextStyle sleepGlyph = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: AppColors.sleepInk,
  );

  static TextStyle get base => _base;
}