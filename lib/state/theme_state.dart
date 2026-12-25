import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeState extends ChangeNotifier {
  ThemeState([this.prefs]) {
    _dark = prefs?.getBool('dark') ?? false;
    _reminder = prefs?.getBool('reminder') ?? true;
  }
  final SharedPreferences? prefs;
  bool _dark = false, _reminder = true;
  bool get dark => _dark;
  bool get reminder => _reminder;
  ThemeMode get mode => _dark ? ThemeMode.dark : ThemeMode.light;
  Future<void> setDark(bool value) async {
    if (prefs != null && !await prefs!.setBool('dark', value)) {
      throw StateError('Preferensi gagal disimpan');
    }
    _dark = value;
    notifyListeners();
  }

  Future<void> setReminder(bool value) async {
    if (prefs != null && !await prefs!.setBool('reminder', value)) {
      throw StateError('Preferensi gagal disimpan');
    }
    _reminder = value;
    notifyListeners();
  }
}
