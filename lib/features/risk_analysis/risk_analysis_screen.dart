import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/risk_style.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_charts.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/chart_container.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/risk_badge.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/risk_assessment.dart';
import '../health_map/area_providers.dart';
import 'prediction_api_client.dart';
import 'risk_analysis_service.dart';

class RiskAnalysisScreen extends ConsumerWidget {
  const RiskAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(analysisProvider);
    return AppPage(
      title: 'AI risk analysis',
      body: AsyncBody<AnalysisResult>(
        value: value,
        onRetry: () => ref.invalidate(analysisProvider),
        data: (result) {
          final list = result.risks;
          final isMl = result.source == AnalysisSource.ml;
          final sorted = [...list]
            ..sort((a, b) => b.assessment.ratio.compareTo(a.assessment.ratio));
          final unusual = sorted.where((r) => r.assessment.isUnusual).toList();
          final updated = list
              .map((e) => e.assessment.updatedAt)
              .reduce((a, b) => a.isAfter(b) ? a : b);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              if (isMl)
                const InfoBanner(
                  'Results come from the configured ML server. They are statistical estimates, '
                  'not medically validated outbreak predictions.',
                  title: 'ML ANALYSIS',
                  icon: Icons.hub_outlined,
                )
              else
                InfoBanner(
                  'This screen uses a transparent rule-based demo heuristic on synthetic sample data. '
                  'It is not a trained machine-learning model and not a medically validated prediction.',
                  title: 'DEMO ANALYSIS',
                  icon: Icons.science_outlined,
                  color: context.cs.error,
                ),
              if (result.notice != null) ...[
                const SizedBox(height: AppSpacing.md),
                InfoBanner(
                  result.notice!,
                  icon: Icons.cloud_off_outlined,
                  color: const Color(0xFFE7A640),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  children: [
                    _StatusRow(
                      icon: Icons.rule_rounded,
                      label: 'Active mode',
                      value: isMl ? 'ML server' : 'Demo heuristic',
                      valueColor: context.cs.secondary,
                    ),
                    const Divider(height: 22),
                    _StatusRow(
                      icon: isMl
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      label: 'ML server',
                      value: isMl
                          ? 'Connected'
                          : (mlApiBaseUrl.isEmpty
                                ? 'Not configured'
                                : 'Unavailable'),
                    ),
                    const Divider(height: 22),
                    _StatusRow(
                      icon: Icons.update_rounded,
                      label: 'Data freshness',
                      value: 'Updated ${Fmt.ago(updated)}',
                    ),
                    const Divider(height: 22),
                    _StatusRow(
                      icon: Icons.flag_outlined,
                      label: 'Unusual activity',
                      value: '${unusual.length} of ${list.length} areas',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ChartContainer(
                title: 'Current vs baseline',
                subtitle: 'Sample reports in the last 7 days',
                legend: [
                  LegendItem('Baseline', context.muted.withValues(alpha: 0.6)),
                  LegendItem('Current', context.cs.secondary),
                ],
                height: 210,
                child: ComparisonBarChart(
                  labels: [for (final r in list) r.area.name],
                  current: [for (final r in list) r.assessment.currentTotal],
                  baseline: [for (final r in list) r.assessment.baselineTotal],
                  currentColors: [for (final r in list) r.level.color],
                ),
              ),
              const SectionHeader('Area-wise risk summaries'),
              for (final r in sorted)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _AreaRow(risk: r),
                ),
              const SectionHeader('How this analysis works'),
              const AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Step(
                      Icons.show_chart_rounded,
                      'Baseline comparison',
                      'Reports from the last 7 days are compared with the typical 7-day total for the same area.',
                    ),
                    _Step(
                      Icons.rule_rounded,
                      'Risk categories',
                      'Below 1.25× baseline is Low (green), 1.25–1.6× is Medium (amber), 1.6× or more is High (red).',
                    ),
                    _Step(
                      Icons.trending_up_rounded,
                      'Trend & combinations',
                      'Rising daily volume and frequent symptom combinations are shown as supporting context.',
                    ),
                    _Step(
                      Icons.hub_outlined,
                      'Real ML mode',
                      'An optional machine-learning backend can be connected later. Until then results always come from this demo heuristic.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const InfoBanner(
                AppConstants.medicalDisclaimer,
                icon: Icons.health_and_safety_outlined,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: context.muted),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: context.tt.bodyMedium)),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: context.tt.titleSmall?.copyWith(color: valueColor),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({required this.risk});
  final AreaRisk risk;

  @override
  Widget build(BuildContext context) {
    final a = risk.assessment;
    return AppCard(
      onTap: () => context.push(Routes.area(risk.area.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(risk.area.name, style: context.tt.titleSmall),
              ),
              RiskBadge(risk.level, compact: true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Indicator(
                label: 'Ratio',
                value: '${a.ratio.toStringAsFixed(2)}×',
              ),
              _Indicator(
                label: 'Change',
                value: Fmt.percent(a.changePercent),
                color: risk.level.color,
              ),
              _Indicator(label: 'Unusual', value: a.isUnusual ? 'Yes' : 'No'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Top pattern: ${a.topCombination.map((s) => s.label).join(' + ')}',
            style: context.tt.bodySmall,
          ),
          if (a.forecast.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Next 3 days (${a.isDemo ? 'linear trend, demo' : 'ML forecast'}): ${a.forecast.join(', ')} reports/day',
              style: context.tt.bodySmall,
            ),
          ],
          const SizedBox(height: 2),
          Text(
            a.reasons.first,
            style: context.tt.bodySmall?.copyWith(color: context.cs.onSurface),
          ),
        ],
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.tt.bodySmall),
        Text(value, style: context.tt.titleSmall?.copyWith(color: color)),
      ],
    ),
  );
}

class _Step extends StatelessWidget {
  const _Step(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.tt.titleSmall),
              Text(body, style: context.tt.bodySmall),
            ],
          ),
        ),
      ],
    ),
  );
}
