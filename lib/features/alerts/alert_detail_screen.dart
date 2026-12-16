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
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/risk_badge.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/health_alert.dart';
import '../health_map/area_providers.dart';
import 'alert_providers.dart';

class AlertDetailScreen extends ConsumerStatefulWidget {
  const AlertDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<AlertDetailScreen> createState() => _AlertDetailScreenState();
}

class _AlertDetailScreenState extends ConsumerState<AlertDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Opening an alert marks it as read.
    Future.microtask(
      () => ref.read(alertsProvider.notifier).markRead(widget.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(alertsProvider);
    return AppPage(
      title: 'Alert details',
      body: AsyncBody<List<HealthAlert>>(
        value: alerts,
        data: (list) {
          final a = list.where((e) => e.id == widget.id).firstOrNull;
          if (a == null) {
            return const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'Alert not found',
              message: 'This alert is unavailable.',
            );
          }
          final area = ref.watch(areaRiskProvider(a.areaId)).value?.area;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              AppCard(
                borderColor: a.level.color.withValues(alpha: 0.5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RiskBadge(a.level),
                              if (a.isSample)
                                const SampleTag(label: 'Sample alert'),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(alertsProvider.notifier)
                              .markRead(a.id, read: !a.isRead),
                          child: Text(a.isRead ? 'Mark unread' : 'Mark read'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(a.title, style: context.tt.titleLarge),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: context.muted,
                            ),
                            const SizedBox(width: 4),
                            Text(area?.name ?? '', style: context.tt.bodySmall),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: context.muted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              Fmt.dateTime(a.createdAt),
                              style: context.tt.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(a.message, style: context.tt.bodyLarge),
                  ],
                ),
              ),
              const SectionHeader('Preventive recommendations'),
              AppCard(
                child: Column(
                  children: [
                    for (final tip in a.recommendations)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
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
              if (area != null)
                PrimaryButton(
                  label: 'View ${area.name} details',
                  icon: Icons.insights_rounded,
                  onPressed: () => context.push(Routes.area(area.id)),
                ),
              const SizedBox(height: AppSpacing.lg),
              InfoBanner(
                '${a.isSample ? 'This is a sample alert based on synthetic data. ' : ''}${AppConstants.medicalDisclaimer}',
                icon: Icons.health_and_safety_outlined,
              ),
            ],
          );
        },
      ),
    );
  }
}
