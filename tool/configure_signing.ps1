# Use only on the standard Android scaffold created by setup.ps1.
$ErrorActionPreference='Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
if (!(Test-Path 'android/key.properties')) {throw 'Copy tool/key.properties.example to android/key.properties and fill in your own keystore details.'}
$props=Get-Content 'android/key.properties' -Raw
foreach($k in @('storeFile','storePassword','keyPassword','keyAlias')){
  if($props -notmatch "(?m)^$k\s*=\s*\S+"){throw "Missing property: $k"}
}
if($props -match 'CHANGE_ME|USERNAME'){throw 'Replace all placeholders in android/key.properties.'}
$gradle='android/app/build.gradle.kts'
if(!(Test-Path $gradle)){$gradle='android/app/build.gradle'}
if(!(Test-Path $gradle)){throw 'Run setup.ps1 first.'}
$g=Get-Content $gradle -Raw
if($g.Contains('// KEBIASAANKU_RELEASE_SIGNING')){Write-Host 'Release signing already configured.';return}
if($g -match 'signingConfigs\s*\{'){throw 'Existing signing configuration detected. Review manually to avoid overwriting your release key.'}
if($gradle.EndsWith('.kts')){
  $debug='signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)'
  if($g -notmatch $debug){throw 'Standard debug signing configuration missing; use docs/RELEASE.md manual steps.'}
  $g="import java.util.Properties`nimport java.io.FileInputStream`n"+$g
  $header=@'
  // KEBIASAANKU_RELEASE_SIGNING
  val keystoreProperties = Properties()
  val keystorePropertiesFile = rootProject.file("key.properties")
  if (keystorePropertiesFile.exists()) {
      FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
  }
'@
  $config=@'
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }
'@
  $g=$g -replace '(?m)^android\s*\{', ($header+"`nandroid {")
  $g=$g -replace '(?m)^\s*buildTypes\s*\{', ("`n"+$config+"`n    buildTypes {")
  $g=$g -replace $debug,'signingConfig = signingConfigs.getByName("release")'
}else{
  $debug='signingConfig\s*(=\s*)?signingConfigs\.debug'
  if($g -notmatch $debug){throw 'Standard debug signing configuration missing; use docs/RELEASE.md manual steps.'}
  $g="import java.util.Properties`nimport java.io.FileInputStream`n"+$g
  $header=@'
  // KEBIASAANKU_RELEASE_SIGNING
  def keystoreProperties = new Properties()
  def keystorePropertiesFile = rootProject.file('key.properties')
  if (keystorePropertiesFile.exists()) {
      keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
  }
'@
  $config=@'
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
'@
  $g=$g -replace '(?m)^android\s*\{', ($header+"`nandroid {")
  $g=$g -replace '(?m)^\s*buildTypes\s*\{', ("`n"+$config+"`n    buildTypes {")
  $g=$g -replace $debug,'signingConfig signingConfigs.release'
}
if($g -notmatch 'signingConfigs\s*\{' -or $g -notmatch '// KEBIASAANKU_RELEASE_SIGNING'){throw 'Gradle layout not supported. No changes saved.'}
Copy-Item $gradle "$gradle.before-signing.bak"
[System.IO.File]::WriteAllText((Resolve-Path $gradle).Path,$g)
Write-Host 'Release signing configured. Keep key.properties and keystore private.'
