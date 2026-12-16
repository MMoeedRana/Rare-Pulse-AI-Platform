import '../../data/models/symptom.dart';
import '../../data/models/symptom_report.dart';

class SymptomPattern {
  const SymptomPattern({
    required this.counts,
    required this.topCombination,
    required this.combinationCounts,
  });

  /// Mentions per symptom.
  final Map<SymptomType, int> counts;

  /// Most frequent symptom combination (2+ symptoms).
  final List<SymptomType> topCombination;
  final Map<String, int> combinationCounts;
}

/// Frequency and combination analysis of symptom reports.
class SymptomPatternAnalyzer {
  const SymptomPatternAnalyzer();

  static String comboKey(Iterable<SymptomType> s) =>
      (s.map((e) => e.name).toList()..sort()).join('+');

  /// [totalReports] and [weights] describe the aggregated historical window
  /// (synthetic in demo mode); [reports] are real local reports added on top.
  SymptomPattern analyze({
    required int totalReports,
    required Map<SymptomType, double> weights,
    required List<SymptomType> baseCombination,
    List<SymptomReport> reports = const [],
  }) {
    final counts = {
      for (final e in weights.entries) e.key: (totalReports * e.value).round(),
    };
    final combos = <String, int>{
      if (baseCombination.length > 1)
        comboKey(baseCombination): (totalReports * 0.3).round(),
    };
    for (final r in reports) {
      for (final s in r.symptoms) {
        counts[s] = (counts[s] ?? 0) + 1;
      }
      final list = r.symptoms.toList();
      for (var i = 0; i < list.length; i++) {
        for (var j = i + 1; j < list.length; j++) {
          final k = comboKey([list[i], list[j]]);
          combos[k] = (combos[k] ?? 0) + 1;
        }
      }
    }
    var top = baseCombination;
    var best = -1;
    combos.forEach((k, v) {
      if (v > best) {
        best = v;
        top = [for (final n in k.split('+')) SymptomType.values.byName(n)];
      }
    });
    return SymptomPattern(
      counts: counts,
      topCombination: top,
      combinationCounts: combos,
    );
  }

  /// Share (0..1) of symptom mentions for [type].
  double share(SymptomPattern p, SymptomType type) {
    final total = p.counts.values.fold(0, (a, b) => a + b);
    return total == 0 ? 0 : (p.counts[type] ?? 0) / total;
  }
}
