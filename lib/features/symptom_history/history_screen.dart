import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/state_views.dart';
import '../../data/models/symptom.dart';
import '../../data/models/symptom_report.dart';
import '../health_map/area_providers.dart';
import '../symptom_reporting/report_providers.dart';
import '../../core/constants/app_constants.dart';

enum _Range {
  all('All time', null),
  week('7 days', 7),
  month('30 days', 30);

  const _Range(this.label, this.days);
  final String label;
  final int? days;
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _query = '';
  Severity? _severity;
  _Range _range = _Range.all;

  List<SymptomReport> _filter(
    List<SymptomReport> all,
    String Function(String) areaName,
  ) {
    final q = _query.trim().toLowerCase();
    final now = DateTime.now();
    return all.where((r) {
      if (_severity != null && r.severity != _severity) return false;
      final days = _range.days;
      if (days != null && now.difference(r.createdAt).inDays >= days) {
        return false;
      }
      if (q.isEmpty) return true;
      return r.symptoms.any((s) => s.label.toLowerCase().contains(q)) ||
          areaName(r.areaId).toLowerCase().contains(q) ||
          r.description.toLowerCase().contains(q) ||
          r.id.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsProvider);
    final areas = ref.watch(areaRisksProvider).value ?? const [];
    String areaName(String id) =>
        areas.where((a) => a.area.id == id).firstOrNull?.area.name ?? id;

    return AppPage(
      title: 'My reports',
      body: AsyncBody(
        value: reports,
        onRetry: () => ref.invalidate(reportsProvider),
        data: (all) {
          if (all.isEmpty) {
            return EmptyState(
              icon: Icons.assignment_outlined,
              title: 'No reports yet',
              message: 'Symptom reports you submit will appear here.',
              actionLabel: 'Report symptoms',
              onAction: () => context.go(Routes.report),
            );
          }
          final list = _filter(all, areaName);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Search symptom, area or note',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All severity'),
                      selected: _severity == null,
                      onSelected: (_) => setState(() => _severity = null),
                    ),
                    for (final s in Severity.values) ...[
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(s.label),
                        selected: _severity == s,
                        onSelected: (_) => setState(() => _severity = s),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final r in _Range.values) ...[
                      ChoiceChip(
                        label: Text(r.label),
                        selected: _range == r,
                        onSelected: (_) => setState(() => _range = r),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '${list.length} of ${all.length} reports',
                style: context.tt.bodySmall,
              ),
              const SizedBox(height: 10),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 40),
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching reports',
                    message: 'Try a different search or clear the filters.',
                  ),
                )
              else
                for (final r in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _HistoryTile(
                      report: r,
                      areaName: areaName(r.areaId),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.report, required this.areaName});
  final SymptomReport report;
  final String areaName;

  @override
  Widget build(BuildContext context) {
    final sevColor = switch (report.severity) {
      Severity.mild => context.cs.secondary,
      Severity.moderate => const Color(0xFFE7A640),
      Severity.severe => context.cs.error,
    };
    return AppCard(
      onTap: () => context.push(Routes.historyItem(report.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  Fmt.dateTime(report.createdAt),
                  style: context.tt.bodySmall,
                ),
              ),
              if (report.isSample) const SampleTag(),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: sevColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  report.severity.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: sevColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report.symptoms.map((s) => s.label).join(', '),
            style: context.tt.titleSmall,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 15, color: context.muted),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  areaName,
                  style: context.tt.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.schedule_rounded, size: 15, color: context.muted),
              const SizedBox(width: 4),
              Text(report.duration.label, style: context.tt.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}
