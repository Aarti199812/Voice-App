# Generates Android / iOS / Windows folders, then adds microphone permissions.
$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)

function Find-Flutter {
    $cmd = Get-Command flutter -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        "$env:LOCALAPPDATA\flutter\bin\flutter.bat",
        "$env:USERPROFILE\flutter\bin\flutter.bat",
        "$env:USERPROFILE\develop\flutter\bin\flutter.bat",
        "$env:USERPROFILE\development\flutter\bin\flutter.bat",
        "C:\flutter\bin\flutter.bat",
        "C:\src\flutter\bin\flutter.bat",
        "C:\tools\flutter\bin\flutter.bat"
    )
    foreach ($path in $candidates) {
        if (Test-Path $path) { return $path }
    }
    return $null
}

$flutter = Find-Flutter
if (-not $flutter) {
    Write-Host ""
    Write-Host "Flutter SDK nahi mila."
    Write-Host "Install: https://docs.flutter.dev/get-started/install/windows"
    Write-Host "Install ke baad naya terminal kholo aur yahi script dubara chalao:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File tool\bootstrap.ps1"
    exit 1
}

Write-Host "Using Flutter: $flutter"
& $flutter --version

Write-Host "`nGenerating platform folders..."
& $flutter create --org com.clarion --project-name clarion --platforms=android,ios,windows,web .

$manifestPath = "android\app\src\main\AndroidManifest.xml"
if (Test-Path $manifestPath) {
    $manifest = Get-Content $manifestPath -Raw
    if ($manifest -notmatch "RECORD_AUDIO") {
        $manifest = $manifest -replace "<manifest([^>]*)>", @"
<manifest`$1>
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS"/>
    <uses-permission android:name="android.permission.WAKE_LOCK"/>
"@
    }
    $manifest = $manifest -replace 'android:label="[^"]+"', 'android:label="Clarion"'
    Set-Content -Path $manifestPath -Value $manifest -NoNewline
    Write-Host "Patched AndroidManifest.xml"
}

$gradleKts = "android\app\build.gradle.kts"
$gradleGroovy = "android\app\build.gradle"
if (Test-Path $gradleKts) {
    $gradle = Get-Content $gradleKts -Raw
    $gradle = $gradle -replace "minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24"
    Set-Content -Path $gradleKts -Value $gradle -NoNewline
} elseif (Test-Path $gradleGroovy) {
    $gradle = Get-Content $gradleGroovy -Raw
    $gradle = $gradle -replace "minSdk(?:Version)?\s+flutter\.minSdkVersion", "minSdk 24"
    Set-Content -Path $gradleGroovy -Value $gradle -NoNewline
}

$plistPath = "ios\Runner\Info.plist"
if (Test-Path $plistPath) {
    $plist = Get-Content $plistPath -Raw
    if ($plist -notmatch "NSMicrophoneUsageDescription") {
        $plist = $plist -replace "</dict>", @"
	<key>NSMicrophoneUsageDescription</key>
	<string>Clarion needs the microphone to record voice notes.</string>
</dict>
"@
        Set-Content -Path $plistPath -Value $plist -NoNewline
        Write-Host "Patched ios/Runner/Info.plist"
    }
}

Write-Host "`nFetching packages..."
& $flutter pub get

Write-Host "`nDone. Run the app with:"
Write-Host "  flutter run"
Write-Host "Windows pe test:  flutter run -d windows"
Write-Host "Phone pe: USB debugging on karke `flutter devices` dekho."
