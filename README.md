<div align="center">

# 🌿 BioMori

**A Flutter app for spotting and recording wildlife and plants**

![Flutter](https://img.shields.io/badge/Flutter-3.50.2-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?logo=sqlite&logoColor=white)
![SDG 15](https://img.shields.io/badge/SDG%2015-Life%20on%20Land-56C02B)

ISB26603 Mobile and Ubiquitous Computing · Universiti Kuala Lumpur

[Features](#-features) · [Getting Started](#-getting-started) · [Database](#️-database) · [Troubleshooting](#-troubleshooting)

</div>

---

## 📖 About

BioMori helps users discover, record and learn about local wildlife and plants. It supports **SDG 15: Life on Land** by building awareness of biodiversity.

## ✨ Features

### 👤 User
- 🔐 Register, log in, log out and edit your display name
- 📸 Log sightings with a camera or gallery photo
- 📍 Record GPS coordinates and place names
- ✏️ View, edit and delete your sightings
- 🌳 Collect 26 Malaysian species, or search for more on iNaturalist
- 🗺️ View sightings on an interactive map

### 🛠️ Admin
- 📊 View totals for users, sightings and species
- 📋 View, update and delete all sightings
- 🗺️ See every recorded location on one map

## 🏆 Points & Badges

| Sighting | Base points |
|---|---|
| New species | 50 |
| Repeat species | 5 |

Rarity multipliers: **Common ×1**, **Uncommon ×2**, **Rare ×4**

**9 badges:** First sighting, 5 species, Collector, Plant lover, Rare find, Guardian, Explorer, Nature Enthusiast and Biodiversity Explorer.

## 🧰 Tech Stack

| Technology | Purpose |
|---|---|
| Flutter & Dart | Mobile app development |
| sqflite (SQLite) | Local database |
| cryptography | Password hashing (PBKDF2) |
| shared_preferences | Remembering the logged-in user |
| image_picker | Camera and gallery photos |
| geolocator | GPS coordinates |
| flutter_map | Interactive map |
| http | API requests |
| OpenStreetMap | Map tiles and place names |
| iNaturalist API | Species search |

## 📁 Project Structure

```text
BioMori/
├── android/             # Android configuration
├── assets/              # Images and other assets
├── ios/                 # iOS configuration
├── lib/
│   ├── data/            # User and sighting models, SQLite helper
│   ├── screens/         # Application screens
│   ├── services/        # Auth, device, species, place, points and badges
│   ├── utils/           # Date formatting
│   ├── home_screen.dart # Home tab
│   ├── main_screen.dart # Bottom navigation
│   ├── main.dart        # App entry point
│   ├── species.dart     # Built-in species data
│   └── theme.dart       # Colours and styling
├── test/                # Tests
├── pubspec.yaml         # Dependencies
└── README.md
```

## 🗄️ Database

| Table | Stores |
|---|---|
| `users` | Username, display name, salt, password hash, role |
| `sightings` | Species, type, photo path, location, notes, date |

One user can have many sightings (`sightings.userId` → `users.id`).

## 🚀 Getting Started

### Prerequisites

- Windows 10/11
- [Git](https://git-scm.com/)
- [Flutter SDK](https://docs.flutter.dev/get-started/install/windows) (team version: `3.50.2 stable`)
- [Android Studio](https://developer.android.com/studio/)
- [VS Code](https://code.visualstudio.com/) with the Flutter extension (optional)

> [!TIP]
> Install Flutter and the Android SDK in paths without spaces or `&`, such as `C:\src\flutter`.

### Installation

```bash
git clone <repo-url>
cd BioMori
flutter pub get
```

### Android SDK Setup

In Android Studio's **SDK Manager**, install a recent SDK platform, Command-line Tools, Platform-Tools and Build-Tools. Then run:

```bash
flutter doctor --android-licenses
flutter doctor
```

### Run

```bash
flutter run
```

For multiple devices:

```bash
flutter devices
flutter run -d <device-id>
```

## 🔑 Demo Admin Account

| Username | Password |
|---|---|
| `admin` | `Admin@12345` |

> [!NOTE]
> For demonstration only. Accounts are stored on the device with salted, hashed passwords. There is no server-side authentication.

## 📱 Testing

**Physical device (recommended):** enable Developer options and USB debugging, connect your phone, then run `flutter devices`.

**Emulator:** create a Pixel 8 in **Device Manager**, then run `flutter run`.
- Camera: set to `VirtualScene` or `Webcam0` in advanced settings
- Location: set coordinates under `...` → **Location**

## 🌐 Offline Usage

| Works offline | Needs internet |
|---|---|
| Accounts and login | Map tiles |
| Logging and managing sightings | iNaturalist search |
| Points and badges | Place-name lookup |

## 👥 Team Workflow

- Run `git pull` before starting work
- Tell the team about `pubspec.yaml` changes
- Don't commit `local.properties`, `build/`, `.dart_tool/` or `.idea/`
- Use feature branches and pull requests, not direct commits to `main`

## 🔧 Troubleshooting

| Problem | Solution |
|---|---|
| `flutter` shows NET help or "Unable to find git" | Remove `&` and other special characters from PATH, then reopen the terminal |
| `Unable to locate Android SDK` | Run `flutter config --android-sdk "<sdk-path>"` |
| No emulators listed | Start one from Device Manager |
| Black emulator screen | Try `-gpu angle_indirect` or `-gpu swiftshader_indirect` |
| Build errors after pulling | Run `flutter clean`, then `flutter pub get` |

## 📚 Credits

- Map data © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright)
- Species information from [iNaturalist](https://www.inaturalist.org/)