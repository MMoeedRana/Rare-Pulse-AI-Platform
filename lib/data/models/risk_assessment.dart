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

/// Aggregated area-level result. [isDemo] is true for heuristic/sample output.
class RiskAssessment {
  const RiskAssessment({
    required this.areaId,
    required this.currentDaily,
    required this.baselineDaily,
    required this.symptomCounts,
    required this.topCombination,
    required this.reasons,
    required this.updatedAt,
    this.isDemo = true,
  });

  final String areaId;
  final List<int> currentDaily;
  final List<int> baselineDaily;
  final Map<SymptomType, int> symptomCounts;
  final List<SymptomType> topCombination;
  final List<String> reasons;
  final DateTime updatedAt;
  final bool isDemo;

  int get currentTotal => currentDaily.fold(0, (a, b) => a + b);
  int get baselineTotal => baselineDaily.fold(0, (a, b) => a + b);
  double get ratio => baselineTotal == 0 ? 1 : currentTotal / baselineTotal;
  double get changePercent => ratio - 1;
  RiskLevel get level => RiskLevel.fromRatio(ratio);
  bool get isUnusual => level != RiskLevel.low;
}

/// An area with its current assessment: one source for map, dashboard, analysis.
class AreaRisk {
  const AreaRisk(this.area, this.assessment);
  final GeoArea area;
  final RiskAssessment assessment;
  RiskLevel get level => assessment.level;
}
