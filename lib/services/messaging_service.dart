import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class MessagingState extends ChangeNotifier {
  MessagingState(this.uid);
  final String uid;
  final _messaging = FirebaseMessaging.instance;
  StreamSubscription<String>? _tokens;
  StreamSubscription<RemoteMessage>? _foreground, _opened;
  String? token, lastMessage;
  String status = 'Izin notifikasi belum diperiksa';
  bool _closed = false, _enabled = true, busy = false, signingOut = false;
  CollectionReference<Map<String, dynamic>> get _devices =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('devices');
  void _notify() {
    if (!_closed) notifyListeners();
  }

  Future<void> start(bool enabled) async {
    if (_closed || signingOut || busy) return;
    _enabled = enabled;
    busy = true;
    status = 'Memeriksa izin dan token FCM…';
    _notify();
    try {
      final settings = await _messaging
          .requestPermission(alert: true, badge: true, sound: true)
          .timeout(const Duration(seconds: 30));
      if (_closed || signingOut) return;
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        status = 'Izin ditolak; aktifkan melalui pengaturan Android.';
        return;
      }
      _foreground ??= FirebaseMessaging.onMessage.listen(_show);
      _opened ??= FirebaseMessaging.onMessageOpenedApp.listen(_show);
      _tokens ??= _messaging.onTokenRefresh.listen((t) {
        unawaited(_save(t).catchError((Object e) {
          status = 'Token belum tersimpan';
          _notify();
        }));
      });
      final initial = await _messaging
          .getInitialMessage()
          .timeout(const Duration(seconds: 5));
      if (initial != null) _show(initial);
      final t =
          await _messaging.getToken().timeout(const Duration(seconds: 10));
      if (t != null) {
        await _save(t);
      } else {
        status = 'Token belum tersedia';
      }
    } on TimeoutException {
      status = 'Pemeriksaan FCM melebihi waktu tunggu. Coba lagi.';
    } catch (_) {
      status =
          'FCM belum dapat terhubung. Periksa internet dan izin notifikasi.';
    } finally {
      busy = false;
      _notify();
    }
  }

  void dismiss() {
    lastMessage = null;
    _notify();
  }

  void _show(RemoteMessage m) {
    if (_closed || !_enabled) return;
    lastMessage = m.notification?.body ?? 'Waktunya mengecek kebiasaanmu.';
    _notify();
  }

  Future<void> _save(String t) async {
    if (_closed || signingOut) return;
    final old = token;
    token = t;
    if (old != null && old != t) {
      await _devices.doc(old).delete().timeout(const Duration(seconds: 8));
    }
    if (_closed || signingOut) return;
    await _devices.doc(t).set({
      'token': t,
      'enabled': _enabled,
      'updatedAt': FieldValue.serverTimestamp()
    }).timeout(const Duration(seconds: 10));
    status = 'Token FCM tersimpan · perangkat terdaftar';
    _notify();
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    if (token == null) {
      await start(value);
      return;
    }
    if (_closed || signingOut || busy) return;
    busy = true;
    status = 'Menyimpan preferensi FCM…';
    _notify();
    try {
      await _save(token!);
    } catch (_) {
      status = 'Preferensi lokal tersimpan; perubahan FCM belum tersinkron';
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> signOutCleanup() async {
    if (signingOut) return;
    signingOut = true;
    busy = true;
    _notify();
    await _tokens?.cancel();
    _tokens = null;
    final t = token;
    _enabled = false;
    try {
      if (t != null) {
        await _devices.doc(t).delete().timeout(const Duration(seconds: 5));
      }
    } catch (_) {}
    try {
      await _messaging.deleteToken().timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  void cancelSignOut() {
    signingOut = false;
    busy = false;
    _notify();
  }

  @override
  void dispose() {
    _closed = true;
    _tokens?.cancel();
    _foreground?.cancel();
    _opened?.cancel();
    super.dispose();
  }
}
