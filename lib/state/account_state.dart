import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AccountState extends ChangeNotifier {
  AccountState() {
    _sub = FirebaseAuth.instance.authStateChanges().listen((user) {
      _user = user;
      ready = true;
      notifyListeners();
    });
  }
  late final StreamSubscription<User?> _sub;
  User? _user;
  bool ready = false;
  String? get email => _user?.email;
  String? get uid => _user?.uid;
  Future<void> signIn(String email, String password) async {
    await FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  Future<void> register(String email, String password) async {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
  }

  Future<void> signOut() => FirebaseAuth.instance.signOut();
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
