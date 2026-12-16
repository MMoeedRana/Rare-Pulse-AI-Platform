import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/risk_style.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_charts.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/chart_container.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/risk_badge.dart';
import '../../core/widgets/state_views.dart';
import '../../data/datasources/sample_data.dart';
import '../../data/models/risk_assessment.dart';
import '../authentication/auth_provider.dart';
import '../health_map/area_providers.dart';

class AreaDetailsScreen extends ConsumerWidget {
  const AreaDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(areaRiskProvider(id));
    final myArea = ref.watch(authProvider)?.areaId;
    return AppPage(
      title: value.value?.area.name ?? 'Area details',
      body: AsyncBody<AreaRisk?>(
        value: value,
        onRetry: () => ref.invalidate(areaRisksProvider),
        data: (r) {
          if (r == null) {
            return const EmptyState(
              icon: Icons.location_off_outlined,
              title: 'Area not found',
              message: 'This area is not available.',
            );
          }
          final a = r.assessment;
          final color = r.level.color;
          final total = a.symptomCounts.values.fold(0, (x, y) => x + y);
          final sorted =
              a.symptomCounts.entries.where((e) => e.value > 0).toList()
                ..sort((x, y) => y.value.compareTo(x.value));
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${r.area.name}, ${r.area.city}',
                            style: context.tt.titleLarge,
                          ),
                        ),
                        RiskBadge(r.level),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Updated ${Fmt.dateTime(a.updatedAt)}',
                      style: context.tt.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _Metric(
                          label: 'Sample reports\n(7 days)',
                          value: '${a.currentTotal}',
                          color: color,
                        ),
                        _Metric(
                          label: 'Baseline\n(7 days)',
                          value: '${a.baselineTotal}',
                        ),
                        _Metric(
                          label: 'Change vs\nbaseline',
                          value: Fmt.percent(a.changePercent),
                          color: color,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ChartContainer(
                title: 'Reporting trend',
                subtitle: 'Daily sample reports, last 7 days',
                legend: [
                  LegendItem('Current', color),
                  LegendItem('Historical baseline', context.muted),
                ],
                child: TrendLineChart(
                  current: a.currentDaily,
                  baseline: a.baselineDaily,
                  endDate: a.updatedAt,
                  color: color,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (sorted.isEmpty)
                const EmptyState(
                  icon: Icons.bar_chart_rounded,
                  title: 'No symptom data',
                  message: 'No reports in this area yet.',
                )
              else
                ChartContainer(
                  title: 'Symptom distribution',
                  subtitle: 'Mentions across sample reports',
                  height: 210,
                  child: LabeledBarChart(
                    bars: [
                      for (final e in sorted)
                        (e.key.label, e.value.toDouble(), context.cs.secondary),
                    ],
                  ),
                ),
              if (sorted.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    children: [
                      for (final e in sorted.take(5))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 92,
                                child: Text(
                                  e.key.label,
                                  style: context.tt.bodyMedium,
                                ),
                              ),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: LinearProgressIndicator(
                                    value: total == 0 ? 0 : e.value / total,
                                    minHeight: 8,
                                    color: context.cs.secondary,
                                    backgroundColor: context.border,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 48,
                                child: Text(
                                  '${total == 0 ? 0 : (e.value / total * 100).round()}%',
                                  textAlign: TextAlign.end,
                                  style: context.tt.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SectionHeader('Why this risk level?'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final reason in a.reasons)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 6, right: 10),
                              child: Icon(Icons.circle, size: 7, color: color),
                            ),
                            Expanded(
                              child: Text(reason, style: context.tt.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SectionHeader('Recommended precautions'),
              AppCard(
                child: Column(
                  children: [
                    for (final tip in SampleData.recommendationsFor(r.level))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(tip, style: context.tt.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (myArea != r.area.id)
                SecondaryButton(
                  label: 'Set as my area',
                  icon: Icons.push_pin_outlined,
                  onPressed: () async {
                    await ref
                        .read(authProvider.notifier)
                        .updateProfile(areaId: r.area.id);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${r.area.name} is now your area.'),
                        ),
                      );
                    }
                  },
                ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'View AI analysis',
                icon: Icons.psychology_outlined,
                onPressed: () => context.push(Routes.analysis),
              ),
              const SizedBox(height: AppSpacing.lg),
              const InfoBanner(
                '${AppConstants.demoDataNotice} ${AppConstants.medicalDisclaimer}',
                icon: Icons.science_outlined,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: context.tt.headlineSmall?.copyWith(color: color),
          ),
        ),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: context.tt.bodySmall),
      ],
    ),
  );
}
