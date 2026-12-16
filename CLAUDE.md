# Rare Pulse AI (Flutter)

Mobile app for community-level symptom reporting and area risk monitoring. Android-first, iOS compatible.
Never claim medical diagnosis. Label demo/sample data and demo heuristics clearly.

## Stack
Flutter (see `flutter --version`), Material 3 via `material_ui` + `cupertino_ui` (SDK deprecates `package:flutter/material.dart`),
Riverpod 3 (`Notifier`/`AsyncNotifier`), GoRouter, flutter_map (OSM), fl_chart, geolocator, shared_preferences,
Hive (local data, plain maps), Dio (ML client), firebase_auth/messaging (optional), flutter_local_notifications.

## Structure
- `lib/core/` constants, theme (`AppColors`, `AppTheme`), router (`Routes`), reusable widgets, services.
- `lib/data/` models, repository interfaces (`repositories.dart`), Hive implementations, `local/local_db.dart`, `sample_data.dart`.
- `lib/features/risk_analysis/` analyzers, `RiskAnalysisService` (ML client with demo fallback), synthetic history.
- `lib/features/<name>/` screens + providers. Screens never touch storage; use providers -> repositories.
- Swap implementations only in `repository_providers.dart` (future Django REST / Firebase adapters).

## Rules
- One theme: use `context.cs`, `context.tt`, `context.muted`, `context.border`; brand colors from `AppColors`.
- Use `AppPage`, `AppCard`, `PrimaryButton`, `AsyncBody`, `EmptyState`, `RiskBadge` etc. before writing new widgets.
- Map, dashboard, details and analysis all read `areaRisksProvider` (single data source).
- Layouts must work from 320dp width; content is centred up to 640dp (`ContentWidth`).
- Privacy: only approximate areas; never show individual locations or reports publicly.
- Demo heuristic is never labelled as a trained model; ML results only when `--dart-define=API_BASE_URL=...` answers. No secrets in source.
- Firebase is used only if platform config exists (`initFirebase`); otherwise local demo auth. Never claim remote push is active.
- Keep extra files minimal. No web admin, Django backend, Docker or deploy files in this repo.

## Commands
```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug   # needs Android SDK (compileSdk 37)
```
Demo login: `demo@rarepulse.app` / `Demo1234`.
