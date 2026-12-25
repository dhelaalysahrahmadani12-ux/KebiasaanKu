import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../storage/local_store.dart';
import '../services/cloud_store.dart';
import 'habit_state.dart';

class CloudState extends ChangeNotifier {
  CloudState(this.uid, this.store, this.habits) : cloud = CloudStore(uid);
  final String uid;
  final LocalStore store;
  final HabitState habits;
  final CloudStore cloud;
  late final Stream<QuerySnapshot<Map<String, dynamic>>> snapshots =
      cloud.watch().asBroadcastStream(onCancel: (s) => s.cancel());
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  Timer? _timer;
  bool _closed = false, busy = false, _merging = false;
  int pending = 0;
  String status = 'Menunggu sinkronisasi';
  Map<String, Map<String, dynamic>>? _remote;
  void start() {
    _sub = snapshots.listen((snapshot) {
      if (_closed) return;
      if (!snapshot.metadata.isFromCache &&
          !snapshot.metadata.hasPendingWrites) {
        _remote = {for (final d in snapshot.docs) d.id: d.data()};
        unawaited(_merge());
      }
    }, onError: (Object e) {
      if (!_closed) {
        status = 'Firestore belum dapat diakses';
        notifyListeners();
      }
    });
    habits.onLocalChange = () => unawaited(sync());
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      unawaited(sync());
      unawaited(_merge());
    });
    unawaited(sync());
  }

  Future<void> _merge() async {
    if (_closed || _merging || habits.busy || _remote == null) return;
    _merging = true;
    final remote = _remote!;
    _remote = null;
    try {
      if (!_closed) {
        await habits.reloadLocal(() => store.mergeCloud(uid, remote));
      }
    } catch (_) {
      if (!_closed) {
        status = 'Gagal membaca data cloud';
        notifyListeners();
      }
    } finally {
      _merging = false;
      if (!_closed && _remote != null && !habits.busy) unawaited(_merge());
    }
  }

  Future<void> sync() async {
    if (_closed || busy) return;
    busy = true;
    notifyListeners();
    try {
      final rows = await store.pendingCloud(uid);
      pending = rows.length;
      for (final row in rows) {
        if (_closed) return;
        final key = row['recordKey'] as String, rev = row['revision'] as int;
        final data = Map<String, dynamic>.from(
            jsonDecode(row['payload'] as String) as Map);
        final winner = await cloud.push(key, data);
        if (_closed) return;
        await store.ackCloud(uid, key, rev);
        if ((winner['revision'] as num).toInt() > rev) {
          final queued = _remote ?? <String, Map<String, dynamic>>{};
          final old = queued[key];
          if (old == null ||
              (old['revision'] as num) < (winner['revision'] as num)) {
            queued[key] = winner;
          }
          _remote = queued;
          await _merge();
        }
      }
      pending = (await store.pendingCloud(uid)).length;
      status = pending == 0
          ? 'Antrean lokal kosong'
          : 'Perubahan menunggu sinkronisasi';
    } catch (_) {
      status =
          'Offline / Firestore belum dapat diakses. Perubahan tetap tersimpan.';
      try {
        pending = (await store.pendingCloud(uid)).length;
      } catch (_) {}
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    habits.onLocalChange = null;
    _timer?.cancel();
    _sub?.cancel();
    super.dispose();
  }
}
