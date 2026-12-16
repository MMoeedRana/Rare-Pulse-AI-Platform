import '../../data/datasources/sample_data.dart';
import '../../data/models/health_alert.dart';
import '../../data/models/risk_assessment.dart';

/// Creates alerts from unusual reporting activity without flooding the user.
class AlertGenerator {
  const AlertGenerator({this.cooldown = const Duration(hours: 24)});

  /// Minimum gap between alerts for the same area at the same (or lower) level.
  final Duration cooldown;

  List<HealthAlert> generate({
    required List<AreaRisk> risks,
    required List<HealthAlert> existing,
    required DateTime now,
  }) {
    final out = <HealthAlert>[];
    for (final r in risks) {
      if (r.level == RiskLevel.low) continue;
      final recent = existing.where(
        (a) => a.areaId == r.area.id && now.difference(a.createdAt) < cooldown,
      );
      // Skip when a recent alert already covers this level or a higher one.
      if (recent.any((a) => a.level.index >= r.level.index)) continue;

      final a = r.assessment;
      final pct = (a.changePercent * 100).round();
      out.add(
        HealthAlert(
          id: 'gen-${r.area.id}-${now.millisecondsSinceEpoch}',
          title: r.level == RiskLevel.high
              ? 'Unusual rise in reports in ${r.area.name}'
              : 'Reporting above baseline in ${r.area.name}',
          message:
              'Reports in ${r.area.name} are $pct% above the usual baseline. '
              'Most frequent pattern: ${a.topCombination.map((s) => s.label).join(' + ')}.',
          areaId: r.area.id,
          level: r.level,
          createdAt: now,
          recommendations: SampleData.recommendationsFor(r.level),
          isSample: a.isDemo,
        ),
      );
    }
    return out;
  }
}
