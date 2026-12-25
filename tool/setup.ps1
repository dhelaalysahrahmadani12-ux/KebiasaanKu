# Jalankan dari project folder setelah mengekstrak ZIP.
# Scaffold Android dibuat dengan Flutter SDK lokal; file lib/ tidak diganti.
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (!(Test-Path 'android')) {
  $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('kebiasaanku_scaffold_' + [guid]::NewGuid().ToString('N'))
  flutter create --project-name kebiasaanku --org com.mahasiswa --platforms android $temp
  if ($LASTEXITCODE -ne 0) { throw 'flutter create gagal. Periksa flutter doctor.' }
  Copy-Item (Join-Path $temp 'android') . -Recurse
  Copy-Item (Join-Path $temp '.metadata') .
  Remove-Item $temp -Recurse -Force
}
$manifest='android/app/src/main/AndroidManifest.xml'
$content=Get-Content $manifest -Raw
$content=$content -replace 'android:label="kebiasaanku"','android:label="KebiasaanKu"'
if ($content -notmatch 'android.permission.INTERNET') {
  $content=$content -replace '<application', ('<uses-permission android:name="android.permission.INTERNET" />' + "`n    <application")
}
if ($content -notmatch 'android.permission.POST_NOTIFICATIONS') {
  $content=$content -replace '<application', ('<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />' + "`n    <application")
}
[System.IO.File]::WriteAllText((Resolve-Path $manifest).Path,$content)
# Set minimum Android API 24 for compatibility with Firebase.
$gradle = 'android/app/build.gradle.kts'
if (!(Test-Path $gradle)) { $gradle='android/app/build.gradle' }
$g=Get-Content $gradle -Raw
$g=$g -replace 'minSdk\s*=\s*flutter.minSdkVersion','minSdk = 24'
$g=$g -replace 'minSdkVersion\s+flutter.minSdkVersion','minSdkVersion 24'
[System.IO.File]::WriteAllText((Resolve-Path $gradle).Path,$g)
flutter pub get
if ($LASTEXITCODE -ne 0){ throw 'flutter pub get gagal.' }
dart run flutter_launcher_icons
if ($LASTEXITCODE -ne 0){ throw 'Pembuatan launcher icon gagal.' }
dart run flutter_native_splash:create
if ($LASTEXITCODE -ne 0){ throw 'Pembuatan splash screen gagal.' }
Write-Host 'Setup selesai. Lanjutkan firebase login dan flutterfire configure sebelum flutter run.'
