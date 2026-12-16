import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/icons.dart';
import '../../core/widgets/state_views.dart';
import '../health_map/area_providers.dart';
import '../symptom_reporting/report_providers.dart';
import '../../core/constants/app_constants.dart';

class HistoryDetailScreen extends ConsumerWidget {
  const HistoryDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(reportsProvider);
    return AppPage(
      title: 'Report details',
      body: AsyncBody(
        value: reports,
        data: (list) {
          final r = list.where((e) => e.id == id).firstOrNull;
          if (r == null) {
            return const EmptyState(
              icon: Icons.find_in_page_outlined,
              title: 'Report not found',
              message: 'This report is no longer available.',
            );
          }
          final area = ref.watch(areaRiskProvider(r.areaId)).value?.area;
          Widget row(String l, String v) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(l, style: context.tt.bodySmall),
                ),
                Expanded(child: Text(v, style: context.tt.titleSmall)),
              ],
            ),
          );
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
                          child: Text(r.id, style: context.tt.titleMedium),
                        ),
                        if (r.isSample) const SampleTag(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      Fmt.dateTime(r.createdAt),
                      style: context.tt.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in r.symptoms)
                          Chip(
                            avatar: Icon(s.icon, size: 16),
                            label: Text(s.label),
                          ),
                      ],
                    ),
                    const Divider(height: 28),
                    row('Severity', r.severity.label),
                    const Divider(),
                    row('Duration', r.duration.label),
                    const Divider(),
                    row(
                      'Area',
                      area == null ? r.areaId : '${area.name}, ${area.city}',
                    ),
                    const Divider(),
                    row(
                      'Description',
                      r.description.isEmpty ? 'None' : r.description,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const InfoBanner(
                'This record describes what you reported. It is not a medical assessment.',
                icon: Icons.info_outline_rounded,
              ),
            ],
          );
        },
      ),
    );
  }
}
