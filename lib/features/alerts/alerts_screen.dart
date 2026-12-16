import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/alert_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/health_alert.dart';
import '../../data/models/risk_assessment.dart';
import '../health_map/area_providers.dart';
import 'alert_providers.dart';
import '../../core/constants/app_constants.dart';

class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends ConsumerState<AlertsScreen> {
  RiskLevel? _level;
  bool _unreadOnly = false;

  List<HealthAlert> _filtered(List<HealthAlert> l) => l
      .where(
        (a) =>
            (_level == null || a.level == _level) &&
            (!_unreadOnly || !a.isRead),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(alertsProvider);
    final areas = ref.watch(areaRisksProvider).value ?? const [];
    String areaName(String id) =>
        areas.where((a) => a.area.id == id).firstOrNull?.area.name ?? '';
    final cutoff = DateTime.now().subtract(const Duration(days: 7));

    return DefaultTabController(
      length: 2,
      child: AppPage(
        title: 'Alerts',
        showBack: false,
        actions: [
          IconButton(
            tooltip: 'Mark all as read',
            icon: const Icon(Icons.done_all_rounded),
            onPressed: () => ref.read(alertsProvider.notifier).markAllRead(),
          ),
          IconButton(
            tooltip: 'Notification preferences',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push(Routes.notificationPrefs),
          ),
        ],
        appBarBottom: TabBar(
          labelColor: context.cs.secondary,
          unselectedLabelColor: context.muted,
          indicatorColor: context.cs.secondary,
          dividerColor: context.border,
          tabs: const [
            Tab(text: 'Recent'),
            Tab(text: 'History'),
          ],
        ),
        body: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Unread'),
                    selected: _unreadOnly,
                    onSelected: (v) => setState(() => _unreadOnly = v),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _level == null,
                    onSelected: (_) => setState(() => _level = null),
                  ),
                  for (final l in RiskLevel.values.reversed) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(l.label),
                      selected: _level == l,
                      onSelected: (_) => setState(() => _level = l),
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: AsyncBody<List<HealthAlert>>(
                value: alerts,
                onRetry: () => ref.invalidate(alertsProvider),
                data: (all) => TabBarView(
                  children: [
                    _AlertList(
                      alerts: _filtered(
                        all.where((a) => a.createdAt.isAfter(cutoff)).toList(),
                      ),
                      areaName: areaName,
                      emptyMessage: 'No recent alerts match your filters.',
                    ),
                    _AlertList(
                      alerts: _filtered(
                        all.where((a) => !a.createdAt.isAfter(cutoff)).toList(),
                      ),
                      areaName: areaName,
                      emptyMessage: 'No older alerts match your filters.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertList extends StatelessWidget {
  const _AlertList({
    required this.alerts,
    required this.areaName,
    required this.emptyMessage,
  });
  final List<HealthAlert> alerts;
  final String Function(String) areaName;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return EmptyState(
        icon: Icons.notifications_off_outlined,
        title: 'No alerts',
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: alerts.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, i) => AlertCard(
        alert: alerts[i],
        areaName: areaName(alerts[i].areaId),
        onTap: () => context.push(Routes.alert(alerts[i].id)),
      ),
    );
  }
}
