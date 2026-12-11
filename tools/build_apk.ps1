<#
  NOVA AI - build a release APK on Windows.

  Usage (PowerShell, from anywhere):
    .\tools\build_apk.ps1 -GatewayUrl https://nova-gateway-xxxx.a.run.app

  What it does (and what it never does):
  - creates the android/ folder ONLY if it does not exist (package id com.novaai.app)
  - sets app name "NOVA AI", adds INTERNET permission, raises minSdk to >= 23 (Firebase)
  - wires release signing to android\key.properties IF that file exists (otherwise debug-signed test APK)
  - NEVER creates, moves or overwrites a keystore; NEVER writes passwords anywhere
  - runs: flutter pub get, flutter analyze, flutter test, flutter build apk --release
  - copies the result to NOVA_AI.apk in the project root and prints path, size and SHA-256

  NOT TESTED by the author (no Flutter SDK in the build workspace). Read the output carefully.
#>
param(
  [string]$GatewayUrl = "",
  [switch]$SkipTests
)

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
$utf8 = New-Object System.Text.UTF8Encoding $false
function Step($m) { Write-Host "`n== $m" -ForegroundColor Cyan }
function Fail($m) { Write-Host "`nSTOP: $m" -ForegroundColor Red; exit 1 }
function Warn($m) { Write-Host "WARNING: $m" -ForegroundColor Yellow }

Step "1. Tools"
foreach ($t in "flutter", "java") {
  if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { Fail "'$t' not found in PATH. Install it first (PHASE1_PLAN.md section 10)." }
}
flutter --version

Step "2. flutter doctor (read the Android toolchain line)"
flutter doctor -v
Write-Host "If 'Android toolchain' shows [X], fix it first: flutter doctor --android-licenses" -ForegroundColor Yellow

Step "3. Android project (package id com.novaai.app)"
if (-not (Test-Path "android")) {
  $tmp = Join-Path $env:TEMP "nova_android_scaffold"
  if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
  # --project-name app + --org com.novaai  =>  applicationId com.novaai.app
  flutter create --org com.novaai --project-name app --platforms=android $tmp
  if ($LASTEXITCODE -ne 0) { Fail "flutter create failed." }
  Copy-Item (Join-Path $tmp "android") "android" -Recurse
  Remove-Item $tmp -Recurse -Force
  Write-Host "Created android/ folder."
} else {
  Write-Host "android/ already exists: leaving it as is."
}

$gradleFile = if (Test-Path "android\app\build.gradle.kts") { "android\app\build.gradle.kts" } elseif (Test-Path "android\app\build.gradle") { "android\app\build.gradle" } else { Fail "No android\app\build.gradle(.kts) found." }
$gradle = [IO.File]::ReadAllText((Resolve-Path $gradleFile))
if ($gradle -notmatch 'com\.novaai\.app') {
  Fail "Package id is NOT com.novaai.app in $gradleFile. Check applicationId/namespace manually."
}
Write-Host "Package id OK: com.novaai.app"

# App name + INTERNET permission (release builds do not have INTERNET by default!)
$manifestPath = (Resolve-Path "android\app\src\main\AndroidManifest.xml")
$manifest = [IO.File]::ReadAllText($manifestPath)
$manifest = [regex]::Replace($manifest, 'android:label="[^"]*"', 'android:label="NOVA AI"', 1)
if ($manifest -notmatch 'android.permission.INTERNET') {
  $manifest = $manifest -replace '(<application)', "<uses-permission android:name=`"android.permission.INTERNET`"/>`n    `$1"
}
[IO.File]::WriteAllText($manifestPath, $manifest, $utf8)

# Firebase plugins need minSdk >= 23
if ($gradleFile.EndsWith(".kts")) {
  $g = [IO.File]::ReadAllText((Resolve-Path $gradleFile))
  if ($g -match 'minSdk = flutter\.minSdkVersion') {
    $g = $g -replace 'minSdk = flutter\.minSdkVersion', 'minSdk = maxOf(23, flutter.minSdkVersion)'
    [IO.File]::WriteAllText((Resolve-Path $gradleFile), $g, $utf8)
    Write-Host "minSdk raised to >= 23."
  }
}

Step "4. Release signing"
$keyProps = "android\key.properties"
if ($gradleFile.EndsWith(".kts")) {
  $g = [IO.File]::ReadAllText((Resolve-Path $gradleFile))
  if ($g -notmatch 'keystoreProperties') {
    Copy-Item $gradleFile "$gradleFile.bak" -Force
    $header = @'
import java.util.Properties
import java.io.FileInputStream

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

'@
    $signing = @'
    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

'@
    $g2 = $header + $g
    $g2 = [regex]::Replace($g2, '(?m)^(\s*)buildTypes \{', { param($m) $signing + $m.Groups[1].Value + 'buildTypes {' }, 1)
    $g2 = $g2 -replace 'signingConfig = signingConfigs\.getByName\("debug"\)', 'signingConfig = if (keystorePropertiesFile.exists()) signingConfigs.getByName("release") else signingConfigs.getByName("debug")'
    if ($g2 -match 'create\("release"\)' -and $g2 -match 'keystorePropertiesFile\.exists\(\)\) signingConfigs') {
      [IO.File]::WriteAllText((Resolve-Path $gradleFile), $g2, $utf8)
      Write-Host "Signing wired to android\key.properties (backup: $gradleFile.bak)."
    } else {
      Copy-Item "$gradleFile.bak" $gradleFile -Force
      Warn "Could not patch $gradleFile automatically; restored. Add the signing block by hand (see ANDROID_BUILD.md)."
    }
  } else {
    Write-Host "Signing already configured."
  }
} else {
  Warn "Groovy build.gradle detected: add the signing block by hand (see ANDROID_BUILD.md)."
}

$signedWithRelease = Test-Path $keyProps
if ($signedWithRelease) {
  Write-Host "android\key.properties found: APK will be signed with YOUR release key."
} else {
  Warn "No android\key.properties: the APK will be signed with the DEBUG key. Fine for testing on your phone; NOT for the Play Store. See ANDROID_BUILD.md to create your own keystore (the script never creates one)."
}

Step "5. Firebase / Gateway checks"
if (-not (Test-Path "android\app\google-services.json")) {
  Warn "android\app\google-services.json is missing. The APK will build and open, but Chat will say 'Firebase is not configured'. See backend\SETUP.md step 3."
}
if ([string]::IsNullOrWhiteSpace($GatewayUrl)) {
  Warn "No -GatewayUrl given. Chat will say 'AI Gateway address is not configured'."
}

Step "6. flutter pub get"
flutter pub get
if ($LASTEXITCODE -ne 0) { Fail "pub get failed. Read the message above (usually a package version conflict)." }

Step "7. flutter analyze (errors stop the build; infos/warnings do not)"
flutter analyze --no-fatal-infos --no-fatal-warnings
if ($LASTEXITCODE -ne 0) { Fail "flutter analyze found ERRORS. Fix them (send me the output) before building." }

if (-not $SkipTests) {
  Step "8. flutter test"
  flutter test
  if ($LASTEXITCODE -ne 0) { Fail "Tests failed. Send me the output, or re-run with -SkipTests to build anyway." }
}

Step "9. flutter build apk --release"
$buildArgs = @("build", "apk", "--release")
if (-not [string]::IsNullOrWhiteSpace($GatewayUrl)) { $buildArgs += "--dart-define=NOVA_GATEWAY_URL=$GatewayUrl" }
& flutter @buildArgs
if ($LASTEXITCODE -ne 0) { Fail "Build failed. Copy the LAST 40 lines of the output and send them to me." }

Step "10. Verify output"
$built = "build\app\outputs\flutter-apk\app-release.apk"
if (-not (Test-Path $built)) { Fail "Build said OK but $built does not exist." }
Copy-Item $built "NOVA_AI.apk" -Force
$f = Get-Item "NOVA_AI.apk"
if ($f.Length -lt 1MB) { Fail "NOVA_AI.apk is suspiciously small ($($f.Length) bytes)." }
Write-Host ("File   : " + $f.FullName)
Write-Host ("Size   : {0:N1} MB" -f ($f.Length / 1MB))
Write-Host ("SHA-256: " + (Get-FileHash $f.FullName -Algorithm SHA256).Hash)
Write-Host ("Signed : " + $(if ($signedWithRelease) { "release key (key.properties)" } else { "DEBUG key (test only)" }))

$sdk = $env:ANDROID_HOME; if (-not $sdk) { $sdk = $env:ANDROID_SDK_ROOT }; if (-not $sdk) { $sdk = Join-Path $env:LOCALAPPDATA "Android\Sdk" }
$apksigner = Get-ChildItem (Join-Path $sdk "build-tools") -Recurse -Filter apksigner.bat -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | Select-Object -First 1
if ($apksigner) { & $apksigner.FullName verify --print-certs $f.FullName } else { Warn "apksigner not found; skipped signature verification." }

Write-Host "`nDONE. Copy NOVA_AI.apk to your phone and install it (allow 'install unknown apps')." -ForegroundColor Green
