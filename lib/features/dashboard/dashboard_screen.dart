import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/risk_style.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/alert_card.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_charts.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/chart_container.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/health_info_card.dart';
import '../../core/widgets/risk_badge.dart';
import '../../core/widgets/stat_card.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/risk_assessment.dart';
import '../alerts/alert_providers.dart';
import '../authentication/auth_provider.dart';
import '../awareness/awareness_providers.dart';
import '../health_map/area_providers.dart';
import '../symptom_reporting/report_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final selected = ref.watch(selectedAreaProvider);
    final risks = ref.watch(areaRisksProvider);
    final reports = ref.watch(reportsProvider);
    final alerts = ref.watch(alertsProvider);
    final articles = ref.watch(articlesProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(analysisProvider);
            ref.invalidate(alertsProvider);
            ref.invalidate(reportsProvider);
          },
          child: ContentWidth(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _Header(
                  name: user?.firstName ?? 'there',
                  initials: user?.initials ?? '?',
                ),
                const SizedBox(height: AppSpacing.lg),
                AsyncBody<AreaRisk?>(
                  value: selected,
                  onRetry: () => ref.invalidate(analysisProvider),
                  data: (a) => a == null
                      ? const SizedBox.shrink()
                      : _AreaOverview(areaRisk: a),
                ),
                const SizedBox(height: AppSpacing.md),
                _StatsRow(
                  reportCount: reports.value?.length,
                  unread: ref.watch(unreadAlertCountProvider),
                  areaRisk: selected.value,
                ),
                const SizedBox(height: AppSpacing.lg),
                _QuickReport(onTap: () => context.go(Routes.report)),
                SectionHeader(
                  'Area risk summary',
                  actionLabel: 'AI analysis',
                  onAction: () => context.push(Routes.analysis),
                ),
                AsyncBody<List<AreaRisk>>(
                  value: risks,
                  onRetry: () => ref.invalidate(analysisProvider),
                  data: (list) => _AreaStrip(list: list),
                ),
                SectionHeader(
                  'Recent alerts',
                  actionLabel: 'See all',
                  onAction: () => context.go(Routes.alerts),
                ),
                AsyncBody<List<dynamic>>(
                  value: alerts.whenData((l) => l.take(2).toList()),
                  data: (list) => Column(
                    children: [
                      for (final a in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: AlertCard(
                            alert: a,
                            areaName:
                                risks.value
                                    ?.where((r) => r.area.id == a.areaId)
                                    .firstOrNull
                                    ?.area
                                    .name ??
                                '',
                            onTap: () => context.push(Routes.alert(a.id)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SectionHeader('Symptom activity'),
                if (selected.value != null)
                  _ActivityChart(areaRisk: selected.value!),
                const SectionHeader('Explore'),
                const _Shortcuts(),
                SectionHeader(
                  'Health awareness',
                  actionLabel: 'See all',
                  onAction: () => context.push(Routes.awareness),
                ),
                AsyncBody(
                  value: articles,
                  data: (list) => Column(
                    children: [
                      for (final a in list.take(3))
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: HealthInfoCard(
                            article: a,
                            onTap: () => context.push(Routes.article(a.id)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                const InfoBanner(
                  '${AppConstants.demoDataNotice} ${AppConstants.medicalDisclaimer}',
                  icon: Icons.health_and_safety_outlined,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.initials});
  final String name;
  final String initials;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Fmt.greeting(),
              style: context.tt.bodyMedium?.copyWith(color: context.muted),
            ),
            Text(
              name,
              style: context.tt.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => context.go(Routes.profile),
        child: CircleAvatar(
          radius: 24,
          backgroundColor: context.cs.primary,
          child: Text(
            initials,
            style: TextStyle(
              color: context.cs.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    ],
  );
}

class _AreaOverview extends StatelessWidget {
  const _AreaOverview({required this.areaRisk});
  final AreaRisk areaRisk;

  @override
  Widget build(BuildContext context) {
    final a = areaRisk.assessment;
    final c = areaRisk.level.color;
    return AppCard(
      onTap: () => context.push(Routes.area(areaRisk.area.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 18,
                color: context.cs.secondary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Your area · ${areaRisk.area.name}',
                  style: context.tt.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              RiskBadge(areaRisk.level, compact: true),
            ],
          ),
          const SizedBox(height: 14),
          Text('Health status overview', style: context.tt.bodySmall),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${a.currentTotal}',
                style: context.tt.headlineMedium?.copyWith(color: c),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'sample reports this week\n${Fmt.percent(a.changePercent)} vs baseline',
                    style: context.tt.bodySmall,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            a.reasons.first,
            style: context.tt.bodySmall?.copyWith(color: context.cs.onSurface),
          ),
          const SizedBox(height: 8),
          Text(
            'Updated ${Fmt.ago(a.updatedAt)} · ${a.isDemo ? 'Demo analysis' : 'ML analysis'}',
            style: context.tt.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.reportCount,
    required this.unread,
    required this.areaRisk,
  });
  final int? reportCount;
  final int unread;
  final AreaRisk? areaRisk;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: StatCard(
          icon: Icons.assignment_outlined,
          label: 'My reports',
          value: '${reportCount ?? 0}',
          onTap: () => context.push(Routes.history),
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: StatCard(
          icon: Icons.notifications_active_outlined,
          label: 'Unread alerts',
          value: '$unread',
          color: unread > 0 ? const Color(0xFFE7A640) : null,
          onTap: () => context.go(Routes.alerts),
        ),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: StatCard(
          icon: Icons.insights_rounded,
          label: 'Area risk',
          value: areaRisk?.level.label ?? '–',
          color: areaRisk?.level.color,
          onTap: () => context.push(Routes.analysis),
        ),
      ),
    ],
  );
}

class _QuickReport extends StatelessWidget {
  const _QuickReport({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.cs.primary,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: context.cs.onPrimary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.add_rounded, color: context.cs.onPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Report symptoms',
                    style: context.tt.titleMedium?.copyWith(
                      color: context.cs.onPrimary,
                    ),
                  ),
                  Text(
                    'Feeling unwell? It takes under a minute.',
                    style: context.tt.bodySmall?.copyWith(
                      color: context.cs.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_rounded, color: context.cs.onPrimary),
          ],
        ),
      ),
    ),
  );
}

class _AreaStrip extends StatelessWidget {
  const _AreaStrip({required this.list});
  final List<AreaRisk> list;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
      itemBuilder: (_, i) {
        final r = list[i];
        return SizedBox(
          width: 150,
          child: AppCard(
            padding: const EdgeInsets.all(14),
            onTap: () => context.push(Routes.area(r.area.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.area.name,
                  style: context.tt.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                RiskBadge(r.level, compact: true),
                const Spacer(),
                Text(
                  '${r.assessment.currentTotal} reports',
                  style: context.tt.bodySmall,
                ),
                Text(
                  '${Fmt.percent(r.assessment.changePercent)} vs baseline',
                  style: context.tt.bodySmall?.copyWith(
                    color: r.level.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.areaRisk});
  final AreaRisk areaRisk;

  @override
  Widget build(BuildContext context) {
    final a = areaRisk.assessment;
    return ChartContainer(
      title: '${areaRisk.area.name} · last 7 days',
      subtitle: 'Sample daily reports vs usual baseline',
      legend: [
        LegendItem('Current', areaRisk.level.color),
        LegendItem('Baseline', context.muted),
      ],
      child: TrendLineChart(
        current: a.currentDaily,
        baseline: a.baselineDaily,
        endDate: a.updatedAt,
        color: areaRisk.level.color,
      ),
    );
  }
}

class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.history_rounded, 'History', Routes.history, false),
      (Icons.map_outlined, 'Health map', Routes.map, true),
      (Icons.psychology_outlined, 'AI analysis', Routes.analysis, false),
      (Icons.menu_book_outlined, 'Awareness', Routes.awareness, false),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth < 340 ? 2 : 4;
        return GridView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            mainAxisExtent: 104,
          ),
          children: [
            for (final i in items)
              AppCard(
                padding: const EdgeInsets.all(8),
                onTap: () => i.$4 ? context.go(i.$3) : context.push(i.$3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconBadge(i.$1, size: 38),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        i.$2,
                        style: context.tt.bodySmall?.copyWith(
                          color: context.cs.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
