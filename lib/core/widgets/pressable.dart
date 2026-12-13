import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/audio_service.dart';

class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.sound = ClickSound.panel,
    this.pressScale = 0.95,
    this.hoverScale,
    this.duration = const Duration(milliseconds: 100),
    this.behavior = HitTestBehavior.deferToChild,
    this.animate = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final ClickSound? sound;
  final double pressScale;
  final double? hoverScale;
  final Duration duration;
  final HitTestBehavior behavior;

  final bool animate;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool pressed) {
    if (!widget.animate || _pressed == pressed) return;
    setState(() => _pressed = pressed);
  }

  void _setHovered(bool hovered) {
    if (widget.hoverScale == null || _hovered == hovered) return;
    setState(() => _hovered = hovered);
  }

  double get _scale {
    if (!widget.animate || widget.onTap == null) return 1;
    if (_pressed) return widget.pressScale;
    if (_hovered && widget.hoverScale != null) return widget.hoverScale!;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final enabled = widget.onTap != null;
    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => _setHovered(true),
      onExit: (_) => _setHovered(false),
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: GestureDetector(
          behavior: widget.behavior,
          onTap: enabled
              ? () {
                  final sound = widget.sound;
                  if (sound != null) AudioService.playClick(sound);
                  widget.onTap!();
                }
              : null,
          child: AnimatedScale(
            scale: reduceMotion ? 1 : _scale,
            duration: reduceMotion ? Duration.zero : widget.duration,
            curve: Curves.easeOutBack,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
