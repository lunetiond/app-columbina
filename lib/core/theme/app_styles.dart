import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppStyles {
  static const BoxDecoration card = BoxDecoration(
    color: AppColors.surface,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(20)),
    boxShadow: [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 5,
        offset: Offset(15, 15),
      ),
    ],
  );

  static const BoxDecoration navButton = BoxDecoration(
    color: AppColors.surface,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(20)),
    boxShadow: [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 5,
        offset: Offset(8, 8),
      ),
    ],
  );

  static const BoxDecoration sidePanel = BoxDecoration(
    color: AppColors.surface,
    border: Border(right: BorderSide(width: 8, color: AppColors.ink)),
    borderRadius: BorderRadius.only(
      topRight: Radius.circular(40),
      bottomRight: Radius.circular(40),
    ),
  );

  static const BoxDecoration sidebarIcon = BoxDecoration(
    color: AppColors.surface,
    border: Border.fromBorderSide(BorderSide(width: 5, color: AppColors.ink85)),
    borderRadius: BorderRadius.all(Radius.circular(15)),
    boxShadow: [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 5,
        offset: Offset(4, 4),
      ),
    ],
  );

  static const BoxDecoration sidebarIconHover = BoxDecoration(
    color: AppColors.surface,
    border: Border.fromBorderSide(BorderSide(width: 5, color: AppColors.ink85)),
    borderRadius: BorderRadius.all(Radius.circular(15)),
    boxShadow: [
      BoxShadow(
        color: AppColors.cardShadow,
        blurRadius: 9,
        spreadRadius: 1,
        offset: Offset(6, 6),
      ),
    ],
  );

  static const BoxDecoration questInput = BoxDecoration(
    color: AppColors.input,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(15)),
  );

  static const BoxDecoration questRow = BoxDecoration(
    color: AppColors.row,
    border: Border.fromBorderSide(BorderSide(width: 5, color: AppColors.ink85)),
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );

  static const BoxDecoration addButton = BoxDecoration(
    color: AppColors.accentAdd,
    border: Border.fromBorderSide(BorderSide(width: 12, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(10)),
    boxShadow: [
      BoxShadow(color: AppColors.ink, blurRadius: 2, offset: Offset(7, 7)),
    ],
  );

  static const BoxDecoration okButton = BoxDecoration(
    color: AppColors.ok,
    border: Border.fromBorderSide(BorderSide(width: 7, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(10)),
    boxShadow: [
      BoxShadow(color: AppColors.ink, blurRadius: 2, offset: Offset(5, 5)),
    ],
  );
  static const BoxDecoration dellButton = BoxDecoration(
    color: AppColors.dell,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(10)),
    boxShadow: [
      BoxShadow(color: AppColors.ink, blurRadius: 2, offset: Offset(5, 5)),
    ],
  );

  static BoxDecoration controlButton(Color fill) => BoxDecoration(
        color: fill,
        border: const Border.fromBorderSide(
            BorderSide(width: 5, color: AppColors.ink95)),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.ink95,
            blurRadius: 2,
            offset: Offset(4, 4),
          ),
        ],
      );

  static const BoxDecoration reminderInput = BoxDecoration(
    color: AppColors.white,
    border:
        Border.fromBorderSide(BorderSide(width: 5, color: AppColors.ink95)),
    borderRadius: BorderRadius.all(Radius.circular(5)),
  );

  static const BoxDecoration alarmRow = BoxDecoration(
    color: AppColors.white,
    border:
        Border.fromBorderSide(BorderSide(width: 5, color: AppColors.ink95)),
    borderRadius: BorderRadius.all(Radius.circular(25)),
  );

  static const BoxDecoration settingsRow = BoxDecoration(
    color: AppColors.white,
    border:
        Border.fromBorderSide(BorderSide(width: 5, color: AppColors.ink95)),
    borderRadius: BorderRadius.all(Radius.circular(35)),
  );

  static const BoxDecoration settingsPanel = BoxDecoration(
    color: AppColors.surface,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink)),
    borderRadius: BorderRadius.only(
      topLeft: Radius.circular(65),
      topRight: Radius.circular(65),
    ),
  );

  static BoxDecoration toggleTrack(bool on) => BoxDecoration(
        color: on ? AppColors.toggleOn : AppColors.toggleOff,
        border: const Border.fromBorderSide(
            BorderSide(width: 2, color: AppColors.ink85)),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      );
  static const BoxDecoration toggleKnob = BoxDecoration(
    color: AppColors.knob,
    shape: BoxShape.circle,
    border: Border.fromBorderSide(BorderSide(width: 2, color: AppColors.ink)),
  );

  static const BoxDecoration scrollbarThumb = BoxDecoration(
    color: AppColors.thumb,
    border: Border.fromBorderSide(BorderSide(width: 4, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(5)),
  );
  static const BoxDecoration scrollbarTrack = BoxDecoration(
    color: AppColors.track,
    border: Border.fromBorderSide(BorderSide(width: 4, color: AppColors.ink)),
    borderRadius: BorderRadius.all(Radius.circular(5)),
  );

  static const BoxDecoration todayCircle = BoxDecoration(
    shape: BoxShape.circle,
    border:
        Border.fromBorderSide(BorderSide(width: 10, color: AppColors.ink85)),
  );
  static const BoxDecoration agendaCircle = BoxDecoration(
    shape: BoxShape.circle,
    color: AppColors.accentSoftAgenda,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink85)),
  );
  static const BoxDecoration scheduleAgendaCircle = BoxDecoration(
    shape: BoxShape.circle,
    color: AppColors.accentSoftAgendaLight,
    border: Border.fromBorderSide(BorderSide(width: 8, color: AppColors.ink85)),
  );

  static const BoxDecoration pickerSelected = BoxDecoration(
    color: AppColors.accentSoft,
    borderRadius: BorderRadius.all(Radius.circular(10)),
  );
}