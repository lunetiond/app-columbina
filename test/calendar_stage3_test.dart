import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:app_columbina/core/theme/app_colors.dart';
import 'package:app_columbina/core/theme/app_styles.dart';
import 'package:app_columbina/core/widgets/app_canvas.dart';
import 'package:app_columbina/features/calendar/agenda_model.dart';
import 'package:app_columbina/features/calendar/agenda_provider.dart';
import 'package:app_columbina/features/calendar/calendar_provider.dart';
import 'package:app_columbina/features/calendar/schedule_page.dart';
import 'package:app_columbina/features/calendar/widgets/month_grid.dart';
import 'package:app_columbina/features/calendar/widgets/month_year_picker.dart';
import 'package:app_columbina/features/calendar/widgets/schedule_row.dart';
import 'package:app_columbina/services/storage_service.dart';

void main() {
  group('MonthGrid arithmetic', () {
    test('februari kabisat 2028 : offset selasa, 29 hari, 5 baris', () {
      final month = DateTime(2028, 2);
      expect(MonthGrid.offsetFor(month), 2);
      expect(MonthGrid.daysInMonth(month), 29);
      expect(MonthGrid.rowCountFor(month), 5);
    });

    test('bulan 31 hari mulai sabtu (agustus 2026) : offset 6, 6 baris', () {
      final month = DateTime(2026, 8);
      expect(MonthGrid.offsetFor(month), 6);
      expect(MonthGrid.daysInMonth(month), 31);
      expect(MonthGrid.rowCountFor(month), 6);
    });

    test('februari 2026 mulai minggu : offset 0, 28 hari, 4 baris', () {
      final month = DateTime(2026, 2);
      expect(MonthGrid.offsetFor(month), 0);
      expect(MonthGrid.daysInMonth(month), 28);
      expect(MonthGrid.rowCountFor(month), 4);
    });

    test('januari 2026 mulai kamis : offset 4, 31 hari, 5 baris', () {
      final month = DateTime(2026, 1);
      expect(MonthGrid.offsetFor(month), 4);
      expect(MonthGrid.daysInMonth(month), 31);
      expect(MonthGrid.rowCountFor(month), 5);
    });
  });

  group('AgendaEntry', () {
    test('key yyyy-MM-dd padded + roundtrip', () {
      expect(AgendaEntry.keyFor(DateTime(2026, 3, 5)), '2026-03-05');
      expect(
        AgendaEntry.dateFromKey('2026-03-05'),
        DateTime(2026, 3, 5),
      );
    });

    test('normalize trim + potong maks 40', () {
      expect(AgendaEntry.normalize('  halo  '), 'halo');
      expect(AgendaEntry.normalize('a' * 45), 'a' * 40);
      expect(AgendaEntry.normalize('   '), '');
    });
  });

  group('AgendaNotifier tulis-through hive', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = Directory.systemTemp.createTempSync('columbina_agenda');
      Hive.init(tempDir.path);
      await Hive.openBox<String>(StorageService.agendasName);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      tempDir.deleteSync(recursive: true);
    });

    test('save persist + reload notifier baru (pulih restart)', () {
      final notifier = AgendaNotifier();
      addTearDown(notifier.dispose);
      notifier.save(DateTime(2026, 1, 14), 'My Birthday');
      expect(StorageService.agendas.get('2026-01-14'), 'My Birthday');
      final reloaded = AgendaNotifier();
      addTearDown(reloaded.dispose);
      expect(reloaded.textFor(DateTime(2026, 1, 14)), 'My Birthday');
    });

    test('teks kosong + save menghapus key', () {
      final notifier = AgendaNotifier();
      addTearDown(notifier.dispose);
      notifier.save(DateTime(2026, 1, 14), 'My Birthday');
      notifier.save(DateTime(2026, 1, 14), '   ');
      expect(StorageService.agendas.containsKey('2026-01-14'), isFalse);
      expect(notifier.state.containsKey('2026-01-14'), isFalse);
    });

    test('save memotong teks ke maks 40', () {
      final notifier = AgendaNotifier();
      addTearDown(notifier.dispose);
      notifier.save(DateTime(2026, 1, 14), 'b' * 45);
      expect(StorageService.agendas.get('2026-01-14'), 'b' * 40);
    });
  });

  group('MonthGrid widget', () {
    Future<void> pumpGrid(
      WidgetTester tester,
      DateTime month,
      Map<String, String> agendas, {
      ValueChanged<DateTime>? onTap,
    }) async {
      tester.view.physicalSize = const Size(1920, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            agendaProvider.overrideWith((ref) => AgendaNotifier.seeded(agendas)),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: MonthGrid(month: month, onTapDate: onTap ?? (_) {}),
            ),
          ),
        ),
      );
    }

    testWidgets('lingkaran hari ini outline & lingkaran agenda pink',
        (tester) async {
      final today = DateTime.now();
      final agendaDay = today.day == 1 ? 2 : 1;
      final month = DateTime(today.year, today.month);
      await pumpGrid(
        tester,
        month,
        {AgendaEntry.keyFor(DateTime(today.year, today.month, agendaDay)): 'x'},
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.decoration == AppStyles.todayCircle,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.decoration == AppStyles.agendaCircle,
        ),
        findsOneWidget,
      );
    });

    testWidgets('hari ini beragenda : hanya lingkaran pink (agenda menang)',
        (tester) async {
      final today = DateTime.now();
      await pumpGrid(
        tester,
        DateTime(today.year, today.month),
        {AgendaEntry.keyFor(today): 'x'},
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.decoration == AppStyles.todayCircle,
        ),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Container && w.decoration == AppStyles.agendaCircle,
        ),
        findsOneWidget,
      );
    });

    testWidgets('bulan 6 baris menampilkan seluruh 31 tanggal',
        (tester) async {
      await pumpGrid(tester, DateTime(2026, 8), {});
      expect(find.text('31'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('ketuk tanggal memanggil onTapDate dengan tanggal benar',
        (tester) async {
      DateTime? tapped;
      await pumpGrid(
        tester,
        DateTime(2026, 1),
        {},
        onTap: (date) => tapped = date,
      );
      await tester.tap(find.text('15'));
      expect(tapped, DateTime(2026, 1, 15));
    });
  });

  group('ScheduleRow widget', () {
    Future<void> pumpRow(
      WidgetTester tester, {
      bool isToday = false,
      String? agendaText,
      bool editing = false,
      VoidCallback? onTap,
      ValueChanged<String>? onSubmit,
    }) async {
      tester.view.physicalSize = const Size(1920, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScheduleRow(
              date: DateTime(2026, 1, 14),
              isToday: isToday,
              agendaText: agendaText,
              editing: editing,
              onTap: onTap ?? () {},
              onSubmit: onSubmit ?? (_) {},
            ),
          ),
        ),
      );
    }

    Color triColor(WidgetTester tester) => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<ScheduleTrianglePainter>()
        .single
        .color;

    testWidgets('segitiga : hari ini hijau, beragenda oranye, else ink85',
        (tester) async {
      await pumpRow(tester, isToday: true);
      expect(triColor(tester), AppColors.triToday);
      await pumpRow(tester, agendaText: 'My Birthday');
      expect(triColor(tester), AppColors.triAgenda);
      await pumpRow(tester);
      expect(triColor(tester), AppColors.ink85);
    });

    testWidgets('lingkaran pink hanya saat beragenda ; strip - saat kosong',
        (tester) async {
      await pumpRow(tester);
      expect(find.text('-'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.decoration == AppStyles.scheduleAgendaCircle,
        ),
        findsNothing,
      );
      await pumpRow(tester, agendaText: 'My Birthday');
      expect(find.text('-'), findsNothing);
      expect(find.text('My Birthday'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Container && w.decoration == AppStyles.scheduleAgendaCircle,
        ),
        findsOneWidget,
      );
    });

    testWidgets('editor inline autofocus maks 40, enter meneruskan teks',
        (tester) async {
      String? submitted;
      await pumpRow(
        tester,
        editing: true,
        onSubmit: (text) => submitted = text,
      );
      final field = find.byType(TextField);
      expect(field, findsOneWidget);
      expect(tester.widget<TextField>(field).autofocus, isTrue);
      await tester.enterText(field, 'c' * 45);
      expect(tester.widget<TextField>(field).controller!.text.length, 40);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      expect(submitted, 'c' * 40);
    });

    testWidgets('ketuk baris memanggil onTap', (tester) async {
      var tapped = false;
      await pumpRow(tester, onTap: () => tapped = true);
      await tester.tap(find.text('14'));
      expect(tapped, isTrue);
    });
  });

  group('MonthYearPicker widget', () {
    testWidgets('panah tahun, pilih bulan menutup, overlay batal, clamp 2100',
        (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(body: Stack(children: [MonthYearPicker()])),
          ),
        ),
      );
      final notifier = container.read(calendarProvider.notifier);
      final year = container.read(calendarProvider).month.year;

      await tester.tap(find.text('>'));
      await tester.pump();
      expect(container.read(calendarProvider).month.year, year + 1);
      expect(find.text('${year + 1}'), findsOneWidget);

      await tester.tap(find.text('Mar'));
      await tester.pump();
      expect(container.read(calendarProvider).month.month, 3);
      expect(container.read(calendarProvider).pickerOpen, isFalse);

      notifier.openPicker();
      await tester.pump();
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(container.read(calendarProvider).pickerOpen, isFalse);
      expect(container.read(calendarProvider).month.month, 3);

      notifier.selectMonth(2100, 5);
      notifier.openPicker();
      await tester.pump();
      await tester.tap(find.text('>'));
      await tester.pump();
      expect(container.read(calendarProvider).month.year, 2100);
    });

    testWidgets('panah tahun tetap kena klik di dalam kanvas berskala',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Scaffold(
              body: AppCanvas(
                child: Stack(children: [MonthYearPicker()]),
              ),
            ),
          ),
        ),
      );
      final year = container.read(calendarProvider).month.year;
      await tester.tapAt(tester.getCenter(find.text('>')));
      await tester.pump();
      expect(container.read(calendarProvider).month.year, year + 1);
      await tester.tapAt(tester.getCenter(find.text('<')));
      await tester.pump();
      expect(container.read(calendarProvider).month.year, year);
      await tester.tapAt(const Offset(5, 400));
      await tester.pump();
      expect(container.read(calendarProvider).pickerOpen, isFalse);
    });
  });

  group('SchedulePage widget', () {
    Future<ProviderContainer> pumpPage(
      WidgetTester tester,
      Map<String, String> agendas,
      DateTime focus,
    ) async {
      tester.view.physicalSize = const Size(1920, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final container = ProviderContainer(
        overrides: [
          agendaProvider.overrideWith((ref) => _MemoryAgendaNotifier(agendas)),
          scheduleFocusProvider.overrideWith((ref) => focus),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: SchedulePage())),
        ),
      );
      return container;
    }

    testWidgets('scroll awal ke tanggal fokus + seluruh tanggal bulan',
        (tester) async {
      final container = await pumpPage(tester, {}, DateTime(2026, 1, 20));
      final controller =
          tester.widget<ListView>(find.byType(ListView)).controller!;
      expect(controller.position.pixels, 19 * 134.0);
      expect(find.text('20'), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -4000));
      await tester.pumpAndSettle();
      expect(find.text('31'), findsOneWidget);
      expect(container.read(agendaProvider), isEmpty);
    });

    testWidgets('enter simpan agenda + indikator teks muncul',
        (tester) async {
      final container = await pumpPage(tester, {}, DateTime(2026, 1, 20));
      await tester.tap(find.text('21'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'My Birthday');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('My Birthday'), findsOneWidget);
      expect(
        container.read(agendaProvider)[AgendaEntry.keyFor(DateTime(2026, 1, 21))],
        'My Birthday',
      );
    });

    testWidgets('kosong + enter hapus agenda', (tester) async {
      final key = AgendaEntry.keyFor(DateTime(2026, 1, 20));
      final container = await pumpPage(
        tester,
        {key: 'My Birthday'},
        DateTime(2026, 1, 20),
      );
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(container.read(agendaProvider).containsKey(key), isFalse);
      expect(find.text('-'), findsWidgets);
    });

    testWidgets('klik luar kartu batal tanpa simpan', (tester) async {
      final container = await pumpPage(tester, {}, DateTime(2026, 1, 20));
      await tester.tap(find.text('21'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'Batal');
      await tester.tapAt(const Offset(10, 10));
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Batal'), findsNothing);
      expect(container.read(agendaProvider), isEmpty);
    });
  });
}

class _MemoryAgendaNotifier extends AgendaNotifier {
  _MemoryAgendaNotifier(super.initial) : super.seeded();

  @override
  void save(DateTime date, String raw) {
    final key = AgendaEntry.keyFor(date);
    final text = AgendaEntry.normalize(raw);
    state = text.isEmpty ? ({...state}..remove(key)) : {...state, key: text};
  }

  @override
  void delete(DateTime date) {
    final key = AgendaEntry.keyFor(date);
    state = {...state}..remove(key);
  }
}