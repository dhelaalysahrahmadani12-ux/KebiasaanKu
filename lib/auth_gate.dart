import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'state/account_state.dart';
import 'state/api_state.dart';
import 'state/cloud_state.dart';
import 'state/habit_state.dart';
import 'state/theme_state.dart';
import 'services/api_service.dart';
import 'services/messaging_service.dart';
import 'storage/local_store.dart';
import 'pages/app_shell.dart';
import 'pages/welcome_page.dart';
import 'widgets/warm_theme.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountState>();
    if (!account.ready) {
      return const KebiasaanKuFrame(
          key: ValueKey('loading'),
          home: Scaffold(body: Center(child: CircularProgressIndicator())));
    }
    final uid = account.uid;
    return uid == null
        ? const KebiasaanKuFrame(
            key: ValueKey('signed-out'), home: WelcomePage())
        : _Session(key: ValueKey(uid), uid: uid);
  }
}

/// Providers for a signed-in session sit above this complete navigator,
/// so habit form and detail routes see the same authenticated state.
class KebiasaanKuFrame extends StatelessWidget {
  const KebiasaanKuFrame({super.key, required this.home});
  final Widget home;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KebiasaanKu',
        debugShowCheckedModeBanner: false,
        theme: WarmPalette.light.theme,
        darkTheme: WarmPalette.night.theme,
        themeMode: context.select<ThemeState, ThemeMode>((s) => s.mode),
        home: home,
      );
}

class _Session extends StatefulWidget {
  const _Session({super.key, required this.uid});
  final String uid;
  @override
  State<_Session> createState() => _SessionState();
}

class _SessionState extends State<_Session> {
  late final HabitState habits;
  late final ApiState api;
  late final CloudState cloud;
  late final MessagingState messaging;
  late Future<void> _opening;
  @override
  void initState() {
    super.initState();
    final store = context.read<LocalStore>();
    habits = HabitState(store);
    api = ApiState(store, context.read<ApiService>());
    cloud = CloudState(widget.uid, store, habits);
    messaging = MessagingState(widget.uid);
    _opening = _open();
  }

  Future<void> _open() async {
    await habits.openLocal(widget.uid, seed: false);
    await api.open(widget.uid);
    if (!mounted) return;
    cloud.start();
    unawaited(messaging.start(context.read<ThemeState>().reminder));
  }

  @override
  void dispose() {
    cloud.dispose();
    messaging.dispose();
    habits.dispose();
    api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
      future: _opening,
      builder: (context, snap) {
        if (snap.hasError) {
          return KebiasaanKuFrame(
              home: Scaffold(
                  body: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Penyimpanan lokal gagal dibuka.'),
            TextButton(
                onPressed: () => setState(() => _opening = _open()),
                child: const Text('Coba lagi')),
            TextButton(
                onPressed: () => context.read<AccountState>().signOut(),
                child: const Text('Keluar')),
          ]))));
        }
        if (snap.connectionState != ConnectionState.done) {
          return const KebiasaanKuFrame(
              home: Scaffold(body: Center(child: CircularProgressIndicator())));
        }
        return MultiProvider(providers: [
          ChangeNotifierProvider<HabitState>.value(value: habits),
          ChangeNotifierProvider<ApiState>.value(value: api),
          ChangeNotifierProvider<CloudState>.value(value: cloud),
          ChangeNotifierProvider<MessagingState>.value(value: messaging),
        ], child: const KebiasaanKuFrame(home: AppShell()));
      });
}
