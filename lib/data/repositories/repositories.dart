import '../models/app_user.dart';
import '../models/awareness_article.dart';
import '../models/health_alert.dart';
import '../models/risk_assessment.dart';
import '../models/symptom_report.dart';

/// Repository interfaces. Local/in-memory implementations can be swapped for
/// REST (Django) implementations without touching features.

abstract class AuthRepository {
  /// Restores a persisted session, if any.
  Future<AppUser?> currentUser();
  Future<AppUser> login(String email, String password);
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String areaId,
  });
  Future<void> sendPasswordReset(String email);
  Future<AppUser> updateProfile(AppUser user);
  Future<void> logout();
}

abstract class ReportRepository {
  Future<List<SymptomReport>> listReports(String userId);
  Future<SymptomReport> submit(String userId, ReportDraft draft);
  Future<void> clear(String userId);
}

abstract class AreaRepository {
  /// Areas with their aggregated assessment — single source for all screens.
  Future<List<AreaRisk>> areaRisks();
}

abstract class AlertRepository {
  Future<List<HealthAlert>> listAlerts();
  Future<void> markRead(String id, {bool read = true});
  Future<void> markAllRead();
}

abstract class AwarenessRepository {
  Future<List<AwarenessArticle>> articles();
}
