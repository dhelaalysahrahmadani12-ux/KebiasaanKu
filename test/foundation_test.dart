import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import 'package:kebiasaanku/utils/habit_stats.dart';
import 'package:kebiasaanku/utils/validators.dart';

const example =
    Habit(id: 'test', name: 'Belajar', target: 5, reminder: '07:00');
void main() {
  test('Model Habit JSON round-trip', () {
    final h = Habit.fromJson(example.toJson());
    expect(h.name, 'Belajar');
    expect(h.target, 5);
  });
  test('Email validasi menolak kosong', () {
    expect(validateEmail(''), isNotNull);
    expect(validateEmail('demo@example.com'), isNull);
  });
  test('Validasi kata sandi minimum enam karakter', () {
    expect(validatePassword('12345'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });
  test('Tema berubah melalui ChangeNotifier', () async {
    final state = ThemeState();
    var notices = 0;
    state.addListener(() => notices++);
    await state.setDark(true);
    expect(state.dark, true);
    expect(notices, 1);
    state.dispose();
  });
  test('Tambah/edit/hapus kebiasaan', () async {
    final state = HabitState();
    state.openPreview(seed: false);
    await state.save(example);
    expect(state.habits.length, 1);
    await state.save(example.copyWith(name: 'Membaca'));
    expect(state.habits.single.name, 'Membaca');
    await state.remove(example.id);
    expect(state.habits, isEmpty);
    state.dispose();
  });
  test('Centang dan batalkan centang pada hari ini', () async {
    final state = HabitState();
    state.openPreview(seed: false);
    await state.save(example);
    await state.toggle(example.id, state.today);
    expect(state.isDone(example.id, state.today), true);
    await state.toggle(example.id, state.today);
    expect(state.isDone(example.id, state.today), false);
    state.dispose();
  });
  test('State menolak centang pada masa depan', () async {
    final state = HabitState();
    state.openPreview(seed: false);
    await state.save(example);
    final tomorrow = shiftDay(state.today, 1);
    await state.toggle(example.id, tomorrow);
    expect(state.isDone(example.id, tomorrow), false);
    state.dispose();
  });
  test('Streak dan hitungan minggu kalender', () {
    final logs = [
      const DailyLog(
          habitId: 'test', date: '2026-12-21', done: true, updatedAt: 1),
      const DailyLog(
          habitId: 'test', date: '2026-12-22', done: true, updatedAt: 2),
    ];
    final date = DateTime(2026, 12, 22);
    expect(currentStreak('test', logs, date), 2);
    expect(weeklyCount('test', logs, date), 2);
  });
}
