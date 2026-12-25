# Integrasi Firebase (Modul 10) — Paket final
## A. Buat proyek Firebase
1. Buka https://console.firebase.google.com/ , login ke Google milik kelompok.
2. Add project, nama KebiasaanKu. Analytics opsional.
3. Build > Authentication > Get started > Sign-in method > Email/Password > Enable > Save.
4. Build > Firestore Database > Create database, pilih lokasi dekat pengguna jika tersedia, production mode. Setelah selesai, pada Rules ganti seluruh isi menggunakan firestore.rules yang disertakan; Publish.
5. Jalankan tool/setup.ps1 di folder proyek; ini membuat scaffold Android dan permission Internet/notification. Siapkan device Android API 24+ / emulator Google Play.
6. Instal CLI bila belum ada: npm install -g firebase-tools; firebase login; dart pub global activate flutterfire_cli.
7. Di root Flutter jalankan flutterfire configure, pilih project yang sama, pilih Android. Package default dari setup: com.mahasiswa.kebiasaanku. Pastikan lib/firebase_options.dart bukan placeholder. Jika PATH belum mengenali flutterfire, dart pub global run flutterfire_cli:flutterfire configure.
8. flutter run. Jika muncul masalah Gradle, catat pesan pertama dan sesuaikan SDK lokal. Jangan mengedit data Firebase palsu.

## B. Pengujian dan screenshot
1. Register akun A (email dan sandi uji), lalu buka Firebase Console > Authentication > Users. SS akun terdaftar (samarkan email bila dibagikan).
2. Tambahkan habit dan centang. Profil > Sinkronkan sekarang. SS status, dan Firestore > users > UID > records (h_..., l_...). Ubah nama, verifikasi record. Hapus habit, verifikasi deleted:true.
3. Tutup dari recent apps, buka kembali. SS dashboard langsung tanpa login. Logout lalu buka lagi dan pastikan welcome/login tampil.
4. Nyalakan mode gelap, restart, cek tetap tersimpan. Matikan internet sesudah login, tambah habit/centang. SS antrean atau data offline. Restart masih offline, cek data baru. Sambungkan internet, tekan sinkronkan sekarang, cek Firestore.
5. Login akun A di perangkat kedua, cek perubahan realtime. Login akun B, pastikan habit A tidak muncul.
6. Firestore Rules Playground: baca path /users/UID_A/records/h_SAMPLE sebagai authenticated UID_A (allow), UID_B (deny), unauthenticated (deny). Uji juga create/update dengan UID berbeda (deny). Gunakan UID nyata, data contoh valid. SS hasil aktual.
7. Pada Profil tekan Aktifkan/periksa FCM, izinkan notifikasi, Salin token uji. Di Firebase Console > Messaging > buat notification test message, masukkan token. Jangan sebarkan token. Uji tiga kondisi: aplikasi terbuka (banner), background (notifikasi sistem), terminated biasa (bukan Force Stop; tap notifikasi membuka app). SS ketiganya. Perlu perangkat Google Play Services dan izin notifikasi. Jika Force Stop, buka ulang dulu.
8. Uji logout sambil online agar token dapat dihapus; mode reminder global di perangkat. Tes Console dapat langsung menarget token walau reminder dimatikan.
9. flutter analyze; flutter test. Simpan keluaran nyata sebagai bukti.

## C. Pengingat otomatis (opsional, bukan syarat untuk uji FCM dasar)
functions/index.js adalah contoh backend scheduler setiap satu menit yang memeriksa jam lokal berdasarkan offset tersimpan, melewatkan habit selesai/dihapus, dan mengirim pesan generik. Membutuhkan Cloud Functions v2 / Cloud Scheduler dan kemungkinan billing Blaze. Jalankan hanya setelah pemilik setuju terhadap biaya, dan pahami bahwa scan record per menit menimbulkan reads; ini prototipe skala kecil. Marker harian mencegah duplikasi biasa tetapi kegagalan pengiriman setelah marker dibuat tidak otomatis dicoba ulang. Offset tidak mengikuti perpindahan zona waktu otomatis hingga habit diedit. Tidak ada deployment yang dilakukan.
Jika disetujui: cd functions; npm install; cd ..; firebase deploy --only functions:dailyReminder --project ID_PROYEK_ANDA. Untuk berhenti, nonaktifkan/delete scheduler dan function dari console. Gunakan uji Console dulu tanpa billing.

## D. Langkah pengujian dan rilis
Ikuti TESTING_DEVTOOLS.md dan RELEASE.md. Tidak diperlukan source code tahap lain.
