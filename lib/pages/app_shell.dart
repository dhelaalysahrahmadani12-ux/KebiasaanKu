import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/messaging_service.dart';
import '../widgets/warm_theme.dart';
import 'dashboard_page.dart';
import 'profile_page.dart';
import 'statistics_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  static const titles = [
    'Hari ini',
    'Kebiasaanku',
    'Statistik',
    'Profil & pengaturan'
  ];
  static const pages = [
    DashboardPage(),
    HabitsPage(),
    StatisticsPage(),
    ProfilePage()
  ];
  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    final message = context.watch<MessagingState>().lastMessage;
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index]), actions: [
        if (_index == 0)
          IconButton(
              tooltip: 'Pengingat',
              onPressed: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                          title: const Text('Pengingat'),
                          content: Text(message ??
                              'Atur jam pengingat pada kebiasaan dan aktifkan FCM melalui Profil.'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Tutup'))
                          ])),
              icon: const Icon(Icons.notifications_none_rounded)),
      ]),
      body: Column(children: [
        if (message != null)
          MaterialBanner(content: Text(message), actions: [
            TextButton(
                onPressed: () {
                  context.read<MessagingState>().dismiss();
                },
                child: const Text('Tutup'))
          ]),
        Expanded(child: IndexedStack(index: _index, children: pages))
      ]),
      bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) => setState(() => _index = index),
          destinations: [
            NavigationDestination(
                icon: Icon(Icons.home_outlined, color: p.muted),
                selectedIcon: Icon(Icons.home_outlined, color: p.accent),
                label: 'Hari ini'),
            NavigationDestination(
                icon: Icon(Icons.checklist_outlined, color: p.muted),
                selectedIcon: Icon(Icons.checklist, color: p.accent),
                label: 'Kebiasaan'),
            NavigationDestination(
                icon: Icon(Icons.bar_chart_rounded, color: p.muted),
                selectedIcon: Icon(Icons.bar_chart_rounded, color: p.accent),
                label: 'Statistik'),
            NavigationDestination(
                icon: Icon(Icons.person_outline, color: p.muted),
                selectedIcon: Icon(Icons.person_outline, color: p.accent),
                label: 'Profil'),
          ]),
    );
  }
}
