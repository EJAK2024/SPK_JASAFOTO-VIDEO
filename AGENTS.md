# MemoryLens - Agent Guide

## Project Overview
Flutter prototype for "SPK Pemilihan Jasa Foto & Video Terbaik untuk Mahasiswa" (SAW-based decision support system). **Mock/prototype only** — no backend, no real auth.

## Key Facts

### Auth (Simulated)
- **Login** (`lib/screens/login_screen.dart`): Validates against `MockData.akun` (`lib/services/mock_data.dart:8-12`). 3 hardcoded accounts:
  - `user@demo.com` / `password123` (Budi Santoso)
  - `admin@memorylens.com` / `admin123` (Admin MemoryLens)
  - `test@test.com` / `123456` (Test User)
- **Register** (`lib/screens/register_screen.dart`): Navigates to `HomeScreen` with entered nama/email (no account saved).
- **Logout** (`lib/screens/profil_screen.dart:125-132`): Uses `MaterialPageRoute` to `LoginScreen` (no longer crashes).

### Architecture
- **No state management** (no Provider, Riverpod, Bloc, etc.)
- **All data** is hardcoded in `lib/services/mock_data.dart` — 5 services, 7 criteria, ratings, reviews
- **SAW algorithm** in `lib/utils/saw_calculation.dart` — `hitungNormalisasi()`, `hitungSkorJasa()`, `hitungRanking()`
- **No route definitions** — uses direct `MaterialPageRoute` navigations and one broken `pushReplacementNamed('/login')`
- **No networking** — `http` package is declared in `pubspec.yaml` but never used
- **No `.env` file** (not needed since no backend)

### Commands
```bash
flutter run           # Run on connected device/emulator
flutter test          # Run tests (only 1 widget test exists)
flutter build apk     # Build Android APK
flutter analyze       # Run Dart analyzer / lint
```

### Style
- Material 3, seed color `#6C63FF` (purple), Poppins font via `google_fonts`
- Only one asset: `assets/images/` (logo)
- All models use `fromJson`/`toJson` but never called (no API responses to parse)

### Gotchas
- `pushReplacementNamed('/login')` in profil_screen will throw `"Could not find a generator for route /login"` — use `MaterialPageRoute` instead
- Many packages in pubspec.yaml are unused: `flutter_svg`, `shared_preferences`, `http`, `intl`, `percent_indicator`, `flutter_rating_bar`
- `User` model exists but is never instantiated anywhere
