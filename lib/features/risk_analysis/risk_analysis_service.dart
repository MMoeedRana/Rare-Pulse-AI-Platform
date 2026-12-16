import '../../data/models/geo_area.dart';
import '../../data/models/risk_assessment.dart';
import '../../data/models/symptom_report.dart';
import 'area_risk_analyzer.dart';
import 'prediction_api_client.dart';
import 'synthetic_history.dart';

class AnalysisResult {
  const AnalysisResult({
    required this.risks,
    required this.source,
    this.notice,
  });
  final List<AreaRisk> risks;

  /// [AnalysisSource.ml] only when every area was answered by the ML backend.
  final AnalysisSource source;

  /// Why demo mode is used when an ML endpoint was configured but failed.
  final String? notice;
}

/// Chooses between the ML backend and the demo heuristic.
class RiskAnalysisService {
  RiskAnalysisService({this.analyzer = const AreaRiskAnalyzer(), this.client});

  final AreaRiskAnalyzer analyzer;
  final PredictionApiClient? client;

  Future<AnalysisResult> analyze({
    required List<GeoArea> areas,
    required List<SymptomReport> reports,
    required DateTime now,
  }) async {
    final histories = {
      for (final a in areas) a.id: SyntheticHistory.forArea(a.id),
    };
    final demo = [
      for (final a in areas)
        AreaRisk(
          a,
          analyzer.analyze(
            area: a,
            history: histories[a.id]!,
            localReports: reports,
            now: now,
          ),
        ),
    ];

    final c = client;
    if (c == null || !c.isConfigured) {
      return AnalysisResult(risks: demo, source: AnalysisSource.demo);
    }
    try {
      final merged = <AreaRisk>[];
      for (final r in demo) {
        final a = r.assessment;
        final res = await c.predictAreaRisk(
          AreaRiskRequest(
            areaId: r.area.id,
            dailyCounts: [...histories[r.area.id]!.daily],
            symptomCounts: {
              for (final e in a.symptomCounts.entries) e.key.name: e.value,
            },
          ),
        );
        merged.add(
          AreaRisk(
            r.area,
            a.copyWith(
              level: RiskLevel.values.byName(res.riskLevel),
              zScore: res.anomalyScore,
              forecast: res.forecast.isEmpty ? a.forecast : res.forecast,
              reasons: res.reasons.isEmpty ? a.reasons : res.reasons,
              source: AnalysisSource.ml,
              modelVersion: res.modelVersion,
            ),
          ),
        );
      }
      return AnalysisResult(risks: merged, source: AnalysisSource.ml);
    } catch (_) {
      return AnalysisResult(
        risks: demo,
        source: AnalysisSource.demo,
        notice: 'The ML server could not be reached or returned an invalid response. Showing demo analysis instead.',
      );
    }
  }
}
