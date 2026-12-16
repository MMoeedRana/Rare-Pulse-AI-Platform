import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/errors/app_exception.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../health_map/area_providers.dart';
import 'report_providers.dart';
import '../../core/constants/app_constants.dart';

class ReportReviewScreen extends ConsumerStatefulWidget {
  const ReportReviewScreen({super.key});

  @override
  ConsumerState<ReportReviewScreen> createState() => _ReportReviewScreenState();
}

class _ReportReviewScreenState extends ConsumerState<ReportReviewScreen> {
  bool _submitting = false;
  String? _error;

  Future<void> _submit() async {
    if (_submitting) return; // prevents accidental double submission
    final ok = await showConfirmDialog(
      context,
      title: 'Submit report?',
      message: 'Your report will be added to area-level statistics. You cannot edit it afterwards.',
      confirmLabel: 'Submit',
    );
    if (!ok || !mounted) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final report = await ref
          .read(reportsProvider.notifier)
          .submit(ref.read(reportDraftProvider));
      ref.read(reportDraftProvider.notifier).reset();
      if (mounted) context.go(Routes.reportSuccess, extra: report.id);
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(e));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(reportDraftProvider);
    final area = d.areaId == null
        ? null
        : ref.watch(areaRiskProvider(d.areaId!)).value?.area;

    Widget row(String label, Widget value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 96, child: Text(label, style: context.tt.bodySmall)),
          Expanded(child: value),
        ],
      ),
    );

    return AppPage(
      title: 'Review report',
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PrimaryButton(
            label: 'Submit report',
            icon: Icons.send_rounded,
            loading: _submitting,
            onPressed: _submit,
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            label: 'Edit',
            onPressed: _submitting ? null : () => context.pop(),
          ),
        ],
      ),
      children: [
        Text('Please check your details', style: context.tt.titleLarge),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            children: [
              row(
                'Symptoms',
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in d.symptoms)
                      Chip(
                        label: Text(s.label),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ),
              const Divider(),
              row(
                'Severity',
                Text(d.severity?.label ?? '–', style: context.tt.titleSmall),
              ),
              const Divider(),
              row(
                'Duration',
                Text(d.duration?.label ?? '–', style: context.tt.titleSmall),
              ),
              const Divider(),
              row(
                'Area',
                Text(
                  area == null ? '–' : '${area.name}, ${area.city}',
                  style: context.tt.titleSmall,
                ),
              ),
              const Divider(),
              row(
                'Description',
                Text(
                  d.description.trim().isEmpty ? 'None' : d.description.trim(),
                  style: context.tt.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          InfoBanner(
            _error!,
            icon: Icons.error_outline_rounded,
            color: context.cs.error,
          ),
        ],
        const SizedBox(height: 12),
        const InfoBanner(
          'Reports are stored as approximate area data. This is not a diagnosis; consult a healthcare professional if you are concerned.',
          icon: Icons.lock_outline_rounded,
        ),
      ],
    );
  }
}
