# BioMori

A Flutter mobile app for wildlife and tree spotting, built for ISB26603 Mobile and Ubiquitous Computing (SDG 15: Life on Land).

## Prerequisites

- Windows 10/11
- [Git](https://git-scm.com)
- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows) (use the version below)
- [Android Studio](https://developer.android.com/studio) (for the Android SDK and emulator)
- VS Code with the **Flutter** extension (optional, recommended)

**Flutter version used by the team:** 3.50.2 (stable)

> Install Flutter and the Android SDK in folders with **no spaces and no `&`** in the path (for example `C:\src\flutter`). Special characters in PATH can break `flutter.bat` in cmd.

## Setup

1. Install Flutter and add `flutter\bin` to your PATH.
2. In Android Studio, open **SDK Manager** and install:
   - one recent Android SDK platform
   - Android SDK Command-line Tools (latest)
   - Android SDK Platform-Tools and Build-Tools
3. Accept the Android licenses:
   ```
   flutter doctor --android-licenses
   ```
4. Check your setup:
   ```
   flutter doctor
   ```
   The **Android toolchain** must be green. Chrome and Visual Studio warnings can be ignored.

## Run the app

```
git clone <repo-url>
cd BioMori
flutter pub get
flutter run
```

If more than one device is listed, choose the Android one, or run `flutter run -d <device-id>`.

## Test devices

- **Physical phone (recommended):** enable Developer options, then USB debugging, plug it in, and confirm it appears in `flutter devices`.
- **Emulator:** in Android Studio open **Device Manager**, create a **Pixel 8**, and start it. Then run `flutter run`.
  - Camera: set front/back camera to *VirtualScene* or *Webcam0* in the AVD's advanced settings.
  - Location: use the emulator's `...` panel, then the *Location* tab, to set fake GPS coordinates.

## Project structure

```
lib/          Dart source code
assets/       Images and other assets
android/      Android platform config
pubspec.yaml  Dependencies
```

## Team workflow

- Pull before you push: `git pull` before starting work.
- Announce changes to `pubspec.yaml`, since it causes the most merge conflicts.
- Do **not** commit machine-specific files: `local.properties`, `build/`, `.dart_tool/`, `.idea/`. The default Flutter `.gitignore` covers these.
- Use feature branches and open pull requests instead of committing straight to `main`.

## Troubleshooting

| Problem | Fix |
|---|---|
| `flutter` prints `NET` help text and "Unable to find git" | A PATH entry contains `&` or another special character. Remove it and open a new terminal. |
| `Unable to locate Android SDK` | Run `flutter config --android-sdk "<your SDK path>"`. |
| `flutter emulators` shows nothing | Start the emulator from Android Studio's Device Manager instead. |
| Emulator stays black | Launch with `-gpu angle_indirect` or `-gpu swiftshader_indirect`. |
| Build errors after pulling | Run `flutter clean` then `flutter pub get`. |

## Team
