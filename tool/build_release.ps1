param([Parameter(Mandatory=$true)][string]$DeviceId)
$ErrorActionPreference='Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
function RunFlutter {
  & flutter @args
  if ($LASTEXITCODE -ne 0) {throw "Flutter command failed. Release stopped."}
}
if((Get-Content 'lib/firebase_options.dart' -Raw) -match 'Placeholder only'){throw 'Run flutterfire configure first.'}
if(!(Test-Path 'android/key.properties')){throw 'Set your upload keystore before building.'}
& "$PSScriptRoot/configure_signing.ps1"
RunFlutter clean
RunFlutter pub get
RunFlutter analyze --no-fatal-infos
RunFlutter test
RunFlutter test integration_test/app_test.dart -d $DeviceId
RunFlutter build apk --release
RunFlutter build appbundle --release
Write-Host 'APK: build/app/outputs/flutter-apk/app-release.apk'
Write-Host 'AAB: build/app/outputs/bundle/release/app-release.aab'
Write-Host 'Install and test the signed APK on a device before submitting.'
