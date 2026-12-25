import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/habit.dart';

class LocalStore {
  Future<Database>? _opening;
  Future<Database> get database => _opening ??= _open();
  Future<Database> _open() async {
    return openDatabase(p.join(await getDatabasesPath(), 'kebiasaanku.db'),
        version: 2, onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) await _createCloud(db);
    }, onConfigure: (db) async {
      await db.execute('PRAGMA foreign_keys = ON');
    }, onCreate: (db, version) async {
      await db.execute('CREATE TABLE profiles(owner TEXT PRIMARY KEY)');
      await db.execute(
          'CREATE TABLE habits(owner TEXT NOT NULL,id TEXT NOT NULL,name TEXT NOT NULL,target INTEGER NOT NULL,reminder TEXT NOT NULL,category TEXT NOT NULL,updatedAt INTEGER NOT NULL,offsetMinutes INTEGER NOT NULL,PRIMARY KEY(owner,id))');
      await db.execute(
          'CREATE TABLE daily_logs(owner TEXT NOT NULL,habitId TEXT NOT NULL,date TEXT NOT NULL,done INTEGER NOT NULL,updatedAt INTEGER NOT NULL,PRIMARY KEY(owner,habitId,date),FOREIGN KEY(owner,habitId) REFERENCES habits(owner,id) ON DELETE CASCADE)');
      await db.execute(
          'CREATE TABLE post_queue(id INTEGER PRIMARY KEY AUTOINCREMENT,owner TEXT NOT NULL,createdAt INTEGER NOT NULL)');
      await _createCloud(db);
    });
  }

  Future<void> _createCloud(DatabaseExecutor db) async {
    await db.execute(
        'CREATE TABLE cloud_rows(owner TEXT NOT NULL,recordKey TEXT NOT NULL,revision INTEGER NOT NULL,payload TEXT NOT NULL,dirty INTEGER NOT NULL,PRIMARY KEY(owner,recordKey))');
  }

  Future<void> _record(
      DatabaseExecutor db, String owner, String key, Map<String, dynamic> data,
      {required bool dirty}) async {
    await db.insert(
        'cloud_rows',
        {
          'owner': owner,
          'recordKey': key,
          'revision': data['revision'],
          'payload': jsonEncode(data),
          'dirty': dirty ? 1 : 0
        },
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> pendingCloud(String owner) async =>
      (await database).query('cloud_rows',
          where: 'owner = ? AND dirty = 1',
          whereArgs: [owner],
          orderBy: 'revision');
  Future<void> ackCloud(String owner, String key, int rev) async {
    await (await database).update('cloud_rows', {'dirty': 0},
        where: 'owner = ? AND recordKey = ? AND revision = ?',
        whereArgs: [owner, key, rev]);
  }

  Future<void> mergeCloud(
      String owner, Map<String, Map<String, dynamic>> records) async {
    await (await database).transaction((tx) async {
      final entries = records.entries.toList()
        ..sort((a, b) => (a.value['type'] == 'habit' ? 0 : 1)
            .compareTo(b.value['type'] == 'habit' ? 0 : 1));
      for (final entry in entries) {
        final data = entry.value, rev = (data['revision'] as num).toInt();
        final old = await tx.query('cloud_rows',
            where: 'owner = ? AND recordKey = ?',
            whereArgs: [owner, entry.key]);
        if (old.isNotEmpty && (old.first['revision'] as int) > rev) continue;
        if (old.isNotEmpty &&
            old.first['revision'] == rev &&
            old.first['dirty'] == 1) {
          continue;
        }
        if (data['type'] == 'habit') {
          if (data['deleted'] == true) {
            await tx.delete('habits',
                where: 'owner = ? AND id = ?', whereArgs: [owner, data['id']]);
          } else {
            final h =
                Habit.fromJson(Map<String, dynamic>.from(data['data'] as Map));
            final n = await tx.update('habits', habitRow(owner, h),
                where: 'owner = ? AND id = ?', whereArgs: [owner, h.id]);
            if (n == 0) await tx.insert('habits', habitRow(owner, h));
          }
        } else if (data['type'] == 'log') {
          final l =
              DailyLog.fromJson(Map<String, dynamic>.from(data['data'] as Map));
          final parent = await tx.query('habits',
              where: 'owner = ? AND id = ?', whereArgs: [owner, l.habitId]);
          if (parent.isNotEmpty) {
            await tx.insert('daily_logs', logRow(owner, l),
                conflictAlgorithm: ConflictAlgorithm.replace);
          }
        }
        await _record(tx, owner, entry.key, data, dirty: false);
      }
    });
  }

  Map<String, dynamic> habitRow(String owner, Habit habit) =>
      {'owner': owner, ...habit.toJson()};
  Map<String, dynamic> logRow(String owner, DailyLog log) =>
      {'owner': owner, ...log.toJson(), 'done': log.done ? 1 : 0};
  Future<void> initialize(
      String owner, List<Habit> habits, List<DailyLog> logs) async {
    await (await database).transaction((tx) async {
      final existing =
          await tx.query('profiles', where: 'owner = ?', whereArgs: [owner]);
      if (existing.isNotEmpty) return;
      await tx.insert('profiles', {'owner': owner});
      for (final habit in habits) {
        await tx.insert('habits', habitRow(owner, habit));
      }
      for (final log in logs) {
        await tx.insert('daily_logs', logRow(owner, log));
      }
    });
  }

  Future<List<Habit>> habits(String owner) async =>
      (await (await database).query('habits',
              where: 'owner = ?', whereArgs: [owner], orderBy: 'rowid'))
          .map(Habit.fromJson)
          .toList();
  Future<List<DailyLog>> logs(String owner) async => (await (await database)
          .query('daily_logs', where: 'owner = ?', whereArgs: [owner]))
      .map(DailyLog.fromJson)
      .toList();
  Future<void> saveHabit(String owner, Habit habit) async {
    // UPDATE then INSERT: REPLACE would delete the parent row and cascade logs.
    await (await database).transaction((tx) async {
      final n = await tx.update('habits', habitRow(owner, habit),
          where: 'owner = ? AND id = ?', whereArgs: [owner, habit.id]);
      if (n == 0) await tx.insert('habits', habitRow(owner, habit));
      await _record(
          tx,
          owner,
          'h_${habit.id}',
          {
            'type': 'habit',
            'id': habit.id,
            'revision': habit.updatedAt,
            'deleted': false,
            'data': habit.toJson()
          },
          dirty: true);
    });
  }

  Future<void> saveLog(String owner, DailyLog log) async {
    await (await database).transaction((tx) async {
      await tx.insert('daily_logs', logRow(owner, log),
          conflictAlgorithm: ConflictAlgorithm.replace);
      await _record(
          tx,
          owner,
          'l_${log.id}',
          {
            'type': 'log',
            'id': log.id,
            'revision': log.updatedAt,
            'deleted': false,
            'data': log.toJson()
          },
          dirty: true);
    });
  }

  Future<void> deleteHabit(String owner, String id) async {
    await (await database).transaction((tx) async {
      await tx.delete('habits',
          where: 'owner = ? AND id = ?', whereArgs: [owner, id]);
      await _record(
          tx,
          owner,
          'h_$id',
          {
            'type': 'habit',
            'id': id,
            'revision': DateTime.now().microsecondsSinceEpoch,
            'deleted': true,
            'data': <String, dynamic>{}
          },
          dirty: true);
    });
  }

  Future<int> enqueue(String owner) async => (await database).insert(
      'post_queue',
      {'owner': owner, 'createdAt': DateTime.now().millisecondsSinceEpoch});
  Future<List<int>> queue(String owner) async =>
      (await (await database).query('post_queue',
              columns: ['id'],
              where: 'owner = ?',
              whereArgs: [owner],
              orderBy: 'id'))
          .map((r) => r['id'] as int)
          .toList();
  Future<void> acknowledge(String owner, int id) async {
    await (await database).delete('post_queue',
        where: 'owner = ? AND id = ?', whereArgs: [owner, id]);
  }
}
