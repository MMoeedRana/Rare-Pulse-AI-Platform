import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/services/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/symptom_select_card.dart';
import '../../data/models/symptom.dart';
import '../../data/repositories/repository_providers.dart';
import '../health_map/area_providers.dart';
import 'report_providers.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  late final TextEditingController _desc;
  String? _error;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _desc = TextEditingController(
      text: ref.read(reportDraftProvider).description,
    );
  }

  @override
  void dispose() {
    _desc.dispose();
    super.dispose();
  }

  void _review() {
    final d = ref.read(reportDraftProvider);
    String? err;
    if (d.symptoms.isEmpty) {
      err = 'Select at least one symptom.';
    } else if (d.severity == null) {
      err = 'Choose how severe your symptoms are.';
    } else if (d.duration == null) {
      err = 'Choose how long you have had symptoms.';
    } else if (d.areaId == null) {
      err = 'Select your approximate area.';
    }
    setState(() => _error = err);
    if (err == null) context.push(Routes.reportReview);
  }

  Future<void> _useLocation() async {
    setState(() => _locating = true);
    final areas =
        ref.read(areaRisksProvider).value?.map((e) => e.area).toList() ?? [];
    final svc = ref.read(locationServiceProvider);
    final area = await svc.nearestArea(areas);
    final status = area == null ? await svc.status() : LocationStatus.granted;
    if (!mounted) return;
    setState(() => _locating = false);
    if (area != null) {
      ref.read(reportDraftProvider.notifier).setArea(area.id);
    } else {
      final msg = switch (status) {
        LocationStatus.denied =>
          'Location permission denied. Please choose your area manually.',
        LocationStatus.deniedForever =>
          'Location is blocked. Enable it in Settings or choose manually.',
        LocationStatus.serviceDisabled =>
          'Location services are off. Please choose your area manually.',
        _ =>
          'Could not detect a monitored area nearby. Please choose manually.',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(reportDraftProvider);
    final ctrl = ref.read(reportDraftProvider.notifier);
    final areas = ref.watch(areaRisksProvider).value ?? const [];

    return AppPage(
      title: 'Report symptoms',
      showBack: false,
      bottom: PrimaryButton(
        label: 'Review report',
        icon: Icons.fact_check_outlined,
        onPressed: _review,
      ),
      children: [
        Text('How are you feeling?', style: context.tt.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Select all that apply. Your report is combined with others to show area-level patterns.',
          style: context.tt.bodyMedium?.copyWith(color: context.muted),
        ),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.md),
          InfoBanner(
            _error!,
            icon: Icons.error_outline_rounded,
            color: context.cs.error,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth < 330 ? 1 : 2;
            final w = (c.maxWidth - (cols - 1) * AppSpacing.md) / cols;
            return Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                for (final s in SymptomType.values)
                  SizedBox(
                    width: w,
                    child: SymptomSelectCard(
                      symptom: s,
                      selected: draft.symptoms.contains(s),
                      onTap: () => ctrl.toggleSymptom(s),
                    ),
                  ),
              ],
            );
          },
        ),
        const SectionHeader('Severity'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in Severity.values)
              ChoiceChip(
                label: Text(s.label),
                selected: draft.severity == s,
                onSelected: (_) => ctrl.setSeverity(s),
              ),
          ],
        ),
        if (draft.severity != null) ...[
          const SizedBox(height: 6),
          Text(draft.severity!.hint, style: context.tt.bodySmall),
        ],
        const SectionHeader('How long have you had symptoms?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in SymptomDuration.values)
              ChoiceChip(
                label: Text(d.label),
                selected: draft.duration == d,
                onSelected: (_) => ctrl.setDuration(d),
              ),
          ],
        ),
        const SectionHeader('Approximate area'),
        DropdownButtonFormField<String>(
          key: ValueKey(draft.areaId),
          initialValue: areas.any((a) => a.area.id == draft.areaId)
              ? draft.areaId
              : null,
          isExpanded: true,
          hint: const Text('Select your area'),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.location_on_outlined, size: 20),
          ),
          items: [
            for (final a in areas)
              DropdownMenuItem(
                value: a.area.id,
                child: Text('${a.area.name}, ${a.area.city}'),
              ),
          ],
          onChanged: (v) => v == null ? null : ctrl.setArea(v),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: _locating
              ? 'Finding your area…'
              : 'Use my approximate location',
          icon: Icons.my_location_rounded,
          onPressed: _locating ? null : _useLocation,
        ),
        const SizedBox(height: 6),
        Text(
          'Only the nearest area is used. Your exact position is never saved or shared.',
          style: context.tt.bodySmall,
        ),
        const SectionHeader('Description (optional)'),
        AppTextField(
          label: 'Anything else to add?',
          hint: 'Avoid names or personal details',
          controller: _desc,
          maxLines: 4,
          maxLength: 300,
          onChanged: ctrl.setDescription,
        ),
        const SizedBox(height: AppSpacing.md),
        const InfoBanner(
          AppConstants.medicalDisclaimer,
          icon: Icons.health_and_safety_outlined,
        ),
      ],
    );
  }
}
