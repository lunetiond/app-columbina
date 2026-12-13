import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/pixel_button.dart';
import '../quest_model.dart';

class QuestRow extends StatelessWidget {
  const QuestRow({
    super.key,
    required this.quest,
    required this.onDone,
    required this.onDelete,
    this.index = 0,
    this.exiting = false,
  });

  final Quest quest;
  final VoidCallback onDone;
  final VoidCallback onDelete;
  final int index;
  final bool exiting;

  @override
  Widget build(BuildContext context) {
    const step = 220;
    const delay = 35;
    final capped = index > 8 ? 8 : index;
    final total = step + capped * delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      builder: (context, t, child) {
        final local = ((t * total - capped * delay) / step).clamp(0.0, 1.0);
        return Opacity(
          opacity: local * (exiting ? 0 : 1),
          child: Transform.translate(
            offset: Offset(0, (1 - local) * -14),
            child: AnimatedScale(
              scale: exiting ? 0.94 : 1,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: child,
            ),
          ),
        );
      },
      child: _QuestRowBody(
        quest: quest,
        onDone: onDone,
        onDelete: onDelete,
      ),
    );
  }
}

class _QuestRowBody extends StatefulWidget {
  const _QuestRowBody({
    required this.quest,
    required this.onDone,
    required this.onDelete,
  });

  final Quest quest;
  final VoidCallback onDone;
  final VoidCallback onDelete;

  @override
  State<_QuestRowBody> createState() => _QuestRowBodyState();
}

class _QuestRowBodyState extends State<_QuestRowBody> {
  late bool _okVisible;
  bool _okShrinking = false;

  @override
  void initState() {
    super.initState();
    _okVisible = !widget.quest.isDone;
  }

  @override
  void didUpdateWidget(_QuestRowBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.quest.isDone && widget.quest.isDone && _okVisible) {
      setState(() => _okShrinking = true);
      Future.delayed(const Duration(milliseconds: 220), () {
        if (mounted) {
          setState(() {
            _okShrinking = false;
            _okVisible = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final quest = widget.quest;
    return Container(
      width: 835,
      height: 125,
      decoration: AppStyles.questRow,
      child: Stack(
        children: [
          Positioned(
            left: 13,
            top: 52,
            width: 458,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '• ${quest.title}',
                style: quest.isDone
                    ? AppTextStyles.questTextDone
                    : AppTextStyles.questText,
                maxLines: 1,
                softWrap: false,
              ),
            ),
          ),
          if (_okVisible)
            Positioned(
              left: 613,
              top: 35,
              child: AnimatedScale(
                scale: _okShrinking ? 0.25 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                child: IgnorePointer(
                  ignoring: _okShrinking,
                  child: PixelButton.ok(onPressed: widget.onDone),
                ),
              ),
            ),
          Positioned(
            left: 699,
            top: 35,
            child: PixelButton.dell(onPressed: widget.onDelete),
          ),
        ],
      ),
    );
  }
}
