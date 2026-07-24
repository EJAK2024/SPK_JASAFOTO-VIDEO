# MemoryLens - Agent Guide

## Project Overview
Flutter prototype for "SPK Pemilihan Jasa Foto & Video Terbaik untuk Mahasiswa" (SAW-based decision support system). **Mock/prototype only** — no backend, no real auth.

## Key Facts

### Auth (Simulated)
- **Login** (`lib/screens/login_screen.dart`): Validates against `MockData.akun` (`lib/services/mock_data.dart:8-14`). 2 hardcoded accounts:
  - `user@demo.com` / `password123` (Budi Santoso)
  - `admin@memorylens.com` / `admin123` (Admin MemoryLens)
- **Register** (`lib/screens/register_screen.dart`): Calls `LocalDatabase.registerEmail()` then navigates to `HomeScreen`.
- **Logout** (`lib/screens/profil_screen.dart:125-132`): Uses `MaterialPageRoute` to `LoginScreen`.

### Architecture
- **No state management** (no Provider, Riverpod, Bloc, etc.)
- **Data persistence**: All data stored in `SharedPreferences` via `LocalDatabase` class (`lib/services/local_database.dart`)
- **Seed data**: `MockData` (`lib/services/mock_data.dart`) provides initial 5 services, 7 criteria, ratings, reviews — seeded on first app launch
- **SAW algorithm** in `lib/utils/saw_calculation.dart` — `hitungNormalisasi()`, `hitungSkorJasa()`, `hitungRanking()`
- **Navigation**: Direct `MaterialPageRoute` navigations, no named routes
- **No networking** — `http` package declared in pubspec.yaml but never imported

### Commands
```bash
flutter run           # Run on connected device/emulator
flutter test          # Run tests (only 1 widget test exists)
flutter build apk     # Build Android APK
flutter analyze       # Run Dart analyzer / lint
```

### Style
- Material 3, seed color `#6C63FF` (purple), Poppins font via `google_fonts`
- Only one asset: `assets/images/logo spk memory.jpg`
- Models use `fromJson`/`toJson` for SharedPreferences serialization

### Gotchas
- `User` model exists but is never instantiated anywhere
- Many packages in pubspec.yaml are unused: `flutter_svg`, `http`, `intl`, `percent_indicator`, `flutter_rating_bar`
- `shared_preferences` IS used (by `LocalDatabase`)
- No `.env` file or environment variables — not needed since no backend
- No CI/CD workflows or GitHub Actions
- `ss APK` directory in root appears to be a typo/screenshot folder
