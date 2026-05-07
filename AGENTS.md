# Money Watcher

Personal finance tracking Flutter app (Arabic/English, dark/light theme, local-only storage via SharedPreferences).

## Cursor Cloud specific instructions

### Environment

- Flutter SDK is installed at `$HOME/flutter` and added to PATH via `~/.bashrc`.
- The app has **no backend, no database, and no external services**. It is a purely client-side Flutter app with on-device persistence (`shared_preferences`).

### Running the app

- **Web (recommended for Cloud agents):** `flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0` — then open `http://localhost:8080`.
- **Lint:** `flutter analyze`
- **Tests:** `flutter test` — note: the default `test/widget_test.dart` is a leftover Flutter template test for a counter app and does **not** match this app. It will fail. Actual widget tests matching the Money Watcher app have not been written yet.
- **Dependencies:** `flutter pub get`

### Gotchas

- The UI defaults to Arabic (RTL). English is also supported and can be toggled in the app settings.
- `flutter create .` may be needed if web platform files are missing (the repo has `android/` and `windows/` but may lack `web/`). The dev server still works without the `web/` directory.
- `pubspec.yaml` specifies `sdk: ">=3.0.0 <4.0.0"` — any Flutter 3.x stable release is compatible.
