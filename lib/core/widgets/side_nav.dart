import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/audio_service.dart';
import '../../state/navigation_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_styles.dart';
import '../theme/app_text_styles.dart';
import 'hamburger_button.dart';
import 'pressable.dart';

class SideNav extends ConsumerWidget {
  const SideNav({super.key});

  static const double panelWidth = 380;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(sidebarOpenProvider);
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !open,
            child: AnimatedOpacity(
              opacity: open ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              child: GestureDetector(
                onTap: () =>
                    ref.read(sidebarOpenProvider.notifier).state = false,
                child: const ColoredBox(color: AppColors.overlayDim),
              ),
            ),
          ),
        ),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          left: open ? 0 : -(panelWidth + 8),
          top: 0,
          width: panelWidth,
          height: 1200,
          child: const _SideNavPanel(),
        ),
      ],
    );
  }
}

class _SideNavPanel extends ConsumerWidget {
  const _SideNavPanel();

  static const List<(String, String, AppRoute)> _items = [
    ('Quest', 'assets/icon/icon-dailyquest.png', AppRoute.quest),
    ('Reminder', 'assets/icon/icon-reminder.png', AppRoute.reminder),
    ('Calendar', 'assets/icon/icon-calendar.png', AppRoute.calendar),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = ref.watch(sidebarOpenProvider);
    return Container(
      decoration: AppStyles.sidePanel,
      child: Stack(
        children: [
          Positioned(
            left: 85,
            top: 80,
            child: Pressable(
              sound: ClickSound.icon,
              onTap: () =>
                  ref.read(sidebarOpenProvider.notifier).state = false,
              child: const HamburgerLines(size: 80),
            ),
          ),
          for (int i = 0; i < _items.length; i++)
            Positioned(
              left: 80,
              top: 180 + i * 115.0,
              child: _SideNavItemEntrance(
                index: i,
                open: open,
                child: _SideNavItem(
                  label: _items[i].$1,
                  iconAsset: _items[i].$2,
                  onTap: () {
                    ref.read(navigationProvider.notifier).goTo(_items[i].$3);
                    ref.read(sidebarOpenProvider.notifier).state = false;
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SideNavItemEntrance extends StatelessWidget {
  const _SideNavItemEntrance({
    required this.index,
    required this.open,
    required this.child,
  });

  final int index;
  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const step = 220;
    const delay = 60;
    final total = step + index * delay;
    return TweenAnimationBuilder<double>(
      key: ValueKey('sidebar-$open-$index'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) {
        final local = open
            ? ((t * total - index * delay) / step).clamp(0.0, 1.0)
            : 1.0;
        return Opacity(
          opacity: local,
          child: Transform.translate(
            offset: Offset((1 - local) * -26, 0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

class _SideNavItem extends StatelessWidget {
  const _SideNavItem({
    required this.label,
    required this.iconAsset,
    required this.onTap,
  });

  final String label;
  final String iconAsset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      sound: ClickSound.icon,
      onTap: onTap,
      child: SizedBox(
        width: 300,
        height: 105,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              child: _SidebarIconBox(iconAsset: iconAsset),
            ),
            Positioned(
              left: 120,
              top: 0,
              height: 105,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(label, style: AppTextStyles.sidebarLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarIconBox extends StatefulWidget {
  const _SidebarIconBox({required this.iconAsset});

  final String iconAsset;

  @override
  State<_SidebarIconBox> createState() => _SidebarIconBoxState();
}

class _SidebarIconBoxState extends State<_SidebarIconBox> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.05 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 105,
          height: 105,
          padding: const EdgeInsets.all(12),
          decoration:
              _hovered ? AppStyles.sidebarIconHover : AppStyles.sidebarIcon,
          child: Image.asset(widget.iconAsset, fit: BoxFit.contain),
        ),
      ),
    );
  }
}