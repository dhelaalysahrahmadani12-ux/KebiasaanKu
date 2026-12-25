import 'package:flutter/material.dart';
import '../widgets/common.dart';
import '../widgets/warm_theme.dart';
import 'login_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    void enter() => Navigator.push(
        context, MaterialPageRoute(builder: (_) => const LoginPage()));
    return Scaffold(
        body: SafeArea(
            child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 26, 22, 28),
                      child: Center(
                          child: ConstrainedBox(
                        constraints: BoxConstraints(
                            maxWidth: 460,
                            minHeight: (box.maxHeight - 54)
                                .clamp(0.0, double.infinity)
                                .toDouble()),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Brand(),
                              Column(children: [
                                const SizedBox(height: 24),
                                const EmptyHabitArt(size: 260),
                                const SizedBox(height: 12),
                                Text('Langkah kecil,\nperubahan besar.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 31,
                                        fontWeight: FontWeight.bold,
                                        height: 1.18,
                                        color: p.ink)),
                                const SizedBox(height: 16),
                                Text(
                                    'Bangun rutinitas baik,\nsatu hari dalam satu waktu.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 15,
                                        color: p.muted,
                                        height: 1.5)),
                              ]),
                              Column(children: [
                                const SizedBox(height: 28),
                                FullButton('Mulai sekarang', onPressed: enter),
                                TextButton(
                                    onPressed: enter,
                                    child: Text('Sudah punya akun? Masuk',
                                        style: TextStyle(
                                            color: p.accent,
                                            fontWeight: FontWeight.bold))),
                              ]),
                            ]),
                      )),
                    ))));
  }
}
