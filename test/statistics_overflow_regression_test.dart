import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/pages/statistics_page.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/widgets/warm_theme.dart';

void main() {
  testWidgets('Tallest statistics bar fits at enlarged text size',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = HabitState()..openPreview(seed: false);
    await state.save(const Habit(
        id: 'sample', name: 'Tidur tepat waktu', target: 7, reminder: '22:00'));
    await state.toggle('sample', state.today);
    await tester.pumpWidget(ChangeNotifierProvider<HabitState>.value(
      value: state,
      child: MaterialApp(
          theme: WarmPalette.light.theme,
          builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(1.3)),
                child: child!,
              ),
          home: const Scaffold(body: StatisticsPage())),
    ));
    await tester.pumpAndSettle();
    expect(find.text('14%'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    state.dispose();
  });
}
