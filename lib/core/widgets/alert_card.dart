import 'package:material_ui/material_ui.dart';

import '../../data/models/health_alert.dart';
import '../theme/app_theme.dart';
import '../theme/risk_style.dart';
import '../utils/formatters.dart';
import 'app_card.dart';
import 'common_widgets.dart';
import 'risk_badge.dart';

class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.alert,
    required this.areaName,
    required this.onTap,
  });
  final HealthAlert alert;
  final String areaName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: alert.isRead
          ? null
          : alert.level.color.withValues(alpha: 0.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(alert.level.icon, color: alert.level.color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: RiskBadge(alert.level, compact: true)),
                    const SizedBox(width: 6),
                    if (alert.isSample) const SampleTag(),
                    const Spacer(),
                    if (!alert.isRead)
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: alert.level.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  alert.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.titleSmall?.copyWith(
                    fontWeight: alert.isRead
                        ? FontWeight.w500
                        : FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$areaName · ${Fmt.ago(alert.createdAt)}',
                  style: context.tt.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
