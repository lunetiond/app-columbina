import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' hide BackButton;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_text_styles.dart';
import 'core/utils/time_format.dart';
import 'core/widgets/app_canvas.dart';
import 'core/widgets/back_button.dart';
import 'core/widgets/hamburger_button.dart';
import 'core/widgets/pixel_button.dart';
import 'core/widgets/pixel_card.dart';
import 'core/widgets/side_nav.dart';
import 'services/alarm_scheduler_service.dart';
import 'features/calendar/calendar_page.dart';
import 'features/reminder/alarm_model.dart';
import 'features/calendar/schedule_page.dart';
import 'features/quest/quest_page.dart';
import 'features/reminder/alarm_provider.dart';
import 'features/reminder/alarm_settings_page.dart';
import 'features/reminder/reminder_page.dart';
import 'features/reminder/time_wheel_page.dart';
import 'state/navigation_provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'app-columbina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: AppTextStyles.fontFamily,
        scaffoldBackgroundColor: AppColors.canvas,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.accent),
      ),
      home: const Material(
        type: MaterialType.transparency,
        child: AppShell(),
      ),
    );
  }
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nav = ref.watch(navigationProvider);
    final Widget mainPage = switch (nav.route) {
      AppRoute.quest => const QuestPage(),
      AppRoute.reminder => const ReminderPage(),
      AppRoute.calendar => const CalendarPage(),
    };
    final Widget page = switch (nav.top) {
      SubPage.alarmSettings => const AlarmSettingsPage(),
      SubPage.timeWheel => const TimeWheelPage(),
      SubPage.schedule => const SchedulePage(),
      null => mainPage,
    };
    final pageKey = nav.top != null
        ? 'sub:${nav.top!.name}'
        : 'route:${nav.route.name}';
    return AppCanvas(
      child: Stack(
        children: [
          Positioned.fill(
            child: _AnimatedPage(pageKey: pageKey, child: page),
          ),
          Positioned(
            left: 52,
            top: 39,
            child: HamburgerButton(
              onTap: () =>
                  ref.read(sidebarOpenProvider.notifier).state = true,
            ),
          ),
          if (nav.isSubPage)
            Positioned(
              left: 52,
              top: 174,
              child: BackButton(
                onTap: () {
                  // Leaving the alarm settings without saving discards the
                  // draft. Going back from the time wheel keeps it intact.
                  if (nav.top == SubPage.alarmSettings) {
                    ref.read(alarmDraftProvider.notifier).discard();
                  }
                  ref.read(navigationProvider.notifier).pop();
                },
              ),
            ),
          const Positioned.fill(child: SideNav()),
          const Positioned(
            left: 640,
            bottom: 36,
            width: 640,
            child: _AlarmRingingBanner(),
          ),
        ],
      ),
    );
  }
}

/// In-app ringing notification with Snooze and Close actions, mirroring the
/// system notification buttons. Close also stops the alarm sound and cancels
/// pending snoozes through the scheduler. The banner animates in on ring and
/// animates out (retained briefly) when the provider is cleared.
class _AlarmRingingBanner extends ConsumerStatefulWidget {
  const _AlarmRingingBanner();

  @override
  ConsumerState<_AlarmRingingBanner> createState() =>
      _AlarmRingingBannerState();
}

class _AlarmRingingBannerState extends ConsumerState<_AlarmRingingBanner> {
  Alarm? _shownAlarm;
  bool _closing = false;

  void _beginClose() {
    setState(() => _closing = true);
    Future.delayed(const Duration(milliseconds: 190), () {
      if (mounted) {
        setState(() {
          _shownAlarm = null;
          _closing = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(alarmRingingProvider, (previous, next) {
      if (next != null) {
        setState(() {
          _shownAlarm = next;
          _closing = false;
        });
      } else if (_shownAlarm != null && !_closing) {
        _beginClose();
      }
    });
    final current = ref.watch(alarmRingingProvider);
    final alarm = current ?? _shownAlarm;
    if (alarm == null) return const SizedBox.shrink();

    final scheduler = AlarmSchedulerService.instance;
    return TweenAnimationBuilder<double>(
      key: ValueKey(
        'ringing-$_closing-${alarm.id}-${alarm.hour}:${alarm.minute}',
      ),
      tween: Tween(begin: _closing ? 1 : 0, end: _closing ? 0 : 1),
      duration: Duration(milliseconds: _closing ? 180 : 320),
      curve: _closing ? Curves.easeIn : Curves.easeOutBack,
      builder: (context, t, child) {
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 20),
            child: Transform.scale(scale: 0.94 + 0.06 * t, child: child),
          ),
        );
      },
      child: PixelCard(
        width: 640,
        height: 212,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 28,
              child: Center(
                child: Text(
                  'Alarm ${TimeFormat.hhmm(alarm.hour, alarm.minute)} is ringing',
                  style: AppTextStyles.settingsLabel,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 72,
              child: Center(
                child: Text(
                  'Snooze ${alarm.snoozeMinutes} min — up to ${alarm.snoozeCount} times',
                  style: AppTextStyles.settingsSubtitle,
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PixelButton.preset(
                    label: 'Snooze',
                    width: 170,
                    height: 64,
                    onPressed: () {
                      scheduler.snoozeAlarm(alarm);
                      ref.read(alarmRingingProvider.notifier).state = null;
                    },
                  ),
                  const SizedBox(width: 16),
                  PixelButton.control(
                    label: 'Close',
                    width: 170,
                    height: 64,
                    onPressed: () {
                      scheduler.closeAlarm(alarm.id);
                      ref.read(alarmRingingProvider.notifier).state = null;
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Page transition keyed by route/sub-page: a short fade mixed with a thin
/// vertical shift and a slightly smaller starting scale. Only transform and
/// opacity are animated, so the transition stays light.
class _AnimatedPage extends StatelessWidget {
  const _AnimatedPage({required this.pageKey, required this.child});

  final String pageKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      key: ValueKey(pageKey),
      tween: Tween(begin: 0, end: 1),
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * 16),
            child: Transform.scale(
              scale: 0.985 + 0.015 * t,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
