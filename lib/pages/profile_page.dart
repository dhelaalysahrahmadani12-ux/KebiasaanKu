import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';
import '../state/api_state.dart';
import '../widgets/action_guard.dart';
import '../state/habit_state.dart';
import '../state/theme_state.dart';
import '../widgets/common.dart';
import '../widgets/warm_theme.dart';
import '../state/cloud_state.dart';
import '../services/messaging_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  void _feedback(BuildContext context, String message) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    final email = context.select<AccountState, String?>((a) => a.email);
    final theme = context.watch<ThemeState>();
    final api = context.watch<ApiState>();
    final habits = context.watch<HabitState>();
    final cloud = context.watch<CloudState>();
    final messaging = context.watch<MessagingState>();
    return BodyList(children: [
      WarmCard(
          color: p.navy,
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            CircleAvatar(
                radius: 24,
                backgroundColor: p.sage,
                child: Icon(Icons.person_outline, color: p.greenText)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Pengguna KebiasaanKu',
                      style: TextStyle(
                          color: WarmPalette.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 7),
                  Text(email ?? '-',
                      style: const TextStyle(
                          color: Color(0xffC8D8B8), fontSize: 12)),
                ])),
          ])),
      const SizedBox(height: 23),
      const SectionTitle('Preferensi'),
      const SizedBox(height: 10),
      WarmCard(
          child: Column(children: [
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(Icons.bedtime_outlined, color: p.ink),
            title: const Text('Mode gelap',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            value: theme.dark,
            onChanged: (value) =>
                safeAction(context, () => theme.setDark(value))),
        Divider(color: p.line),
        SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(Icons.notifications_outlined, color: p.ink),
            title: const Text('Preferensi pengingat',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            value: theme.reminder,
            onChanged: messaging.busy
                ? null
                : (value) => safeAction(context, () async {
                      await theme.setReminder(value);
                      await messaging.setEnabled(value);
                    })),
      ])),
      const SizedBox(height: 23),
      const SectionTitle('Data dan penyimpanan'),
      const SizedBox(height: 10),
      WarmCard(
          child: Row(children: [
        Icon(Icons.storage_outlined, color: p.greenText, size: 24),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Penyimpanan SQLite',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: p.ink, fontSize: 14)),
          const SizedBox(height: 6),
          Text('Kebiasaan dan riwayat tersimpan di SQLite pada perangkat.',
              style: TextStyle(color: p.muted, fontSize: 12)),
          const SizedBox(height: 5),
          Text('Data lokal tetap dapat diakses tanpa internet.',
              style: TextStyle(color: p.muted, fontSize: 11)),
        ])),
      ])),
      const SizedBox(height: 18),
      const SectionTitle('Sinkronisasi cloud'),
      const SizedBox(height: 10),
      WarmCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: cloud.snapshots,
            builder: (context, snap) {
              final label = snap.hasError
                  ? 'Akses Firestore gagal'
                  : !snap.hasData
                      ? 'Menunggu koneksi'
                      : snap.data!.metadata.isFromCache
                          ? 'Cache offline'
                          : 'Data Firestore realtime';
              return Text(label,
                  style: TextStyle(color: p.ink, fontWeight: FontWeight.bold));
            }),
        const SizedBox(height: 6),
        Text('${cloud.status} · Antrean: ${cloud.pending}',
            style: TextStyle(color: p.muted, fontSize: 12)),
        const SizedBox(height: 8),
        FullButton('Sinkronkan sekarang',
            onPressed: cloud.busy ? null : cloud.sync),
      ])),
      const SizedBox(height: 18),
      const SectionTitle('Notifikasi FCM'),
      const SizedBox(height: 10),
      WarmCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(messaging.status,
            style: TextStyle(color: p.ink, fontWeight: FontWeight.bold)),
        if (messaging.lastMessage != null)
          Text(messaging.lastMessage!,
              style: TextStyle(color: p.muted, fontSize: 12)),
        const SizedBox(height: 6),
        Text(
            'Periksa izin dan token perangkat; kirim notifikasi uji melalui Firebase Console.',
            style: TextStyle(color: p.muted, fontSize: 12)),
        if (messaging.busy)
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator()),
        const SizedBox(height: 8),
        FullButton(messaging.busy ? 'Memeriksa FCM…' : 'Periksa koneksi FCM',
            outline: true,
            onPressed: messaging.busy
                ? null
                : () async {
                    await messaging.start(theme.reminder);
                    if (context.mounted) _feedback(context, messaging.status);
                  }),
        if (messaging.token != null)
          TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: messaging.token!));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Token disalin untuk uji Firebase Console.')));
                }
              },
              child: const Text('Salin token uji')),
      ])),
      const SizedBox(height: 18),
      const SectionTitle('REST API'),
      const SizedBox(height: 10),
      WarmCard(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Antrean POST: ${api.pending}',
            style: TextStyle(color: p.ink, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text('Simulasi JSONPlaceholder tanpa mengirim data pribadimu.',
            style: TextStyle(color: p.muted, fontSize: 12)),
        if (api.status != null) ...[
          const SizedBox(height: 8),
          Text(api.status!, style: TextStyle(color: p.muted, fontSize: 12))
        ],
        if (api.busy) const LinearProgressIndicator(),
        const SizedBox(height: 10),
        FullButton(api.busy ? 'Memproses POST…' : 'Kirim POST simulasi',
            onPressed: api.busy
                ? null
                : () async {
                    await api.sendExample();
                    if (context.mounted) {
                      _feedback(
                          context, api.status ?? 'POST selesai diproses.');
                    }
                  }),
        const SizedBox(height: 8),
        FullButton('Coba kirim antrean',
            outline: true,
            onPressed: api.busy
                ? null
                : () async {
                    await api.sync();
                    if (context.mounted) {
                      _feedback(
                          context, api.status ?? 'Antrean selesai diperiksa.');
                    }
                  }),
      ])),
      const SizedBox(height: 24),
      FullButton('Keluar dari akun',
          outline: true,
          onPressed: habits.busy || api.busy || messaging.busy
              ? null
              : () async {
                  final account = context.read<AccountState>();
                  if (messaging.signingOut) return;
                  final success = await safeAction(context, () async {
                    await messaging.signOutCleanup();
                    await account.signOut();
                  });
                  if (!success && context.mounted) messaging.cancelSignOut();
                }),
      const SizedBox(height: 20),
      Center(
          child: Text('KebiasaanKu  v1.0.0',
              style: TextStyle(color: p.muted, fontSize: 11))),
    ]);
  }
}
