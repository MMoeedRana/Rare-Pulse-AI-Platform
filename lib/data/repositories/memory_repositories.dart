import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../datasources/sample_data.dart';
import '../models/app_user.dart';
import '../models/awareness_article.dart';
import '../models/health_alert.dart';
import '../models/risk_assessment.dart';
import '../models/symptom_report.dart';
import 'repositories.dart';

/// Demo/local auth. Accounts live in memory and are NOT verified server
/// accounts. A Firebase or REST adapter can implement [AuthRepository] later.
class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository() {
    _users[SampleData.demoEmail] = SampleData.demoUser();
    _passwords[SampleData.demoEmail] = SampleData.demoPassword;
  }

  final _users = <String, AppUser>{};
  final _passwords = <String, String>{};
  AppUser? _session;

  @override
  Future<AppUser?> currentUser() async => _session;

  @override
  Future<AppUser> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user == null || _passwords[key] != password) {
      throw const AppException('Incorrect email or password.');
    }
    return _session = user;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String areaId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      throw const AppException('An account with this email already exists.');
    }
    final user = AppUser(
      id: 'user-${const Uuid().v4().substring(0, 8)}',
      name: name.trim(),
      email: key,
      areaId: areaId,
      createdAt: DateTime.now(),
    );
    _users[key] = user;
    _passwords[key] = password;
    return _session = user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    // Demo mode: no email is sent.
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    _users[user.email] = user;
    return _session = user;
  }

  @override
  Future<void> logout() async => _session = null;
}

class MemoryReportRepository implements ReportRepository {
  final _reports = <SymptomReport>[...SampleData.demoReports()];

  @override
  Future<List<SymptomReport>> listReports(String userId) async =>
      (_reports.where((r) => r.userId == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Future<SymptomReport> submit(String userId, ReportDraft draft) async {
    if (!draft.isComplete) {
      throw const AppException('Please complete all required fields.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final report = SymptomReport(
      id: 'RP-${const Uuid().v4().substring(0, 6).toUpperCase()}',
      userId: userId,
      createdAt: DateTime.now(),
      symptoms: draft.symptoms.toList(),
      severity: draft.severity!,
      duration: draft.duration!,
      areaId: draft.areaId!,
      description: draft.description.trim(),
    );
    final recent = _reports.where(
      (r) =>
          r.userId == userId &&
          r.signature == report.signature &&
          report.createdAt.difference(r.createdAt).inMinutes < 2,
    );
    if (recent.isNotEmpty) {
      throw const AppException(
        'This report was already submitted a moment ago.',
      );
    }
    _reports.add(report);
    return report;
  }

  @override
  Future<void> clear(String userId) async =>
      _reports.removeWhere((r) => r.userId == userId);
}

class MemoryAreaRepository implements AreaRepository {
  final List<AreaRisk> _data = SampleData.areaRisks();

  @override
  Future<List<AreaRisk>> areaRisks() async => _data;
}

class MemoryAlertRepository implements AlertRepository {
  final List<HealthAlert> _alerts = SampleData.alerts();

  @override
  Future<List<HealthAlert>> listAlerts() async =>
      List.of(_alerts)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> markRead(String id, {bool read = true}) async {
    final i = _alerts.indexWhere((a) => a.id == id);
    if (i >= 0) _alerts[i] = _alerts[i].copyWith(isRead: read);
  }

  @override
  Future<void> markAllRead() async {
    for (var i = 0; i < _alerts.length; i++) {
      _alerts[i] = _alerts[i].copyWith(isRead: true);
    }
  }
}

class MemoryAwarenessRepository implements AwarenessRepository {
  @override
  Future<List<AwarenessArticle>> articles() async => SampleData.articles;
}
