import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_text_styles.dart';

class TimeWheel extends StatefulWidget {
  const TimeWheel({
    super.key,
    required this.itemCount,
    required this.initialValue,
    required this.onChanged,
    this.width = 240,
    this.height = 700,
  });

  final int itemCount;
  final int initialValue;
  final ValueChanged<int> onChanged;
  final double width;
  final double height;

  @override
  State<TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<TimeWheel> {
  static const int _loops = 1000;
  static const double _itemExtent = 91;

  late final FixedExtentScrollController _controller;
  late final int _virtualCount = widget.itemCount * _loops;
  late final int _initialItem =
      widget.itemCount * (_loops ~/ 2) + widget.initialValue;
  int _lastReported = -1;

  @override
  void initState() {
    super.initState();
    _lastReported = widget.initialValue;
    _controller = FixedExtentScrollController(initialItem: _initialItem);
    _controller.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final value = _controller.selectedItem % widget.itemCount;
    if (value == _lastReported) return;
    _lastReported = value;
    widget.onChanged(value);
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final selected =
              _controller.hasClients ? _controller.selectedItem : _initialItem;
          return ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: _itemExtent,
            squeeze: 1,
            diameterRatio: 100,
            useMagnifier: false,
            overAndUnderCenterOpacity: 1,
            physics: const FixedExtentScrollPhysics(),
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: _virtualCount,
              builder: (context, index) {
                final value = index % widget.itemCount;
                final isSelected = index == selected;
                return GestureDetector(
                  onTap: () => _controller.animateToItem(
                    index,
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOut,
                  ),
                  child: Center(
                    child: Text(
                      value.toString().padLeft(2, '0'),
                      style: isSelected
                          ? AppTextStyles.wheelSelected
                          : AppTextStyles.wheelNeighbor,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
