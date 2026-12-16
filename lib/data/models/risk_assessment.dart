import 'geo_area.dart';
import 'symptom.dart';

enum RiskLevel {
  low('Low'),
  medium('Medium'),
  high('High');

  const RiskLevel(this.label);
  final String label;

  /// Demo heuristic thresholds on current/baseline reporting ratio.
  static RiskLevel fromRatio(double ratio) {
    if (ratio >= 1.6) return high;
    if (ratio >= 1.25) return medium;
    return low;
  }
}

/// Where an assessment came from.
enum AnalysisSource {
  /// Transparent rule-based heuristic on synthetic data. Not a trained model.
  demo,

  /// Result returned by a configured ML backend.
  ml,
}

/// Aggregated area-level result (RiskAssessmentModel).
class RiskAssessment {
  const RiskAssessment({
    required this.areaId,
    required this.level,
    required this.currentDaily,
    required this.baselineDaily,
    required this.symptomCounts,
    required this.topCombination,
    required this.reasons,
    required this.updatedAt,
    this.source = AnalysisSource.demo,
    this.zScore = 0,
    this.forecast = const [],
    this.modelVersion,
  });

  final String areaId;
  final RiskLevel level;
  final List<int> currentDaily;
  final List<int> baselineDaily;
  final Map<SymptomType, int> symptomCounts;
  final List<SymptomType> topCombination;
  final List<String> reasons;
  final DateTime updatedAt;
  final AnalysisSource source;

  /// How many standard deviations the current daily mean is above baseline.
  final double zScore;

  /// Next-days report forecast (linear trend, demo) or ML forecast.
  final List<int> forecast;
  final String? modelVersion;

  bool get isDemo => source == AnalysisSource.demo;
  int get currentTotal => currentDaily.fold(0, (a, b) => a + b);
  int get baselineTotal => baselineDaily.fold(0, (a, b) => a + b);
  double get ratio => baselineTotal == 0 ? 1 : currentTotal / baselineTotal;
  double get changePercent => ratio - 1;
  bool get isUnusual => level != RiskLevel.low;

  RiskAssessment copyWith({
    RiskLevel? level,
    List<String>? reasons,
    AnalysisSource? source,
    double? zScore,
    List<int>? forecast,
    String? modelVersion,
  }) => RiskAssessment(
    areaId: areaId,
    level: level ?? this.level,
    currentDaily: currentDaily,
    baselineDaily: baselineDaily,
    symptomCounts: symptomCounts,
    topCombination: topCombination,
    reasons: reasons ?? this.reasons,
    updatedAt: updatedAt,
    source: source ?? this.source,
    zScore: zScore ?? this.zScore,
    forecast: forecast ?? this.forecast,
    modelVersion: modelVersion ?? this.modelVersion,
  );
}

/// An area with its current assessment: one source for map, dashboard, analysis.
class AreaRisk {
  const AreaRisk(this.area, this.assessment);
  final GeoArea area;
  final RiskAssessment assessment;
  RiskLevel get level => assessment.level;
}
