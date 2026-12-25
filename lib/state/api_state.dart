import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../storage/local_store.dart';

class ApiState extends ChangeNotifier {
  ApiState(this.store, this.api);
  final LocalStore store;
  bool _disposed = false;
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _epoch++;
    super.dispose();
  }

  final ApiService api;
  String? _owner;
  int pending = 0;
  bool busy = false;
  String? status;
  int _epoch = 0;
  Future<void> open(String? owner) async {
    final epoch = ++_epoch;
    _owner = owner;
    pending = 0;
    status = null;
    notifyListeners();
    if (owner == null) return;
    final rows = await store.queue(owner);
    if (epoch == _epoch) {
      pending = rows.length;
      notifyListeners();
    }
  }

  Future<void> sendExample() async {
    final owner = _owner;
    if (owner == null || busy) return;
    busy = true;
    status = 'Menyiapkan POST…';
    notifyListeners();
    final epoch = _epoch;
    try {
      await store.enqueue(owner);
      await _flush(owner, epoch);
    } catch (_) {
      if (epoch == _epoch) status = 'Gagal mengakses antrean lokal.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> sync() async {
    final owner = _owner;
    if (owner == null || busy) return;
    final epoch = _epoch;
    busy = true;
    status = 'Memeriksa antrean…';
    notifyListeners();
    try {
      await _flush(owner, epoch);
    } catch (_) {
      if (epoch == _epoch) status = 'Gagal mengakses antrean lokal.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _flush(String owner, int epoch) async {
    final rows = await store.queue(owner);
    if (epoch != _epoch) return;
    pending = rows.length;
    status = 'Mengirim POST…';
    notifyListeners();
    if (rows.isEmpty) {
      status = 'Tidak ada POST tertunda. Antrean sudah kosong.';
      return;
    }
    for (final id in rows) {
      if (epoch != _epoch) return;
      try {
        final response = await api.simulatePost();
        await store.acknowledge(owner, id);
        if (epoch == _epoch) {
          pending--;
          status = 'POST simulasi berhasil · ID $response';
          notifyListeners();
        }
      } catch (_) {
        if (epoch == _epoch) {
          status =
              'POST belum terkirim. Antrean disimpan; coba lagi saat online.';
        }
        return;
      }
    }
  }
}
