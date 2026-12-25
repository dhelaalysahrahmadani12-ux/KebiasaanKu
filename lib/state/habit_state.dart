import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../utils/habit_stats.dart';
import '../storage/local_store.dart';

/// Provider membaca dan menulis SQLite sebelum memperbarui UI.
class HabitState extends ChangeNotifier {
  HabitState([this.store]);
  final LocalStore? store;
  bool _disposed = false;
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  String? _owner;
  bool busy = false;
  VoidCallback? onLocalChange;
  Future<void> reloadLocal([Future<void> Function()? merge]) async {
    final owner = _owner;
    if (owner == null || store == null || busy) return;
    busy = true;
    notifyListeners();
    try {
      if (merge != null) await merge();
      final habits = await store!.habits(owner),
          logs = await store!.logs(owner);
      if (_owner != owner) return;
      _habits
        ..clear()
        ..addAll(habits);
      _logs
        ..clear()
        ..addEntries(logs.map((l) => MapEntry(l.id, l)));
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> openLocal(String owner, {required bool seed}) async {
    if (store == null) {
      openPreview(seed: seed);
      return;
    }
    _owner = null;
    openPreview(seed: seed);
    await store!.initialize(owner, _habits, _logs.values.toList());
    final habits = await store!.habits(owner), logs = await store!.logs(owner);
    _habits
      ..clear()
      ..addAll(habits);
    _logs
      ..clear()
      ..addEntries(logs.map((l) => MapEntry(l.id, l)));
    _owner = owner;
    notifyListeners();
  }

  void closeLocal() {
    _owner = null;
    openPreview(seed: false);
  }

  Future<void> _change(Future<void> Function() operation) async {
    if (busy) throw StateError('Operasi masih berlangsung');
    busy = true;
    notifyListeners();
    try {
      await operation();
      onLocalChange?.call();
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  final List<Habit> _habits = [];
  final Map<String, DailyLog> _logs = {};
  int _lastId = 0;
  DateTime _selectedDate = dayOnly(DateTime.now());
  List<Habit> get habits => List.unmodifiable(_habits);
  List<DailyLog> get logs => List.unmodifiable(_logs.values);
  DateTime get selectedDate => _selectedDate;
  DateTime get today => dayOnly(DateTime.now());

  void openPreview({required bool seed}) {
    _habits.clear();
    _logs.clear();
    _selectedDate = today;
    if (seed) {
      _habits.addAll(const [
        Habit(
            id: 'demo-1',
            name: 'Membaca 10 halaman',
            target: 5,
            reminder: '07:00',
            category: 'Belajar'),
        Habit(
            id: 'demo-2',
            name: 'Jalan kaki 20 menit',
            target: 5,
            reminder: '16:30',
            category: 'Olahraga'),
        Habit(
            id: 'demo-3',
            name: 'Tidur tepat waktu',
            target: 5,
            reminder: '22:00',
            category: 'Tidur'),
        Habit(
            id: 'demo-4',
            name: 'Minum air putih',
            target: 5,
            reminder: '08:00',
            category: 'Lainnya'),
      ]);
      // Fixture ilustratif berdasarkan tanggal saat ini, tidak mengisi masa depan.
      for (var d = 4; d >= 0; d--) {
        final date = shiftDay(today, -d);
        for (var i = 0; i < _habits.length; i++) {
          final done = d == 0 ? i != 2 : (d + i) % 4 != 0;
          if (done) _writeLog(_habits[i].id, date, true);
        }
      }
    }
    notifyListeners();
  }

  Habit? byId(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  String newId() =>
      'habit-${DateTime.now().microsecondsSinceEpoch}-${_lastId++}';

  void selectDate(DateTime date) {
    final value = dayOnly(date);
    if (value.isAfter(today)) return;
    _selectedDate = value;
    notifyListeners();
  }

  Future<void> save(Habit habit) => _change(() async {
        if (habit.name.trim().isEmpty || habit.target < 1 || habit.target > 7) {
          throw ArgumentError('Habit tidak valid');
        }
        final h = habit.copyWith(
          name: habit.name.trim(),
          updatedAt: DateTime.now().microsecondsSinceEpoch,
          offsetMinutes: DateTime.now().timeZoneOffset.inMinutes,
        );
        if (store != null && _owner != null) await store!.saveHabit(_owner!, h);
        final at = _habits.indexWhere((item) => item.id == h.id);
        if (at == -1) {
          _habits.add(h);
        } else {
          _habits[at] = h;
        }
        notifyListeners();
      });

  Future<void> remove(String id) => _change(() async {
        if (store != null && _owner != null) {
          await store!.deleteHabit(_owner!, id);
        }
        _habits.removeWhere((h) => h.id == id);
        _logs.removeWhere((_, log) => log.habitId == id);
        notifyListeners();
      });

  bool isDone(String id, DateTime date) =>
      _logs['${id}_${dateKey(date)}']?.done ?? false;

  int completed(DateTime date) =>
      _habits.where((h) => isDone(h.id, date)).length;

  void _writeLog(String id, DateTime date, bool done) {
    final log = DailyLog(
        habitId: id,
        date: dateKey(date),
        done: done,
        updatedAt: DateTime.now().microsecondsSinceEpoch);
    _logs[log.id] = log;
  }

  Future<void> toggle(String id, DateTime date) => _change(() async {
        if (dayOnly(date).isAfter(today) || byId(id) == null) return;
        final log = DailyLog(
            habitId: id,
            date: dateKey(date),
            done: !isDone(id, date),
            updatedAt: DateTime.now().microsecondsSinceEpoch);
        if (store != null && _owner != null) await store!.saveLog(_owner!, log);
        _logs[log.id] = log;
        notifyListeners();
      });
}
