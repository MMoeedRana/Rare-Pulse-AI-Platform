# Project Status

**Phase 1 (UI, architecture, navigation): complete.** Phase 2 not started.
Verified: `dart format`, `flutter analyze` (no issues), `flutter test` (7 tests: navigation, login, report flow, 320dp layout).
Not verified: Android APK build and on-device run (no Android SDK in the dev environment).

Data in Phase 1 is in-memory synthetic sample data behind repository interfaces. Demo auth is local and not a verified account.

## Feature checklist
Done = screen built and working with sample data. Phase 2 = real implementation pending.

| Module | Phase 1 | Phase 2 |
|---|---|---|
| Splash, welcome, 3 onboarding pages, privacy + location permission | Done | - |
| Login, register, forgot password, validation, password toggle, terms | Done (demo auth) | Session persistence, Firebase adapter |
| Dashboard (greeting, area, stats, quick report, area risks, alerts, chart, awareness, shortcuts) | Done | - |
| Symptom report: 9 symptoms, severity, duration, area, note, review, confirmation, duplicate guard | Done (in-memory) | Hive persistence |
| History: list, search, severity/date filters, detail, empty state | Done | - |
| Health map: OSM, markers, risk circles, legend, info card, area selection, location, tile error banner | Done | - |
| Area details: risk, counts, trend + distribution charts, explanation, precautions | Done | - |
| AI risk analysis: demo heuristic, baseline comparison, freshness, demo vs real labels | Done (static sample) | Analyzer services, Dio ML client |
| Alerts: list, level filters, history tab, detail, read/unread, preferences | Done | Local notifications, FCM, auto-generated alerts |
| Awareness: categories, search, 8 articles | Done | - |
| Profile, edit profile, logout | Done | Persist profile |
| Settings: notifications, location permission, theme, privacy, data, about, help | Done | Persist notification prefs |
| Bottom navigation (5 tabs), GoRouter, responsive 320-640dp | Done | - |

## Phase 2 remaining
Hive persistence; Firebase Auth + FCM adapters; flutter_local_notifications; Dio client and typed models for ML API;
RiskAnalysisService / analyzers; alert generation; Android debug APK; repository and persistence tests.
