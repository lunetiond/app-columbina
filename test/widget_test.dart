import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_columbina/core/widgets/app_canvas.dart';

void main() {
  testWidgets('app canvas scales the fixed design space with contain fit',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AppCanvas(child: SizedBox.expand())),
    );

    expect(find.byType(AppCanvas), findsOneWidget);
    final fittedBox = tester.widget<FittedBox>(find.byType(FittedBox));
    expect(fittedBox.fit, BoxFit.fill);
    final sizedBox = tester.widget<SizedBox>(
      find.descendant(of: find.byType(FittedBox), matching: find.byType(SizedBox)).first,
    );
    expect(sizedBox.width, AppCanvas.canvasWidth);
    expect(sizedBox.height, AppCanvas.canvasHeight);
  });
}