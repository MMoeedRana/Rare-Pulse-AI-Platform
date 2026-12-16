import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rare_pulse_ai/data/datasources/sample_data.dart';
import 'package:rare_pulse_ai/data/local/local_db.dart';
import 'package:rare_pulse_ai/data/models/app_user.dart';
import 'package:rare_pulse_ai/data/models/health_alert.dart';
import 'package:rare_pulse_ai/data/models/risk_assessment.dart';
import 'package:rare_pulse_ai/data/models/symptom.dart';
import 'package:rare_pulse_ai/data/models/symptom_report.dart';
import 'package:rare_pulse_ai/data/repositories/hive_repositories.dart';
import 'package:rare_pulse_ai/features/alerts/alert_generator.dart';
import 'package:rare_pulse_ai/features/risk_analysis/area_risk_analyzer.dart';
import 'package:rare_pulse_ai/features/risk_analysis/prediction_api_client.dart';
import 'package:rare_pulse_ai/features/risk_analysis/risk_analysis_service.dart';
import 'package:rare_pulse_ai/features/risk_analysis/symptom_pattern_analyzer.dart';
import 'package:rare_pulse_ai/features/risk_analysis/synthetic_history.dart';

ReportDraft _draft({String area = 'johar-town', String note = ''}) =>
    ReportDraft(
      symptoms: {SymptomType.fever, SymptomType.cough},
      severity: Severity.moderate,
      duration: SymptomDuration.oneToTwoDays,
      areaId: area,
      description: note,
    );

/// Fake Dio transport returning canned JSON or failing.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);
  final ResponseBody Function(RequestOptions) respond;
  final calls = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions o,
    Stream<Uint8List>? s,
    Future<void>? c,
  ) async {
    calls.add(o.path);
    return respond(o);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, [int code = 200]) => ResponseBody.fromString(
  jsonEncode(body),
  code,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

PredictionApiClient _client(_Adapter a) {
  final dio = Dio(BaseOptions(baseUrl: 'https://ml.test'))
    ..httpClientAdapter = a;
  return PredictionApiClient(dio: dio, baseUrl: 'https://ml.test');
}

void main() {
  late Directory dir;
  late LocalDb db;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('rp_test');
    db = await LocalDb.open(path: dir.path);
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  group('persistence', () {
    test(
      'reports are saved, listed per user and survive reopening the db',
      () async {
        final repo = HiveReportRepository(db);
        final saved = await repo.submit('u1', _draft(note: 'dry cough'));
        expect(saved.id, startsWith('RP-'));
        expect((await repo.listReports('u1')).single.description, 'dry cough');
        expect(await repo.listReports('other'), isEmpty);

        await db.close();
        db = await LocalDb.open(path: dir.path);
        final again = await HiveReportRepository(db).listReports('u1');
        expect(again.single.id, saved.id);
        expect(
          again.single.symptoms,
          containsAll([SymptomType.fever, SymptomType.cough]),
        );
      },
    );

    test(
      'duplicate submission is rejected and incomplete drafts fail',
      () async {
        final repo = HiveReportRepository(db);
        await repo.submit('u1', _draft());
        await expectLater(
          repo.submit('u1', _draft()),
          throwsA(isA<Exception>()),
        );
        await expectLater(
          repo.submit('u1', const ReportDraft()),
          throwsA(isA<Exception>()),
        );
        // Different content is allowed.
        await repo.submit('u1', _draft(note: 'worse today'));
        expect((await repo.listReports('u1')).length, 2);
      },
    );

    test(
      'empty database returns empty lists and corrupt records are skipped',
      () async {
        final repo = HiveReportRepository(db);
        expect(await repo.listReports('nobody'), isEmpty);
        await db.reports.put('bad', {'id': 'bad', 'createdAt': 'not-a-date'});
        await db.reports.put('worse', 'not a map');
        await repo.submit('u1', _draft());
        expect((await repo.listReports('u1')).length, 1);
      },
    );

    test('clear removes only that user\'s reports', () async {
      final repo = HiveReportRepository(db);
      await repo.submit('u1', _draft());
      await repo.submit('u2', _draft());
      await repo.clear('u1');
      expect(await repo.listReports('u1'), isEmpty);
      expect(await repo.listReports('u2'), isNotEmpty);
    });

    test('alert read status persists', () async {
      final repo = HiveAlertRepository(db);
      final before = await repo.listAlerts();
      expect(before.where((a) => !a.isRead), isNotEmpty);
      await repo.markRead('al-1');
      await db.close();
      db = await LocalDb.open(path: dir.path);
      final after = await HiveAlertRepository(db).listAlerts();
      expect(after.firstWhere((a) => a.id == 'al-1').isRead, isTrue);
      expect(after.length, before.length, reason: 'seed runs only once');
      await HiveAlertRepository(db).markAllRead();
      expect(
        (await HiveAlertRepository(db).listAlerts()).every((a) => a.isRead),
        isTrue,
      );
    });

    test('notification preferences round-trip', () {
      const p = NotificationPreference(low: true, myAreaOnly: true);
      final back = NotificationPreference.fromMap(p.toMap());
      expect(back.low, isTrue);
      expect(back.myAreaOnly, isTrue);
      expect(back.high, isTrue);
    });
  });

  group('auth', () {
    test('register, login, session restore, profile update, logout', () async {
      final auth = HiveAuthRepository(db);
      expect(await auth.currentUser(), isNull);
      final u = await auth.register(
        name: 'Sara Ali',
        email: 'Sara@Example.com',
        password: 'Passw0rd1',
        areaId: 'dha',
      );
      expect(u.email, 'sara@example.com');
      expect(u.isDemo, isTrue);
      expect((await auth.currentUser())!.id, u.id);

      await auth.updateProfile(u.copyWith(name: 'Sara K', areaId: 'township'));
      await db.close();
      db = await LocalDb.open(path: dir.path);
      final restored = await HiveAuthRepository(db).currentUser();
      expect(restored!.name, 'Sara K');
      expect(restored.areaId, 'township');

      final auth2 = HiveAuthRepository(db);
      await auth2.logout();
      expect(await auth2.currentUser(), isNull);
      expect(
        (await auth2.login('sara@example.com', 'Passw0rd1')).name,
        'Sara K',
      );
    });

    test('wrong password, duplicate email and plain-text storage', () async {
      final auth = HiveAuthRepository(db);
      await expectLater(
        auth.login(SampleData.demoEmail, 'wrong'),
        throwsA(isA<Exception>()),
      );
      await auth.login(SampleData.demoEmail, SampleData.demoPassword);
      await expectLater(
        auth.register(
          name: 'X Y',
          email: SampleData.demoEmail,
          password: 'Passw0rd1',
          areaId: 'dha',
        ),
        throwsA(isA<Exception>()),
      );
      expect(
        db.passwords.values.toString().contains(SampleData.demoPassword),
        isFalse,
      );
    });
  });

  group('risk analysis (demo heuristic)', () {
    final now = DateTime(2026, 12, 16, 12);
    const analyzer = AreaRiskAnalyzer();
    RiskAssessment run(String id, [List<SymptomReport> reports = const []]) =>
        analyzer.analyze(
          area: SampleData.areas.firstWhere((a) => a.id == id),
          history: SyntheticHistory.forArea(id),
          localReports: reports,
          now: now,
        );

    test('deterministic and categorised as expected', () {
      expect(run('johar-town').level, RiskLevel.high);
      expect(run('iqbal-town').level, RiskLevel.medium);
      expect(run('township').level, RiskLevel.medium);
      expect(run('model-town').level, RiskLevel.low);
      expect(run('dha').level, RiskLevel.low);
      expect(run('johar-town').currentTotal, run('johar-town').currentTotal);
      expect(run('johar-town').isDemo, isTrue);
    });

    test('reasons, forecast and trend are populated', () {
      final a = run('johar-town');
      expect(a.reasons.length, greaterThan(3));
      expect(a.reasons.last, contains('Demo heuristic'));
      expect(a.zScore, greaterThan(3));
      expect(a.forecast.length, 3);
      expect(
        a.forecast.first,
        greaterThan(a.currentDaily.first),
        reason: 'rising trend',
      );
      expect(a.topCombination, contains(SymptomType.fever));
    });

    test(
      'local reports add to the area; samples and other areas are ignored',
      () {
        SymptomReport r(String area, {bool sample = false}) => SymptomReport(
          id: 'x',
          userId: 'u',
          createdAt: now,
          symptoms: const [SymptomType.fever, SymptomType.cough],
          severity: Severity.mild,
          duration: SymptomDuration.today,
          areaId: area,
          isSample: sample,
        );
        final base = run('dha').currentTotal;
        expect(run('dha', [r('dha'), r('dha')]).currentTotal, base + 2);
        expect(run('dha', [r('johar-town')]).currentTotal, base);
        expect(run('dha', [r('dha', sample: true)]).currentTotal, base);
      },
    );

    test('many reports can raise an area to a higher risk level', () {
      final many = [
        for (var i = 0; i < 30; i++)
          SymptomReport(
            id: '$i',
            userId: 'u',
            createdAt: now,
            symptoms: const [SymptomType.fever],
            severity: Severity.mild,
            duration: SymptomDuration.today,
            areaId: 'dha',
          ),
      ];
      expect(run('dha', many).level, isNot(RiskLevel.low));
    });

    test('symptom pattern analyzer finds frequent combinations', () {
      const a = SymptomPatternAnalyzer();
      final p = a.analyze(
        totalReports: 10,
        weights: {SymptomType.fever: .5, SymptomType.cough: .5},
        baseCombination: const [],
        reports: [
          for (var i = 0; i < 3; i++)
            SymptomReport(
              id: '$i',
              userId: 'u',
              createdAt: DateTime(2026),
              symptoms: const [SymptomType.nausea, SymptomType.headache],
              severity: Severity.mild,
              duration: SymptomDuration.today,
              areaId: 'dha',
            ),
        ],
      );
      expect(p.topCombination.toSet(), {
        SymptomType.nausea,
        SymptomType.headache,
      });
      expect(p.counts[SymptomType.nausea], 3);
    });
  });

  group('ML client and fallback', () {
    final now = DateTime(2026, 12, 16, 12);
    Map<String, dynamic> ok(String level) => {
      'risk_level': level,
      'anomaly_score': 4.2,
      'forecast': [50, 52, 55],
      'reasons': ['Model says so'],
      'model_version': 'rf-1.0',
    };

    test('uses ML results when the server answers', () async {
      final adapter = _Adapter((_) => _json(ok('high')));
      final svc = RiskAnalysisService(client: _client(adapter));
      final r = await svc.analyze(
        areas: SampleData.areas,
        reports: const [],
        now: now,
      );
      expect(r.source, AnalysisSource.ml);
      expect(
        r.risks.every((x) => x.assessment.source == AnalysisSource.ml),
        isTrue,
      );
      expect(r.risks.first.assessment.modelVersion, 'rf-1.0');
      expect(adapter.calls.first, '/api/v1/predict/area-risk');
    });

    test(
      'falls back to demo with a notice on server error or bad payload',
      () async {
        for (final adapter in [
          _Adapter((_) => _json({'error': 'x'}, 500)),
          _Adapter((_) => _json({'risk_level': 'catastrophic'})),
          _Adapter(
            (_) => throw DioException(
              requestOptions: RequestOptions(),
              type: DioExceptionType.connectionError,
            ),
          ),
        ]) {
          final svc = RiskAnalysisService(client: _client(adapter));
          final r = await svc.analyze(
            areas: SampleData.areas,
            reports: const [],
            now: now,
          );
          expect(r.source, AnalysisSource.demo);
          expect(r.notice, isNotNull);
          expect(r.risks.length, SampleData.areas.length);
          expect(r.risks.first.assessment.isDemo, isTrue);
        }
      },
    );

    test('no client means plain demo mode without a notice', () async {
      final r = await RiskAnalysisService().analyze(
        areas: SampleData.areas,
        reports: const [],
        now: now,
      );
      expect(r.source, AnalysisSource.demo);
      expect(r.notice, isNull);
    });

    test('other prediction endpoints are typed', () async {
      final adapter = _Adapter(
        (o) => switch (o.path) {
          '/api/v1/predict/symptom-pattern' => _json({
            'top_combination': ['fever', 'cough'],
            'model_version': 'v1',
          }),
          '/api/v1/predict/anomaly' => _json({
            'is_anomaly': true,
            'score': 3.1,
          }),
          _ => _json({
            'forecast': [10, 11, 12],
          }),
        },
      );
      final c = _client(adapter);
      expect(
        (await c.predictSymptomPattern(
          const SymptomPatternRequest(areaId: 'a', symptomCounts: {}),
        )).topCombination,
        ['fever', 'cough'],
      );
      expect(
        (await c.detectAnomaly(
          const AnomalyRequest(areaId: 'a', dailyCounts: [1]),
        )).isAnomaly,
        isTrue,
      );
      expect(
        (await c.forecastTrend(
          const TrendRequest(areaId: 'a', dailyCounts: [1]),
        )).forecast,
        [10, 11, 12],
      );
      expect(PredictionApiClient(baseUrl: '').isConfigured, isFalse);
    });
  });

  group('alert generation', () {
    final now = DateTime(2026, 12, 16, 12);
    final risks = [
      for (final a in SampleData.areas)
        AreaRisk(
          a,
          const AreaRiskAnalyzer().analyze(
            area: a,
            history: SyntheticHistory.forArea(a.id),
            localReports: const [],
            now: now,
          ),
        ),
    ];

    test('creates alerts only for medium/high areas, marked as sample', () {
      final out = const AlertGenerator().generate(
        risks: risks,
        existing: const [],
        now: now,
      );
      expect(out.map((a) => a.areaId).toSet(), {
        'johar-town',
        'iqbal-town',
        'township',
      });
      expect(out.every((a) => a.isSample && !a.isRead), isTrue);
    });

    test('does not repeat alerts within the cooldown', () {
      const gen = AlertGenerator();
      final first = gen.generate(risks: risks, existing: const [], now: now);
      expect(
        gen.generate(
          risks: risks,
          existing: first,
          now: now.add(const Duration(hours: 3)),
        ),
        isEmpty,
      );
      expect(
        gen.generate(
          risks: risks,
          existing: first,
          now: now.add(const Duration(hours: 30)),
        ),
        isNotEmpty,
      );
    });

    test('alert maps round-trip', () {
      final a = const AlertGenerator()
          .generate(risks: risks, existing: const [], now: now)
          .first;
      final b = HealthAlert.fromMap(a.toMap());
      expect(b.id, a.id);
      expect(b.level, a.level);
      expect(b.recommendations, a.recommendations);
    });
  });
}
