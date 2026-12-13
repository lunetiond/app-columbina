import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_styles.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/pressable.dart';
import '../../../services/audio_service.dart';
import '../agenda_model.dart';

class ScheduleRow extends StatefulWidget {
  const ScheduleRow({
    super.key,
    required this.date,
    required this.isToday,
    required this.editing,
    required this.onTap,
    required this.onSubmit,
    this.agendaText,
  });

  final DateTime date;
  final bool isToday;
  final bool editing;
  final VoidCallback onTap;
  final ValueChanged<String> onSubmit;
  final String? agendaText;

  static const double rowWidth = 1345;
  static const double rowHeight = 134;
  static const double circleSize = 115;
  static const double textWidth = 1027;

  @override
  State<ScheduleRow> createState() => _ScheduleRowState();
}

class _ScheduleRowState extends State<ScheduleRow> {
  TextEditingController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.editing) _createController();
  }

  @override
  void didUpdateWidget(ScheduleRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.editing && _controller == null) {
      _createController();
    } else if (!widget.editing && _controller != null) {
      _controller!.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _createController() {
    _controller = TextEditingController(text: widget.agendaText ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final hasAgenda = (widget.agendaText ?? '').isNotEmpty;
    final triColor = widget.isToday
        ? AppColors.triToday
        : hasAgenda
            ? AppColors.triAgenda
            : AppColors.ink85;
    return SizedBox(
      width: ScheduleRow.rowWidth,
      height: ScheduleRow.rowHeight,
      child: Pressable(
        behavior: HitTestBehavior.opaque,
        animate: !widget.editing,
        sound: widget.editing ? null : ClickSound.panel,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: widget.editing ? AppColors.track : const Color(0x00000000),
          child: Stack(
          children: [
            if (hasAgenda)
              Positioned(
                left: 34,
                top: 10,
                child: Container(
                  width: ScheduleRow.circleSize,
                  height: ScheduleRow.circleSize,
                  decoration: AppStyles.scheduleAgendaCircle,
                ),
              ),
            Positioned(
              left: 34,
              top: 43,
              width: ScheduleRow.circleSize,
              child: Text(
                '${widget.date.day}',
                style: AppTextStyles.scheduleDateNumber,
                textAlign: TextAlign.center,
              ),
            ),
            Positioned(
              left: 170,
              top: 55,
              child: CustomPaint(
                size: const Size(40, 30),
                painter: ScheduleTrianglePainter(triColor),
              ),
            ),
            Positioned(
              left: 217,
              top: 90,
              child: Container(width: 1043, height: 2, color: AppColors.line),
            ),
            if (widget.editing)
              Positioned(
                left: 233,
                top: 50,
                width: ScheduleRow.textWidth,
                height: 40,
                child: _editor(),
              )
            else if (hasAgenda)
              Positioned(
                left: 233,
                top: 50,
                width: ScheduleRow.textWidth,
                height: 40,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(widget.agendaText!, style: AppTextStyles.agendaText),
                ),
              )
            else
              const Positioned(
                left: 217,
                top: 58,
                child: Text('-', style: AppTextStyles.scheduleDash),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _editor() {
    return TextField(
      enableInteractiveSelection: false,
      controller: _controller,
      autofocus: true,
      maxLength: AgendaEntry.maxLength,
      maxLines: 1,
      style: AppTextStyles.agendaText,
      cursorColor: AppColors.ink,
      textInputAction: TextInputAction.done,
      onSubmitted: widget.onSubmit,
      buildCounter: (
        _, {
        required int currentLength,
        required bool isFocused,
        int? maxLength,
      }) =>
          const SizedBox.shrink(),
      decoration: const InputDecoration(
        isDense: true,
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}

class ScheduleTrianglePainter extends CustomPainter {
  const ScheduleTrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height)
      ..lineTo(size.width, size.height / 2)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(ScheduleTrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}