# KebiasaanKu Final v1.0.0
Ini satu paket source lengkap untuk Modul 1–12. Tidak perlu menyalin kode dari ZIP tahap 1, 2 atau 3..

## 1 — Setup sekali
Ekstrak ke folder baru, buka folder KebiasaanKu_Final pada VS Code. Gunakan Android dan Flutter SDK yang sebelumnya berhasil menjalankan Tahap 2.
```powershell
powershell -ExecutionPolicy Bypass -File .\tool\setup.ps1
```
Skrip membuat scaffold Android dari Flutter SDK lokal (apabila belum ada), permission, min SDK 24, launcher icon, splash dan dependensi.

## 2 — Firebase (wajib)
Jika Firebase sudah dibuat, pakai project yang sama; jangan membuat project baru.
- Firebase Console: aktifkan Authentication Email/Password, Firestore Production Mode dan publish isi firestore.rules.
- Jika belum punya CLI, install Node.js (npm) terlebih dahulu. Jalankan:
```powershell
npm install -g firebase-tools
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```
Pilih Firebase project milik kelompok dan platform Android. Jika command tidak dikenal: `dart pub global run flutterfire_cli:flutterfire configure`. Jika diminta overwrite firebase_options.dart, jawab yes karena berisi placeholder. Package name default com.mahasiswa.kebiasaanku.
```powershell
flutter run
```
Register akun baru bila belum punya. Akun Firebase lama tetap tersedia jika menggunakan project sama. Akun demo tahap 2 tidak berlaku. Data demo lama tidak otomatis diimpor. Sesi pengguna Firebase dipertahankan oleh AuthGate.
Detail FCM, scheduler opsional, security rules, sinkronisasi: docs/FIREBASE.md.

## 3 — Pengujian akhir di perangkat
```powershell
dart format lib test integration_test
flutter analyze
flutter test
flutter devices
flutter test integration_test/app_test.dart -d ID_DEVICE
```
13 unit test, 4 widget test, satu integration test SQLite/UI disiapkan. Jalankan semuanya. DevTools, login persisten dan bukti manual: docs/TESTING_DEVTOOLS.md.

## 4 — Build akhir
Buat keystore lokal, isi android/key.properties (template tersedia).
```powershell
powershell -ExecutionPolicy Bypass -File .\tool\build_release.ps1 -DeviceId "ID_DEVICE"
```
Ganti ID_DEVICE sesuai daftar flutter devices. Detail: docs/RELEASE.md.
Output: build/app/outputs/flutter-apk/app-release.apk dan build/app/outputs/bundle/release/app-release.aab.
Jangan mengumpulkan sebelum APK dipasang dan diuji.

## 5 — Bukti pengumpulan
docs/CHECKLIST_PROYEK_AKHIR.md memuat pemetaan modul dan screenshot. File source dan skrip sudah disiapkan, namun SDK Flutter, Android emulator, Firebase dan keystore milik pengguna tidak tersedia pada lingkungan penyusun. Belum ada klaim tes lulus atau APK/AAB terbangun. Gunakan bukti nyata dari perangkat sendiri.
