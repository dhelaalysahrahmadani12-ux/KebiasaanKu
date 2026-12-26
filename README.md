Dhela Alysah Rahmadani 241011068
Sahra Salsabila. H 241011023

# KebiasaanKu — Final v1.0.0 (Modul 1–12)
Habit Tracker mahasiswa • Warm Routine, kalender checklist, Light/Dark Mode. Paket final turunan source Tahap 2 yang berhasil dijalankan pengguna, dan Tahap 3 Firebase. Provider sesi ditempatkan di atas MaterialApp/Navigator agar semua halaman mendapat state yang sama. Target Android.

## Penting
Firebase pribadi BELUM dikonfigurasi. `lib/firebase_options.dart` hanyalah placeholder yang harus dihasilkan ulang oleh FlutterFire CLI. Tidak ada kredensial palsu, akun demo, atau konfigurasi cloud milik orang lain. Ikuti MULAI_DI_SINI.md dan docs/FIREBASE.md sebelum flutter run.

## Ringkas setup Windows
Ekstrak ZIP ke folder baru; buka folder KebiasaanKu_Final di VS Code. Simpan proyek lama sebagai backup; final ini mencakup seluruh source dari tahap sebelumnya.
```powershell
powershell -ExecutionPolicy Bypass -File .\tool\setup.ps1
```
Buat proyek Firebase Anda, aktifkan Email/Password Authentication serta Firestore. Instal Firebase CLI (Node.js diperlukan untuk npm), kemudian:
```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```
Pilih project sendiri dan Android. Jika perintah flutterfire tidak ditemukan, gunakan `dart pub global run flutterfire_cli:flutterfire configure`.
Pastikan `lib/firebase_options.dart` telah dibuat ulang (bukan placeholder), Android config dibuat oleh CLI dan pilih project yang sama untuk rules. Di Firebase Console > Firestore Database > Rules, salin isi firestore.rules lalu Publish. Alternatif CLI: `firebase deploy --only firestore:rules --project ID_PROYEK_ANDA`. Jangan deploy ke project lain.
```powershell
flutter run
```
Login dahulu secara online menggunakan akun baru yang dibuat pada Register. Setelah ditutup dan dibuka kembali, AuthGate memulihkan sesi native Android jika masih valid. Logout hanya lewat Profil. Data demo versi lama sengaja tidak otomatis diimpor karena profil sebelumnya tidak terautentikasi; data demo di SQLite lama tidak dihapus oleh migrasi. Data baru memakai UID Firebase, bukan email.

## Fitur
- Modul 1–5 pondasi kecil, 6 navigasi, 7 Provider, 8 REST API (GET DummyJSON dan POST simulasi JSONPlaceholder), 9 SQLite/shared_preferences.
- Modul 10: AuthGate dan Firebase Auth email/password, Firestore realtime StreamBuilder, UID isolation dan rules, FCM permission/token/handlers, SQLite outbox dan retry.
- Modul 11: 13 unit test, 4 widget test, 1 integration test, panduan DevTools dan quality gate.
- Modul 12: konfigurasi native app icon, splash screen, version 1.0.0+4, signing release dan skrip pembuatan APK/AAB.

## Penyimpanan
SQLite kebiasaanku.db v2: profiles, habits, daily_logs, post_queue, cloud_rows. owner = UID pada sesi baru. Perubahan domain dan outbox disimpan dalam transaksi lokal. Firestore: users/{uid}/records/{key} dengan h_... kebiasaan, l_... catatan; record memiliki type, id, revision (mikrodetik perangkat), deleted dan data. Hapus kebiasaan = tombstone; riwayat terkait terhapus lokal dan tidak ditampilkan, record log lama bisa tetap di cloud. Server transaction membandingkan revisi; konflik memakai revisi tertinggi, bukan merge per field. Perbedaan jam perangkat dapat memengaruhi urutan. Sinkronisasi dicoba saat perubahan, setiap 15 detik, dan tombol profil. Tidak menjamin sinkronisasi instan ketika offline. SQLite tidak dienkripsi. Preferensi dark/reminder/quote adalah perangkat-lokal.

FCM: users/{uid}/devices/{token} menyimpan token dan enabled. Notifikasi foreground tampil sebagai banner, background/terminated melalui notification payload dan handler. Pengingat otomatis berdasarkan jam membutuhkan backend opsional functions/ (Cloud Functions + Scheduler dengan biaya potensial); jangan aktifkan billing tanpa persetujuan pemilik. Uji manual via Console tanpa scheduler terlebih dahulu. Preferensi reminder memengaruhi pengiriman terjadwal, bukan kiriman tes manual Console. Saat logout, token dibersihkan best effort; logout offline mungkin menunda pembersihan cloud. Pesan pengingat bersifat generik.

## Struktur
lib/auth_gate.dart, main.dart, firebase_options.dart; state/account_state.dart, cloud_state.dart, habit_state.dart, api_state.dart, theme_state.dart; services/cloud_store.dart, messaging_service.dart, api_service.dart; storage/local_store.dart; pages/; assets/; firestore.rules; firebase.json; functions/ (opsional); docs/; test/; tool/.

## Validasi
```powershell
dart format lib test
flutter analyze
flutter test
```
13 unit test, 4 widget test dan 1 integration test tersedia. Jalankan `flutter test integration_test/app_test.dart -d ID_DEVICE` untuk alur UI dan SQLite nyata; pakai proyek uji Firebase untuk verifikasi Auth, Firestore Rules dan FCM secara manual. Lihat docs/TESTING_DEVTOOLS.md. Ikuti docs/RELEASE.md untuk signing dan build. Tes autentikasi/Firestore/FCM memerlukan proyek aktif dan perangkat Android. Belum dieksekusi dengan Flutter SDK di lingkungan penyusun; screenshot desain merupakan acuan bukan hasil render aktual. Jangan klaim lulus atau terhubung sebelum pengujian dilakukan.

Referensi:
- Modul Praktikum Mobile Flutter 1–12; Soal Proyek Akhir §14.4.6 dan §14.5.
- https://firebase.google.com/docs/flutter/setup
- https://firebase.google.com/docs/auth/flutter/start
- https://firebase.google.com/docs/cloud-messaging/flutter/receive-messages

Sebelum pengumpulan final, lengkapi anggota kelompok, peran asli, bukti pengujian dan disclosure bantuan AI sesuai ketentuan dosen.
