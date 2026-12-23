# BioMori 🌿

A Flutter mobile app for wildlife and tree spotting, built for **ISB26603 Mobile and Ubiquitous Computing** (SDG 15: Life on Land).

## ✨ Features

- 📸 **Log sightings** — Capture photos using your camera or gallery.
- 📍 **GPS & location** — Automatically record coordinates and place names using OpenStreetMap.
- 🌳 **Species collection** — Discover 25 Malaysian species, plus additional species through iNaturalist search.
- 🏆 **Points & badges** — Earn points with rarity multipliers and unlock 7 badges.
- 🗺️ **Sightings map** — View your recorded sightings on an interactive map.
- 💾 **Offline storage** — Sighting data is stored locally using SQLite.

> **Note:** The login screen is a prototype and does not provide actual authentication.

## 🛠️ Tech Stack

| Technology | Purpose |s
|---|---|
| Flutter & Dart | Mobile application |
| SQLite | Local database |
| iNaturalist API | Species search |
| OpenStreetMap | Map tiles and place names |
| flutter_map | Interactive sightings map |
| GPS | Location tracking |

## 📁 Project Structure

```text
lib/
├── data/          # Sighting model and SQLite helper (database version 3)
├── services/      # Device, species search, place name, points, badges and session
├── screens/       # Application screens
├── utils/         # Shared helpers (date formatting)
└── species.dart   # Seed species with conservation status and local rarity

assets/            # Images and other assets
android/           # Android platform configuration
pubspec.yaml       # Dependencies and project configuration
```

## 📋 Prerequisites

- Windows 10/11
- [Git](https://git-scm.com/)
- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows)
- [Android Studio](https://developer.android.com/studio/)
- [VS Code](https://code.visualstudio.com/) with the Flutter extension (optional)

**Flutter version used by the team:** `3.50.2 (stable)`

> Install Flutter and the Android SDK in folders without spaces or `&` in the path (e.g. `C:\src\flutter`). Special characters in PATH can cause problems with `flutter.bat`.

## 🚀 Getting Started

### 1. Clone the repository

```bash
git clone <repo-url>
cd BioMori
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Set up Android SDK

In Android Studio, open **SDK Manager** and install:

- A recent Android SDK platform
- Android SDK Command-line Tools (latest)
- Android SDK Platform-Tools and Build-Tools

Accept Android licenses:

```bash
flutter doctor --android-licenses
```

Check your setup:

```bash
flutter doctor
```

The **Android toolchain** should be ready. Chrome and Visual Studio warnings can be ignored if you are only targeting Android.

### 4. Run the application

```bash
flutter run
```

If multiple devices are connected:

```bash
flutter devices
flutter run -d <device-id>
```

## 📱 Testing

### Physical Android device (recommended)

1. Enable Developer options.
2. Enable USB debugging.
3. Connect your phone via USB.
4. Confirm the device appears using `flutter devices`.

### Android Emulator

1. Open Android Studio's **Device Manager**.
2. Create a **Pixel 8** emulator.
3. Start the emulator and run `flutter run`.

Additional emulator settings:

- **Camera:** Set the front/back camera to `VirtualScene` or `Webcam0` in the AVD's advanced settings.
- **Location:** Open the emulator's `...` panel, select **Location**, and set simulated GPS coordinates.

## 🌐 Internet & Offline Usage

BioMori uses internet connectivity for:

- OpenStreetMap map tiles.
- iNaturalist species search.
- OpenStreetMap place-name lookup.

**Logging sightings and accessing locally stored data work offline.**

## 👥 Team Workflow

- Always run `git pull` before starting work.
- Communicate changes to `pubspec.yaml` to avoid dependency conflicts.
- Do not commit machine-specific files such as `local.properties`, `build/`, `.dart_tool/` or `.idea/`.
- Use feature branches and pull requests instead of committing directly to `main`.

## 🔧 Troubleshooting

| Problem | Solution |
|---|---|
| `flutter` prints NET help text or "Unable to find git" | Check PATH for `&` or other special characters. Remove them and reopen the terminal. |
| `Unable to locate Android SDK` | Run `flutter config --android-sdk "<your SDK path>"`. |
| `flutter emulators` shows nothing | Start the emulator through Android Studio's Device Manager. |
| Emulator stays black | Try `-gpu angle_indirect` or `-gpu swiftshader_indirect`. |
| Build errors after pulling changes | Run `flutter clean`, then `flutter pub get`. |

## 📚 Data Credits

- Map data: [© OpenStreetMap contributors](https://www.openstreetmap.org/copyright).
- Species information: [iNaturalist](https://www.inaturalist.org/).
