# Project Status

**Phase 1 (UI, architecture, navigation) and Phase 2 (functionality) are implemented.**

## Verified
- `dart format`, `flutter analyze`: no issues.
- `flutter test`: 27 tests pass. Persistence (reopen database), repositories, auth/session, analyzer, ML client and fallback,
  alert generation/dedupe, navigation (5 tabs + 13 secondary routes), full report flow, session restore, 320dp layout.
- `flutter build apk --debug`: succeeds. APK: `build/app/outputs/flutter-apk/app-debug.apk` (not committed; rebuild locally).

## Not verified
- Running on a real device or emulator (no emulator in the dev environment).
- Firebase Auth and FCM: code present but untested; needs `google-services.json` / `GoogleService-Info.plist`.
- A live ML server: client tested against a fake transport only.
- Local notification display and permission prompt on a device.

## How it works
- **Data:** Hive boxes (users, hashed passwords, session, reports, alerts, prefs). Corrupt records are skipped. Repository interfaces in
  `lib/data/repositories/repositories.dart`; swap implementations in `repository_providers.dart` for Django REST later.
- **Auth:** local demo accounts (session persisted, salted-hash passwords, labelled "Demo account"). If Firebase initialises, Firebase Auth is used instead.
  Demo login: `demo@rarepulse.app` / `Demo1234`.
- **Analysis:** `SyntheticHistory` (28 days/area, deterministic) + local reports -> `AreaRiskAnalyzer` (ratio vs 21-day baseline, z-score,
  linear forecast; Low/Medium/High) -> `RiskAnalysisService`. Map, dashboard, details and analysis share `areaRisksProvider`.
  A new report changes the area count and may change risk. This is a demo heuristic, not a trained model.
- **ML mode:** set `--dart-define=API_BASE_URL=https://your-ml-host`. Endpoints: `/api/v1/predict/{area-risk,symptom-pattern,anomaly,forecast}`
  (typed in `prediction_api_client.dart`). On any failure the app uses demo mode and shows a notice. Nothing is invented.
- **Alerts:** generated from Medium/High areas, max one per area per 24h per level, marked "Sample" while data is synthetic.
  Local notification shown if preferences allow. Remote push is not active.

## Setup
```bash
flutter pub get
flutter test
flutter run --dart-define=API_BASE_URL=https://your-ml-host   # API_BASE_URL optional
flutter build apk --debug
```
Firebase (optional): add `google-services.json` (Android) / `GoogleService-Info.plist` (iOS) and the Google services Gradle plugin.

## Feature checklist (all done)
Onboarding and permission explanation; login/register/forgot/logout/session; dashboard (live data); symptom reporting with validation,
review, duplicate guard and persistence; history with search/filters/detail; OSM health map with risk markers and location handling;
area details with line/bar/distribution charts; AI analysis with demo/ML labelling; alerts with read status, history, preferences and
local notifications; awareness search/filter; profile edit; settings (notifications, location, theme, privacy, data, about, help); responsive 320-640dp.

## Known limitations
- Area data is synthetic; only the user's own device reports are added.
- Profile picture upload is a placeholder.
- Daily-summary preference is stored but no summary is scheduled.
