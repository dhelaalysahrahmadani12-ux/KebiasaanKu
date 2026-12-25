import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart';
import 'auth_gate.dart';
import 'storage/local_store.dart';
import 'services/api_service.dart';
import 'services/messaging_service.dart';
import 'state/account_state.dart';
import 'state/theme_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  } catch (_) {
    runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                        'Firebase belum dikonfigurasi. Jalankan flutterfire configure, lalu rebuild aplikasi.'))))));
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  final store = LocalStore();
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => AccountState()),
    Provider<SharedPreferences>.value(value: prefs),
    Provider<LocalStore>.value(value: store),
    Provider<ApiService>(
        create: (_) => ApiService(), dispose: (_, api) => api.dispose()),
    ChangeNotifierProvider(create: (_) => ThemeState(prefs)),
  ], child: const KebiasaanKuApp()));
}

class KebiasaanKuApp extends StatelessWidget {
  const KebiasaanKuApp({super.key});
  @override
  Widget build(BuildContext context) => const AuthGate();
}
