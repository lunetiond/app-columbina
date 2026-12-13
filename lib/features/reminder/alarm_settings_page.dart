import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_styles.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/time_format.dart';
import '../../core/widgets/pixel_button.dart';
import '../../core/widgets/pixel_card.dart';
import '../../core/widgets/pixel_toggle.dart';
import '../../core/widgets/pressable.dart';
import '../../state/navigation_provider.dart';
import 'alarm_model.dart';
import 'alarm_provider.dart';

class AlarmSettingsPage extends ConsumerStatefulWidget {
  const AlarmSettingsPage({super.key});

  @override
  ConsumerState<AlarmSettingsPage> createState() => _AlarmSettingsPageState();
}

class _AlarmSettingsPageState extends ConsumerState<AlarmSettingsPage> {
  static const String _dayLetters = 'SMTWTFS';
  static const List<int> _minuteOptions = [5, 10, 15, 30];
  static const List<int> _countOptions = [1, 2, 3];

  bool _showSnoozePopup = false;
  bool _closingSnoozePopup = false;
  int _tempMinutes = 10;
  int _tempCount = 2;

  void _closeSnoozePopup() {
    setState(() => _closingSnoozePopup = true);
    Future.delayed(const Duration(milliseconds: 190), () {
      if (mounted) {
        setState(() {
          _showSnoozePopup = false;
          _closingSnoozePopup = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(alarmDraftProvider);
    if (draft == null) return const SizedBox.expand();

    final draftNotifier = ref.read(alarmDraftProvider.notifier);
    final isNew = draftNotifier.isNew;
    final canSave = draft.isSavable;

    void save() {
      if (!draft.isSavable) return;
      final saved = draft.copyWith(enabled: isNew ? true : draft.enabled);
      ref.read(alarmProvider.notifier).save(saved, isNew: isNew);
      draftNotifier.discard();
      ref.read(navigationProvider.notifier).pop();
    }

    void deleteDraft() {
      if (!isNew) {
        ref.read(alarmProvider.notifier).delete(draft.id);
      }
      draftNotifier.discard();
      ref.read(navigationProvider.notifier).pop();
    }

    void openSnoozePopup() {
      setState(() {
        _tempMinutes = draft.snoozeMinutes;
        _tempCount = draft.snoozeCount;
        _closingSnoozePopup = false;
        _showSnoozePopup = true;
      });
    }

    return Stack(
      children: [
        Positioned(
          left: 604,
          top: 175,
          child: PixelCard(
            width: 712,
            height: 850,
            child: Stack(
              children: [
                Positioned(
                  right: 32,
                  top: 25,
                  child: Row(
                    children: [
                      PixelButton(
                        label: 'SAVE',
                        width: 180,
                        height: 70,
                        decoration: AppStyles.okButton,
                        enabled: canSave,
                        onPressed: save,
                      ),
                      const SizedBox(width: 16),
                      PixelButton.control(
                        label: 'Delete',
                        width: 180,
                        height: 70,
                        onPressed: deleteDraft,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 145,
                  child: Center(
                    child: Pressable(
                      hoverScale: 1.05,
                      onTap: () => ref
                          .read(navigationProvider.notifier)
                          .push(SubPage.timeWheel),
                      child: Text(
                        TimeFormat.hhmm(draft.hour, draft.minute),
                        style: AppTextStyles.bigClock,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 375,
                  child: Container(
                    width: 684,
                    height: 460,
                    decoration: AppStyles.settingsPanel,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 44,
                          right: 44,
                          top: 50,
                          child: Row(
                            children: [
                              for (int i = 0; i < 7; i++)
                                Expanded(
                                  child: Pressable(
                                    onTap: () => _toggleDay(draftNotifier, draft, i),
                                    child: Center(
                                      child: _DayLetter(
                                        letter: _dayLetters[i],
                                        on: draft.days.contains(i),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 38,
                          right: 38,
                          top: 126,
                          child: Container(
                            height: 2,
                            color: AppColors.line,
                          ),
                        ),
                        Positioned(
                          left: 44,
                          top: 165,
                          child: _SettingsRow(
                            label: 'Alarm Sound',
                            subtitle: 'Default',
                            value: draft.soundOn,
                            onChanged: (value) => draftNotifier
                                .updateDraft(draft.copyWith(soundOn: value)),
                          ),
                        ),
                        Positioned(
                          left: 44,
                          top: 294,
                          child: Pressable(
                            onTap: openSnoozePopup,
                            child: _SettingsRow(
                              label: 'Snooze',
                              subtitle:
                                  '${draft.snoozeMinutes} minute | ${draft.snoozeCount} times',
                              value: draft.snoozeOn,
                              onChanged: (value) => draftNotifier
                                  .updateDraft(draft.copyWith(snoozeOn: value)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showSnoozePopup || _closingSnoozePopup)
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeSnoozePopup,
              child: ColoredBox(
                color: AppColors.overlayPicker,
                child: Center(
                  child: GestureDetector(
                    onTap: () {},
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey('snooze-$_closingSnoozePopup'),
                      tween: Tween(
                        begin: _closingSnoozePopup ? 1 : 0,
                        end: _closingSnoozePopup ? 0 : 1,
                      ),
                      duration: Duration(
                        milliseconds: _closingSnoozePopup ? 180 : 280,
                      ),
                      curve: _closingSnoozePopup
                          ? Curves.easeIn
                          : Curves.easeOutBack,
                      builder: (context, t, child) {
                        return Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: 0.9 + 0.1 * t,
                            child: Transform.translate(
                              offset: Offset(0, (1 - t) * 12),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: PixelCard(
                        width: 680,
                        height: 540,
                        child: Stack(
                          children: [
                            const Positioned(
                              left: 0,
                              right: 0,
                              top: 36,
                              child: Center(
                                child: Text(
                                  'Snooze',
                                  style: AppTextStyles.pageTitle,
                                ),
                              ),
                            ),
                            Positioned(
                              left: 60,
                              top: 128,
                              child: Text(
                                'Duration (minutes)',
                                style: AppTextStyles.settingsLabel,
                              ),
                            ),
                            Positioned(
                              left: 60,
                              top: 168,
                              child: Row(
                                children: [
                                  for (final m in _minuteOptions) ...[
                                    _optionButton(
                                      label: '$m',
                                      selected: m == _tempMinutes,
                                      onTap: () =>
                                          setState(() => _tempMinutes = m),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                ],
                              ),
                            ),
                            Positioned(
                              left: 60,
                              top: 272,
                              child: Text(
                                'Repetitions',
                                style: AppTextStyles.settingsLabel,
                              ),
                            ),
                            Positioned(
                              left: 60,
                              top: 312,
                              child: Row(
                                children: [
                                  for (final c in _countOptions) ...[
                                    _optionButton(
                                      label: '$c',
                                      selected: c == _tempCount,
                                      onTap: () =>
                                          setState(() => _tempCount = c),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                ],
                              ),
                            ),
                            Positioned(
                              right: 40,
                              bottom: 36,
                              child: Row(
                                children: [
                                  PixelButton.control(
                                    label: 'Close',
                                    width: 160,
                                    height: 64,
                                    onPressed: _closeSnoozePopup,
                                  ),
                                  const SizedBox(width: 16),
                                  PixelButton(
                                    label: 'Save',
                                    width: 160,
                                    height: 64,
                                    decoration: AppStyles.okButton,
                                    onPressed: () {
                                      draftNotifier.updateDraft(
                                        draft.copyWith(
                                          snoozeMinutes: _tempMinutes,
                                          snoozeCount: _tempCount,
                                        ),
                                      );
                                      _closeSnoozePopup();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _optionButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return selected
        ? PixelButton.control(label: label, width: 120, height: 64, onPressed: onTap)
        : PixelButton.preset(label: label, width: 120, height: 64, onPressed: onTap);
  }

  void _toggleDay(AlarmDraftNotifier notifier, Alarm draft, int day) {
    final days = [...draft.days];
    if (days.contains(day)) {
      days.remove(day);
    } else {
      days.add(day);
      days.sort();
    }
    notifier.updateDraft(draft.copyWith(days: days));
  }
}

class _DayLetter extends StatelessWidget {
  const _DayLetter({required this.letter, required this.on});

  final String letter;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey('$letter-$on'),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      builder: (context, t, child) {
        final pop = t * (1 - t) * 4;
        return Transform.translate(
          offset: Offset(0, -6 * pop),
          child: Transform.scale(scale: 1 + 0.22 * pop, child: child),
        );
      },
      child: Text(
        letter,
        style: on
            ? AppTextStyles.settingsDayLetterOn
            : AppTextStyles.settingsDayLetterOff,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  static const double _labelLeft = 27;
  static const double _subtitleTop = 59;
  static const double _toggleLeft = 468;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 595,
      height: 105,
      decoration: AppStyles.settingsRow,
      child: Stack(
        children: [
          Positioned(
            left: _labelLeft,
            top: 29,
            child: Text(label, style: AppTextStyles.settingsLabel),
          ),
          Positioned(
            left: _labelLeft,
            top: _subtitleTop,
            child: Text(subtitle, style: AppTextStyles.settingsSubtitle),
          ),
          Positioned(
            left: _toggleLeft,
            top: 30,
            child: PixelToggle(value: value, onChanged: onChanged),
          ),
        ],
      ),
    );
  }
}
