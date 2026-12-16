import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../datasources/sample_data.dart';
import '../local/local_db.dart';
import '../models/app_user.dart';
import '../models/awareness_article.dart';
import '../models/health_alert.dart';
import '../models/symptom_report.dart';
import 'repositories.dart';

String _hash(String salt, String password) =>
    sha256.convert(utf8.encode('$salt:$password')).toString();

String _salt() {
  final r = Random.secure();
  return List.generate(
    8,
    (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Local demo authentication persisted in Hive. Accounts live on this device
/// only and are NOT verified server accounts. Passwords are salted + hashed.
class HiveAuthRepository implements AuthRepository {
  HiveAuthRepository(this._db) {
    _ensureDemoAccount();
  }

  final LocalDb _db;
  static const _sessionKey = 'email';

  @override
  bool get isDemo => true;

  void _ensureDemoAccount() {
    if (_db.users.containsKey(SampleData.demoEmail)) return;
    final salt = _salt();
    _db.users.put(SampleData.demoEmail, SampleData.demoUser().toMap());
    _db.passwords.put(SampleData.demoEmail, {
      'salt': salt,
      'hash': _hash(salt, SampleData.demoPassword),
    });
  }

  AppUser? _read(String email) {
    final m = _db.users.get(email);
    if (m is! Map) return null;
    try {
      return AppUser.fromMap(m);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser?> currentUser() async {
    final email = _db.session.get(_sessionKey);
    return email is String ? _read(email) : null;
  }

  @override
  Future<AppUser> login(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    final cred = _db.passwords.get(key);
    final user = _read(key);
    if (user == null ||
        cred is! Map ||
        cred['hash'] != _hash(cred['salt'] as String, password)) {
      throw const AppException('Incorrect email or password.');
    }
    await _db.session.put(_sessionKey, key);
    return user;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String areaId,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final key = email.trim().toLowerCase();
    if (_db.users.containsKey(key)) {
      throw const AppException('An account with this email already exists.');
    }
    final user = AppUser(
      id: 'user-${const Uuid().v4().substring(0, 8)}',
      name: name.trim(),
      email: key,
      areaId: areaId,
      createdAt: DateTime.now(),
    );
    final salt = _salt();
    await _db.users.put(key, user.toMap());
    await _db.passwords.put(key, {'salt': salt, 'hash': _hash(salt, password)});
    await _db.session.put(_sessionKey, key);
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    // Demo mode: no email is sent.
  }

  @override
  Future<AppUser> updateProfile(AppUser user) async {
    await _db.users.put(user.email, user.toMap());
    return user;
  }

  @override
  Future<void> logout() async => _db.session.delete(_sessionKey);
}

class HiveReportRepository implements ReportRepository {
  HiveReportRepository(this._db) {
    _seedOnce();
  }

  final LocalDb _db;
  static const _seedKey = 'seeded_reports';

  /// Demo account gets a few clearly-labelled sample reports on first run.
  void _seedOnce() {
    if (_db.prefs.get(_seedKey) == true) return;
    for (final r in SampleData.demoReports()) {
      _db.reports.put(r.id, r.toMap());
    }
    _db.prefs.put(_seedKey, true);
  }

  List<SymptomReport> _all() =>
      decodeAll(_db.reports.values, SymptomReport.fromMap);

  @override
  Future<List<SymptomReport>> allReports() async => _all();

  @override
  Future<List<SymptomReport>> listReports(String userId) async =>
      _all().where((r) => r.userId == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<SymptomReport> submit(String userId, ReportDraft draft) async {
    if (!draft.isComplete) {
      throw const AppException('Please complete all required fields.');
    }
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
    final duplicate = _all().any(
      (r) =>
          r.userId == userId &&
          r.signature == report.signature &&
          report.createdAt.difference(r.createdAt).inMinutes < 2,
    );
    if (duplicate) {
      throw const AppException(
        'This report was already submitted a moment ago.',
      );
    }
    try {
      await _db.reports.put(report.id, report.toMap());
    } catch (_) {
      throw const AppException('Could not save your report. Please try again.');
    }
    return report;
  }

  @override
  Future<void> clear(String userId) async {
    final ids = [
      for (final r in _all())
        if (r.userId == userId) r.id,
    ];
    await _db.reports.deleteAll(ids);
  }
}

class HiveAlertRepository implements AlertRepository {
  HiveAlertRepository(this._db) {
    _seedOnce();
  }

  final LocalDb _db;
  static const _seedKey = 'seeded_alerts';

  void _seedOnce() {
    if (_db.prefs.get(_seedKey) == true) return;
    for (final a in SampleData.alerts()) {
      _db.alerts.put(a.id, a.toMap());
    }
    _db.prefs.put(_seedKey, true);
  }

  @override
  Future<List<HealthAlert>> listAlerts() async =>
      decodeAll(_db.alerts.values, HealthAlert.fromMap)
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> add(HealthAlert alert) =>
      _db.alerts.put(alert.id, alert.toMap());

  @override
  Future<void> markRead(String id, {bool read = true}) async {
    final m = _db.alerts.get(id);
    if (m is! Map) return;
    try {
      await _db.alerts.put(
        id,
        HealthAlert.fromMap(m).copyWith(isRead: read).toMap(),
      );
    } catch (_) {}
  }

  @override
  Future<void> markAllRead() async {
    for (final a in await listAlerts()) {
      if (!a.isRead) {
        await _db.alerts.put(a.id, a.copyWith(isRead: true).toMap());
      }
    }
  }
}

class StaticAwarenessRepository implements AwarenessRepository {
  @override
  Future<List<AwarenessArticle>> articles() async => SampleData.articles;
}
