import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_columbina/features/quest/quest_model.dart';
import 'package:app_columbina/features/quest/widgets/quest_row.dart';

void main() {
  final quest = Quest(
    id: '1',
    title: 'Test',
    isDone: false,
    createdAt: DateTime.now(),
  );

  Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('undone row shows OK and DELL', (tester) async {
    await tester.pumpWidget(wrap(QuestRow(
      quest: quest,
      onDone: () {},
      onDelete: () {},
    )));
    expect(find.text('OK'), findsOneWidget);
    expect(find.text('DELL'), findsOneWidget);
  });

  testWidgets('done row hides OK, keeps DELL, applies strikethrough',
      (tester) async {
    await tester.pumpWidget(wrap(QuestRow(
      quest: quest.copyWith(isDone: true),
      onDone: () {},
      onDelete: () {},
    )));
    expect(find.text('OK'), findsNothing);
    expect(find.text('DELL'), findsOneWidget);
    final text = tester.widget<Text>(find.text('• Test'));
    expect(text.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('tapping OK invokes onDone', (tester) async {
    var done = false;
    await tester.pumpWidget(wrap(QuestRow(
      quest: quest,
      onDone: () => done = true,
      onDelete: () {},
    )));
    await tester.tap(find.text('OK'));
    expect(done, isTrue);
  });

  testWidgets('tapping DELL invokes onDelete', (tester) async {
    var deleted = false;
    await tester.pumpWidget(wrap(QuestRow(
      quest: quest,
      onDone: () {},
      onDelete: () => deleted = true,
    )));
    await tester.tap(find.text('DELL'));
    expect(deleted, isTrue);
  });
}