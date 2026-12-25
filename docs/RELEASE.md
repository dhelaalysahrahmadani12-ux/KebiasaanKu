# Modul 12 — Build dan deployment Android
## Branding
setup.ps1 menjalankan flutter_launcher_icons dan flutter_native_splash berdasarkan pubspec.yaml. Label KebiasaanKu, versi 1.0.0+4. Design_Light.png / Design_Dark.png di docs adalah mockup referensi. Verifikasi icon di launcher dan splash aktual ketika aplikasi dibuka.

## 1. Keystore
Buat keystore latihan sendiri dengan Java keytool (JDK atau Android Studio JBR), jangan membuat baru apabila sudah memakai signing key yang benar.
```powershell
keytool -genkeypair -v -keystore "$env:USERPROFILE/kebiasaanku-upload.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Isi password kuat melalui prompt. Simpan keystore dan password secara terpisah; jangan dikirim dalam chat, Git, atau ZIP. Jika keytool tidak dikenali, gunakan path keytool.exe dari JDK/JBR di Android Studio.

Copy template:
```powershell
Copy-Item .\tool\key.properties.example .\android\key.properties
notepad .\android\key.properties
```
Masukkan storeFile (path absolut dengan forward slash), storePassword, keyPassword, keyAlias. Jangan menyebarkan file ini. .gitignore sudah mencakup key.properties, .jks, .keystore. Untuk keamanan, backup signing key di lokasi terpisah.

## 2. Build
```powershell
flutter devices
powershell -ExecutionPolicy Bypass -File .\tool\build_release.ps1 -DeviceId "ID_DEVICE"
```
Skrip mengkonfigurasi signing Gradle standar, menolak placeholder dan konfigurasi custom yang tak dikenali, lalu menjalankan clean, pub get, analyze, unit/widget/integration test, build APK dan AAB. Jika satu command gagal, skrip berhenti. Pada scaffold yang berbeda, ikuti dokumentasi signing Flutter:
https://docs.flutter.dev/deployment/android
Jangan menggunakan debug signing untuk rilis final.

## 3. Output
- APK: build/app/outputs/flutter-apk/app-release.apk
- AAB: build/app/outputs/bundle/release/app-release.aab

Instal ke device:
```powershell
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
Jika paket lama memakai signing berbeda, Android bisa menolak update. Gunakan perangkat uji lain atau backup data sebelum menghapus aplikasi lama. Uji login, tambah, centang, restart, offline/online, notifikasi, dan logout pada APK release. Screenshot native icon, splash, About/version, output build, APK berjalan. APK/AAB belum dibangun dalam paket source ini karena membutuhkan SDK, project Firebase, perangkat dan keystore milik kelompok.

## 4. Repository
```powershell
git init
git add .
git status
git commit -m "Complete KebiasaanKu modules 1-12"
git tag v1.0.0
```
Periksa git status sebelum commit agar tidak memuat key.properties/keystore dan data uji pribadi. Jika sudah punya repo, buat commit pada repo tersebut dan tag setelah pengujian. Jangan mengubah sejarah tim atau mengarang kontribusi.
