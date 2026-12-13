import 'package:app_columbina/core/widgets/pressable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  AnimatedScale scaleOf(WidgetTester tester) =>
      tester.widget<AnimatedScale>(find.byType(AnimatedScale));

  testWidgets('tap-down scales down and tap-up restores then fires onTap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        Pressable(
          onTap: () => taps++,
          child: Container(
            width: 100,
            height: 40,
            color: const Color(0xFFFF00FF),
          ),
        ),
      ),
    );

    expect(scaleOf(tester).scale, 1.0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(scaleOf(tester).scale, 0.95);

    await gesture.up();
    await tester.pump();
    expect(scaleOf(tester).scale, 1.0);
    expect(taps, 1);
  });

  testWidgets('pointer cancel restores scale without firing onTap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        Pressable(
          onTap: () => taps++,
          child: Container(
            width: 100,
            height: 40,
            color: const Color(0xFFFF00FF),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(scaleOf(tester).scale, 0.95);

    await gesture.cancel();
    await tester.pump();
    expect(scaleOf(tester).scale, 1.0);
    expect(taps, 0);
  });

  testWidgets('hover scales up only when hoverScale is provided', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Pressable(
          onTap: () {},
          hoverScale: 1.05,
          child: Container(
            width: 100,
            height: 100,
            color: const Color(0xFFFF00FF),
          ),
        ),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();

    await gesture.moveTo(tester.getCenter(find.byType(Pressable)));
    await tester.pump();
    expect(scaleOf(tester).scale, 1.05);

    await gesture.moveTo(const Offset(1, 1));
    await tester.pump();
    expect(scaleOf(tester).scale, 1.0);
  });

  testWidgets('animate false keeps scale at 1 while pressed', (tester) async {
    await tester.pumpWidget(
      wrap(
        Pressable(
          onTap: () {},
          animate: false,
          child: Container(
            width: 100,
            height: 40,
            color: const Color(0xFFFF00FF),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(scaleOf(tester).scale, 1.0);

    await gesture.up();
    await tester.pump();
  });

  testWidgets('null onTap is disabled: no scale change and no tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        Pressable(
          onTap: null,
          child: Container(
            width: 100,
            height: 40,
            color: const Color(0xFFFF00FF),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(Pressable)),
    );
    await tester.pump();
    expect(scaleOf(tester).scale, 1.0);
    await gesture.up();
    await tester.pump();
    expect(scaleOf(tester).scale, 1.0);
  });
}
