# Clarion

Studio-style voice recorder built with Flutter. Record, pause, play, rename, favourite, share, and delete notes. Audio stays on the device.

## Hindi — pehle yeh chalao

1. Flutter install karo: https://docs.flutter.dev/get-started/install/windows
2. Is folder mein naya terminal kholo
3. Platform files + microphone permission ke liye:

```powershell
powershell -ExecutionPolicy Bypass -File tool\bootstrap.ps1
```

4. App run karo:

```powershell
flutter run -d windows
```

Phone pe chalane ke liye USB debugging on karo, phir `flutter run`.

## Features

- One-tap capture with live waveform and pause/resume
- Library grouped by Today / Yesterday / This week
- Search and favorites
- In-app player with seek, ±10s skip, and speed control
- Share or swipe-to-delete
- Quality presets: Standard / High / Studio
- Echo cancellation and noise suppression (where the OS supports them)

## Setup (Windows)

Flutter is required. This machine did not have the SDK on PATH when the app was written.

1. Install Flutter: https://docs.flutter.dev/get-started/install/windows
2. Open a new terminal in this folder
3. Generate Android / iOS / Windows project files and mic permissions:

```powershell
powershell -ExecutionPolicy Bypass -File tool\bootstrap.ps1
```

4. Run:

```powershell
flutter pub get
flutter test
flutter run
```

- Windows desktop: `flutter run -d windows`
- Android phone: enable USB debugging, then `flutter devices` and `flutter run`
- Android emulator: install one from Android Studio (SDK is already at `%LOCALAPPDATA%\Android\Sdk`)

If `bootstrap.ps1` cannot find Flutter, add `flutter\bin` to PATH and run the script again.

## Manual permission notes

If you skip the bootstrap script and run `flutter create` yourself, add:

**Android** `android/app/src/main/AndroidManifest.xml`

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS"/>
<uses-permission android:name="android.permission.WAKE_LOCK"/>
```

Set `minSdk = 24` in `android/app/build.gradle.kts` (or `build.gradle`).

**iOS** `ios/Runner/Info.plist`

```xml
<key>NSMicrophoneUsageDescription</key>
<string>Clarion needs the microphone to record voice notes.</string>
```

## App map

| Path | Role |
| --- | --- |
| `lib/screens/library_screen.dart` | Home library, search, record CTA |
| `lib/screens/recorder_screen.dart` | Full-screen studio |
| `lib/screens/settings_screen.dart` | Quality and capture options |
| `lib/state/` | Recording, playback, library, settings |
| `lib/services/library_store.dart` | JSON index + `.m4a` files in app documents |

Recordings are stored under the app documents directory in `clarion/recordings/`.
