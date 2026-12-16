import 'dart:math';

import '../../data/models/geo_area.dart';
import '../../data/models/risk_assessment.dart';
import '../../data/models/symptom_report.dart';
import 'symptom_pattern_analyzer.dart';
import 'synthetic_history.dart';

/// Transparent rule-based anomaly detection and risk categorisation.
/// This is a demo heuristic, NOT a trained or validated model.
///
/// Rules (current 7 days vs mean of the previous 21 days):
/// - High:   ratio >= 1.6
/// - Medium: ratio >= 1.25, or z-score >= 3 with ratio >= 1.15
/// - Low:    otherwise
class AreaRiskAnalyzer {
  const AreaRiskAnalyzer({this.patterns = const SymptomPatternAnalyzer()});
  final SymptomPatternAnalyzer patterns;

  RiskAssessment analyze({
    required GeoArea area,
    required AreaHistory history,
    required List<SymptomReport> localReports,
    required DateTime now,
  }) {
    // Real local reports (not samples) add to the matching recent day.
    final daily = [...history.daily];
    final used = <SymptomReport>[];
    final today = DateTime(now.year, now.month, now.day);
    for (final r in localReports) {
      if (r.isSample || r.areaId != area.id) continue;
      final day = DateTime(
        r.createdAt.year,
        r.createdAt.month,
        r.createdAt.day,
      );
      final back = today.difference(day).inDays;
      if (back < 0 || back >= AreaHistory.windowDays) continue;
      daily[daily.length - 1 - back] += 1;
      used.add(r);
    }

    final base = daily.sublist(0, AreaHistory.baselineDays);
    final current = daily.sublist(AreaHistory.baselineDays);
    final mean = base.fold(0, (a, b) => a + b) / base.length;
    final variance =
        base.map((v) => pow(v - mean, 2)).fold<num>(0, (a, b) => a + b) /
        base.length;
    final std = max(1.0, sqrt(variance));
    final baselineDaily = List.filled(AreaHistory.windowDays, mean.round());
    final curTotal = current.fold(0, (a, b) => a + b);
    final baseTotal = baselineDaily.fold(0, (a, b) => a + b);
    final ratio = baseTotal == 0 ? 1.0 : curTotal / baseTotal;
    final z = (curTotal / current.length - mean) / std;

    final level = ratio >= 1.6
        ? RiskLevel.high
        : (ratio >= 1.25 || (z >= 3 && ratio >= 1.15))
        ? RiskLevel.medium
        : RiskLevel.low;

    final pattern = patterns.analyze(
      totalReports: curTotal - used.length,
      weights: history.symptomWeights,
      baseCombination: history.combination,
      reports: used,
    );
    final forecast = _forecast(current);
    final pct = ((ratio - 1) * 100).round();
    final rising = [
      for (var i = 1; i < current.length; i++) current[i] > current[i - 1],
    ].where((x) => x).length;

    final reasons = <String>[
      pct >= 0
          ? 'Reports in the last 7 days ($curTotal) are $pct% above the 21-day baseline ($baseTotal).'
          : 'Reports in the last 7 days ($curTotal) are ${-pct}% below the 21-day baseline ($baseTotal).',
      'Current daily average is ${z.toStringAsFixed(1)} standard deviations from the baseline average.',
      if (rising >= 5)
        'Daily volume increased on $rising of the last 6 days.'
      else
        'Daily volume has been fairly stable.',
      'Most frequent symptom combination: ${pattern.topCombination.map((s) => s.label).join(' + ')}.',
      switch (level) {
        RiskLevel.high =>
          'Activity is well above baseline, so this area is flagged High.',
        RiskLevel.medium =>
          'Activity is above baseline, so this area is flagged Medium.',
        RiskLevel.low =>
          'Activity is close to baseline, so this area is rated Low.',
      },
      'Demo heuristic on synthetic sample data. Not a trained model or a medical prediction.',
    ];

    return RiskAssessment(
      areaId: area.id,
      level: level,
      currentDaily: current,
      baselineDaily: baselineDaily,
      symptomCounts: pattern.counts,
      topCombination: pattern.topCombination,
      reasons: reasons,
      updatedAt: now,
      zScore: z,
      forecast: forecast,
    );
  }

  /// Least-squares linear trend over the window, projected 3 days ahead.
  List<int> _forecast(List<int> y) {
    final n = y.length;
    final xm = (n - 1) / 2;
    final ym = y.fold(0, (a, b) => a + b) / n;
    var num = 0.0, den = 0.0;
    for (var i = 0; i < n; i++) {
      num += (i - xm) * (y[i] - ym);
      den += (i - xm) * (i - xm);
    }
    final slope = den == 0 ? 0 : num / den;
    return [
      for (var k = 1; k <= 3; k++)
        max(0, (ym + slope * (n - 1 + k - xm)).round()),
    ];
  }
}
