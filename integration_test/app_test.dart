import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:kebiasaanku/auth_gate.dart';
import 'package:kebiasaanku/pages/dashboard_page.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import 'package:kebiasaanku/storage/local_store.dart';

Finder verticalScrollable() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable &&
        widget.axisDirection == AxisDirection.down,
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Alur tambah, detail, centang, restart state SQLite, hapus',
    (tester) async {
      final store = LocalStore();

      final owner =
          'integration-${DateTime.now().microsecondsSinceEpoch}';

      final state = HabitState(store);
      final theme = ThemeState();

      try {
        await state.openLocal(owner, seed: false);

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<HabitState>.value(
                value: state,
              ),
              ChangeNotifierProvider<ThemeState>.value(
                value: theme,
              ),
            ],
            child: const KebiasaanKuFrame(
              home: Scaffold(
                body: HabitsPage(),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // 1. Menambahkan kebiasaan.
        await tester.tap(
          find.text('+  Tambah kebiasaan'),
        );

        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField),
          'Habit integrasi',
        );

        FocusManager.instance.primaryFocus?.unfocus();

        await tester.pumpAndSettle();

        final save = find.text('Simpan kebiasaan');

        await tester.ensureVisible(save);
        await tester.pumpAndSettle();

        await tester.tap(save);

        for (var i = 0;
            i < 40 && state.habits.isEmpty;
            i++) {
          await tester.pump(
            const Duration(milliseconds: 100),
          );
        }

        await tester.pumpAndSettle();

        expect(state.habits.length, 1);
        expect(
          state.habits.single.name,
          'Habit integrasi',
        );

        // 2. Membuka detail kebiasaan.
        await tester.tap(
          find.text('Habit integrasi'),
        );

        await tester.pumpAndSettle();

        expect(
          find.text('Detail kebiasaan'),
          findsOneWidget,
        );

        // 3. Menandai kebiasaan selesai.
        final check = find.text(
          'Tandai selesai hari ini',
        );

        await tester.scrollUntilVisible(
          check,
          140,
          scrollable: verticalScrollable(),
        );

        await tester.pumpAndSettle();
        await tester.tap(check);

        for (var i = 0;
            i < 40 &&
                !state.isDone(
                  state.habits.single.id,
                  state.today,
                );
            i++) {
          await tester.pump(
            const Duration(milliseconds: 100),
          );
        }

        await tester.pumpAndSettle();

        final id = state.habits.single.id;

        expect(
          state.isDone(id, state.today),
          isTrue,
        );

        // 4. Memastikan data tersimpan pada SQLite.
        final reopened = HabitState(LocalStore());

        try {
          await reopened.openLocal(
            owner,
            seed: false,
          );

          expect(reopened.habits.single.id, id);

          expect(
            reopened.isDone(id, reopened.today),
            isTrue,
          );
        } finally {
          reopened.dispose();
        }

        // 5. Menghapus kebiasaan.
        final remove = find.text('Hapus kebiasaan');

        await tester.scrollUntilVisible(
          remove,
          140,
          scrollable: verticalScrollable(),
        );

        await tester.pumpAndSettle();
        await tester.tap(remove);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Hapus'));

        for (var i = 0;
            i < 40 && state.habits.isNotEmpty;
            i++) {
          await tester.pump(
            const Duration(milliseconds: 100),
          );
        }

        await tester.pumpAndSettle();

        expect(state.habits, isEmpty);
        expect(await store.logs(owner), isEmpty);

        // 6. Memastikan antrean sinkronisasi tersedia.
        expect(
          (await store.pendingCloud(owner)).any(
            (r) => r['recordKey'] == 'h_$id',
          ),
          isTrue,
        );
      } finally {
        await tester.pumpWidget(
          const SizedBox(),
        );

        final db = await store.database;

        for (final table in [
          'daily_logs',
          'habits',
          'cloud_rows',
          'post_queue',
          'profiles',
        ]) {
          await db.delete(
            table,
            where: 'owner = ?',
            whereArgs: [owner],
          );
        }

        state.dispose();
        theme.dispose();
      }
    },
  );
}