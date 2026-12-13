import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:app_columbina/features/reminder/widgets/reminder_card.dart';

void main() {
  testWidgets('kartu reminder awal menampilkan 00:00', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 712,
              height: 850,
              child: ReminderCard(),
            ),
          ),
        ),
      ),
    );
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('01:00'), findsNothing);
  });
}