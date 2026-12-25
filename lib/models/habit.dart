class Habit {
  const Habit(
      {required this.id,
      required this.name,
      required this.target,
      required this.reminder,
      this.category = 'Belajar',
      this.updatedAt = 0,
      this.offsetMinutes = 480});
  final String id, name, reminder, category;
  final int target, updatedAt, offsetMinutes;

  factory Habit.fromJson(Map<String, dynamic> map) => Habit(
        id: map['id'] as String,
        name: map['name'] as String,
        target: (map['target'] as num).toInt(),
        reminder: map['reminder'] as String,
        category: map['category'] as String? ?? 'Belajar',
        updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
        offsetMinutes: (map['offsetMinutes'] as num?)?.toInt() ?? 480,
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'target': target,
        'reminder': reminder,
        'category': category,
        'updatedAt': updatedAt,
        'offsetMinutes': offsetMinutes,
      };
  Habit copyWith(
          {String? name,
          int? target,
          String? reminder,
          String? category,
          int? updatedAt,
          int? offsetMinutes}) =>
      Habit(
          id: id,
          name: name ?? this.name,
          target: target ?? this.target,
          reminder: reminder ?? this.reminder,
          category: category ?? this.category,
          updatedAt: updatedAt ?? this.updatedAt,
          offsetMinutes: offsetMinutes ?? this.offsetMinutes);
}

class DailyLog {
  const DailyLog(
      {required this.habitId,
      required this.date,
      required this.done,
      required this.updatedAt});
  final String habitId, date;
  final bool done;
  final int updatedAt;
  String get id => '${habitId}_$date';
  factory DailyLog.fromJson(Map<String, dynamic> map) => DailyLog(
        habitId: map['habitId'] as String,
        date: map['date'] as String,
        done: map['done'] == true || map['done'] == 1,
        updatedAt: (map['updatedAt'] as num?)?.toInt() ?? 0,
      );
  Map<String, dynamic> toJson() =>
      {'habitId': habitId, 'date': date, 'done': done, 'updatedAt': updatedAt};
}
