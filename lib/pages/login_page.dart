import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/account_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import '../widgets/warm_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.register = false});
  final bool register;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true, _loading = false;
  String? _error;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_form.currentState!.validate()) return;
    final account = context.read<AccountState>();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (widget.register) {
        await account.register(_email.text, _password.text);
      } else {
        await account.signIn(_email.text, _password.text);
      }
      // AuthGate reacts to authentication state and resets the route stack.
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _error = switch (e.code) {
              'email-already-in-use' => 'Email sudah terdaftar.',
              'weak-password' => 'Kata sandi terlalu lemah.',
              'invalid-email' => 'Email tidak valid.',
              'network-request-failed' => 'Periksa koneksi internet.',
              'too-many-requests' =>
                'Terlalu banyak percobaan. Coba lagi nanti.',
              'operation-not-allowed' =>
                'Aktifkan Email/Password pada Firebase Console.',
              _ => 'Gagal masuk atau daftar. Periksa email dan kata sandi.',
            });
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Autentikasi gagal. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.warm;
    return Scaffold(
        appBar: AppBar(),
        body: Form(
            key: _form,
            child: BodyList(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
                children: [
                  const Brand(),
                  const SizedBox(height: 40),
                  Text(widget.register ? 'Buat akunmu' : 'Selamat datang',
                      style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: p.ink)),
                  const SizedBox(height: 8),
                  Text(
                      widget.register
                          ? 'Catat perkembanganmu mulai hari ini.'
                          : 'Masuk untuk melanjutkan rutinitasmu.',
                      style: TextStyle(color: p.muted, fontSize: 14)),
                  const SizedBox(height: 24),
                  if (!widget.register) ...[
                    WarmCard(
                        color: p.sage,
                        child: Row(children: [
                          Icon(Icons.sunny, color: p.greenText, size: 30),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text('Hari baru, kesempatan baru.',
                                    style: TextStyle(
                                        color: p.greenText,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text('Mulai lagi dari kebiasaan kecilmu.',
                                    style: TextStyle(
                                        color: p.greenText, fontSize: 12)),
                              ]))
                        ])),
                    const SizedBox(height: 30),
                  ],
                  Text('Email',
                      style: TextStyle(
                          color: p.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                  const SizedBox(height: 8),
                  TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          hintText: 'nama@email.com',
                          prefixIcon: Icon(Icons.mail_outline)),
                      validator: validateEmail),
                  const SizedBox(height: 18),
                  Text('Kata sandi',
                      style: TextStyle(
                          color: p.ink,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                  const SizedBox(height: 8),
                  TextFormField(
                      controller: _password,
                      obscureText: _hidden,
                      decoration: InputDecoration(
                          hintText: 'Minimal 6 karakter',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _hidden = !_hidden),
                              tooltip: _hidden
                                  ? 'Tampilkan sandi'
                                  : 'Sembunyikan sandi',
                              icon: Icon(_hidden
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined))),
                      validator: validatePassword),
                  const SizedBox(height: 20),
                  if (widget.register)
                    WarmCard(
                        color: p.gold,
                        child: Row(children: [
                          Icon(Icons.event_available_outlined,
                              color: p.greenText, size: 26),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text('Kebiasaanmu, ruang pribadimu.',
                                    style: TextStyle(
                                        color: p.ink,
                                        fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(
                                    'Buat akun dengan email dan kata sandi untuk menyimpan kebiasaanmu.',
                                    style: TextStyle(
                                        color: p.muted, fontSize: 12)),
                              ])),
                        ])),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!,
                        style: TextStyle(color: p.accent, fontSize: 12))
                  ],
                  const SizedBox(height: 22),
                  FullButton(
                      _loading
                          ? 'Memuat…'
                          : widget.register
                              ? 'Daftar'
                              : 'Masuk',
                      onPressed: _loading ? null : _submit),
                  const SizedBox(height: 12),
                  TextButton(
                      onPressed: _loading
                          ? null
                          : () {
                              if (widget.register) {
                                Navigator.pop(context);
                              } else {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const LoginPage(register: true)));
                              }
                            },
                      child: Text(
                          widget.register
                              ? 'Sudah punya akun? Masuk'
                              : 'Belum punya akun? Buat akun',
                          style: TextStyle(
                              color: p.accent, fontWeight: FontWeight.bold))),
                  Center(
                      child: Text('Akun Firebase · KebiasaanKu',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.muted, fontSize: 11))),
                ])));
  }
}
