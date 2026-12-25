import '../models/habit.dart';

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime shiftDay(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime mondayOf(DateTime d) => shiftDay(dayOnly(d), 1 - d.weekday);
Set<String> completedDates(String id, Iterable<DailyLog> logs) =>
    logs.where((l) => l.habitId == id && l.done).map((l) => l.date).toSet();
int currentStreak(String id, Iterable<DailyLog> logs, DateTime today) {
  final dates = completedDates(id, logs);
  var cursor = dayOnly(today);
  if (!dates.contains(dateKey(cursor))) cursor = shiftDay(cursor, -1);
  var count = 0;
  while (dates.contains(dateKey(cursor))) {
    count++;
    cursor = shiftDay(cursor, -1);
  }
  return count;
}

int weeklyCount(String id, Iterable<DailyLog> logs, DateTime today) {
  final dates = completedDates(id, logs);
  final start = mondayOf(today);
  return List.generate(today.weekday, (i) => dateKey(shiftDay(start, i)))
      .where(dates.contains)
      .length;
}

double targetProgress(Habit habit, Iterable<DailyLog> logs, DateTime now) =>
    (weeklyCount(habit.id, logs, now) / habit.target)
        .clamp(0.0, 1.0)
        .toDouble();
