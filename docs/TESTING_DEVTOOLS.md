# Modul 11 — Testing dan Debugging
## A. Automated tests (jangan mengklaim lulus tanpa hasil nyata)
```powershell
dart format lib test integration_test
flutter analyze
flutter test
flutter devices
flutter test integration_test/app_test.dart -d ID_DEVICE
```
- 8 unit test fondasi: model, validator, tema, CRUD dan streak.
- 5 unit test API: JSON quote, GET, empty, HTTP error, POST menggunakan MockClient.
- 4 widget test: Welcome → Login, form kosong, daftar → tambah → detail → centang, statistik dan dark mode.
- 1 integration test di Android: alur UI tambah/centang/simpan SQLite/baca ulang/hapus; database memakai owner test unik, membersihkan row test. Ini menguji UI dan storage, bukan server Firebase.
- Ketentuan flutter analyze tanpa error; perbaiki error/warning nyata yang muncul. Skrip release memakai --no-fatal-infos (info lint bukan error); target tetap nol error dan warning.

## B. DevTools — dokumentasi bukti sendiri
1. `flutter run`. Buka link DevTools yang muncul di terminal atau VS Code > Dart: Open DevTools.
2. Inspector: cek widget tree pada dashboard dan detail, pilih widget kartu; uji ukuran layar berbeda (portrait, ukuran kecil). SS tree/highlight; catat temuan faktual.
3. Performance: untuk frame timing gunakan `flutter run --profile` jika perangkat mendukung. Record ketika buka Statistik, scroll daftar, dan edit. SS timeline serta frame chart; jelaskan jika ada frame lambat berdasarkan hasil nyata.
4. Memory: rekam sebelum/sesudah membuka halaman form berulang dan gunakan GC jika diperlukan. SS grafik heap. Catat perubahan nyata, tidak menyimpulkan leak hanya karena memori meningkat sekali.
5. Network: kembali ke mode debug bila dibutuhkan. Mulai record, refresh quote, kirim POST. SS request/response dan durasi (jangan tampilkan token). Firebase native SDK mungkin tidak tercatat di Network panel; gunakan Firebase Console untuk bukti cloud. Jangan mengklaim record yang tidak tampil.
6. Tulis setiap panel: skenario, temuan aktual, perbaikan bila ada, hasil uji ulang. Jangan pakai angka simulasi sebagai bukti.

## C. Pengujian manual (Firebase)
Ikuti FIREBASE.md untuk login, register, restart tanpa login, CRUD, antrean offline, realtime antar perangkat, dua akun terpisah, Rules Playground, FCM pada foreground/background/terminated. Uji permission notifikasi dan logo/splash pada emulator atau HP.
