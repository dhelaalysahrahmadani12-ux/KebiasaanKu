import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:kebiasaanku/auth_gate.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import 'package:kebiasaanku/pages/dashboard_page.dart';
import 'package:kebiasaanku/pages/habit_form_page.dart';
import 'package:kebiasaanku/pages/statistics_page.dart';

Widget harness(
  HabitState state,
  ThemeState theme,
  Widget page,
) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<HabitState>.value(
        value: state,
      ),
      ChangeNotifierProvider<ThemeState>.value(
        value: theme,
      ),
    ],
    child: KebiasaanKuFrame(home: page),
  );
}

Finder verticalScrollable() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.down,
  );
}

void main() {
  const habit = Habit(
    id: 'sample',
    name: 'Membaca buku',
    target: 5,
    reminder: '07:00',
  );

  late HabitState state;
  late ThemeState theme;

  setUp(() {
    state = HabitState();
    state.openPreview(seed: false);
    theme = ThemeState();
  });

  tearDown(() {
    state.dispose();
    theme.dispose();
  });

  // TEST 1: Validasi formulir kosong.
  testWidgets(
    'Form menolak nama kosong',
    (tester) async {
      await tester.pumpWidget(
        harness(
          state,
          theme,
          const HabitFormPage(),
        ),
      );

      await tester.pumpAndSettle();

      final button = find.text('Simpan kebiasaan');

      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pumpAndSettle();

      final validation = find.text(
        'Nama kebiasaan wajib diisi',
      );

      expect(validation, findsOneWidget);

      await tester.ensureVisible(validation);
      await tester.pumpAndSettle();

      expect(state.habits, isEmpty);
    },
  );

  // TEST 2: Navigasi dan perubahan state kebiasaan.
  testWidgets(
    'Navigasi daftar-form-detail dengan state yang sama',
    (tester) async {
      await tester.pumpWidget(
        harness(
          state,
          theme,
          const Scaffold(
            body: HabitsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(
        find.text('+  Tambah kebiasaan'),
      );

      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField),
        'Membaca buku',
      );

      FocusManager.instance.primaryFocus?.unfocus();

      await tester.pumpAndSettle();

      final button = find.text('Simpan kebiasaan');

      await tester.ensureVisible(button);
      await tester.pumpAndSettle();

      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(state.habits.length, 1);
      expect(state.habits.single.name, 'Membaca buku');

      await tester.tap(
        find.text('Membaca buku'),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Detail kebiasaan'),
        findsOneWidget,
      );

      final check = find.text(
        'Tandai selesai hari ini',
      );

      await tester.scrollUntilVisible(
        check,
        120,
        scrollable: verticalScrollable(),
      );

      await tester.pumpAndSettle();

      await tester.tap(check);
      await tester.pumpAndSettle();

      expect(
        state.isDone(
          state.habits.single.id,
          state.today,
        ),
        isTrue,
      );
    },
  );

  // TEST 3: Statistik dan mode gelap.
  testWidgets(
    'Statistik menampilkan target dan mengikuti mode gelap',
    (tester) async {
      await state.save(habit);
      await state.toggle(habit.id, state.today);

      await tester.pumpWidget(
        harness(
          state,
          theme,
          const Scaffold(
            body: StatisticsPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('20%'),
        findsOneWidget,
      );

      await theme.setDark(true);
      await tester.pumpAndSettle();

      expect(
        Theme.of(
          tester.element(
            find.byType(StatisticsPage),
          ),
        ).brightness,
        Brightness.dark,
      );
    },
  );
}
