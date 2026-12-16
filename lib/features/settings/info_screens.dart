import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../symptom_reporting/report_providers.dart';
import 'settings_provider.dart';

class _Block extends StatelessWidget {
  const _Block(this.icon, this.title, this.body);
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.tt.titleSmall),
                const SizedBox(height: 2),
                Text(body, style: context.tt.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) => const AppPage(
    title: 'Privacy information',
    children: [
      _Block(
        Icons.data_usage_rounded,
        'Minimum data',
        'We only collect what is needed: symptoms, severity, duration, an approximate area and an optional note.',
      ),
      _Block(
        Icons.location_searching_rounded,
        'Approximate location',
        'Exact GPS coordinates are not required to report. If you allow location, it is only used on your device to suggest the nearest area.',
      ),
      _Block(
        Icons.groups_outlined,
        'Aggregated only',
        'Maps and statistics show area-level totals. Individual reports and identities are never shown publicly.',
      ),
      _Block(
        Icons.science_outlined,
        'Sample data',
        'Area figures, alerts and analysis in this version are synthetic samples for demonstration.',
      ),
      _Block(
        Icons.health_and_safety_outlined,
        'Not medical advice',
        AppConstants.medicalDisclaimer,
      ),
    ],
  );
}

class DataManagementScreen extends ConsumerWidget {
  const DataManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(reportsProvider).value?.length ?? 0;
    return AppPage(
      title: 'Data management',
      children: [
        AppCard(
          child: Row(
            children: [
              const IconBadge(Icons.assignment_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Stored reports', style: context.tt.titleSmall),
                    Text(
                      '$count report${count == 1 ? '' : 's'} on this device',
                      style: context.tt.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SecondaryButton(
          label: 'Clear my reports',
          icon: Icons.delete_outline_rounded,
          onPressed: count == 0
              ? null
              : () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Clear all reports?',
                    message:
                        'This removes your report history from this device.',
                    confirmLabel: 'Clear',
                    destructive: true,
                  );
                  if (ok) {
                    await ref.read(reportsProvider.notifier).clear();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reports cleared')),
                      );
                    }
                  }
                },
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'Reset app preferences',
          icon: Icons.restart_alt_rounded,
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Reset preferences?',
              message: 'Theme and introduction settings return to defaults.',
              confirmLabel: 'Reset',
            );
            if (ok) await ref.read(settingsProvider.notifier).reset();
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        const InfoBanner(
          'Data export and server sync are not available in this version.',
          icon: Icons.info_outline_rounded,
        ),
      ],
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'About',
    children: [
      const SizedBox(height: 8),
      const Center(child: AppLogo()),
      const SizedBox(height: 16),
      Center(
        child: Text(AppConstants.appName, style: context.tt.headlineSmall),
      ),
      Center(
        child: Text(
          'Version ${AppConstants.version}',
          style: context.tt.bodySmall,
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'Rare Pulse AI helps communities notice unusual health-reporting activity by combining '
        'anonymous symptom reports into area-level patterns.',
        style: context.tt.bodyLarge,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 20),
      const InfoBanner(
        AppConstants.demoDataNotice,
        icon: Icons.science_outlined,
      ),
      const SizedBox(height: 10),
      const InfoBanner(
        AppConstants.medicalDisclaimer,
        icon: Icons.health_and_safety_outlined,
      ),
      const SizedBox(height: 10),
      const InfoBanner(
        'Map data © OpenStreetMap contributors.',
        icon: Icons.map_outlined,
      ),
    ],
  );
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    (
      'How do I report symptoms?',
      'Open the Report tab, select your symptoms, severity, duration and area, then review and submit.',
    ),
    (
      'Is my location shared?',
      'No. Only an approximate area is used. Individual reports are never shown to others.',
    ),
    (
      'What do risk colors mean?',
      'Green is Low, amber is Medium and red is High compared with the usual reporting baseline in that area.',
    ),
    (
      'Is this a diagnosis?',
      'No. The app shows reporting patterns only. Consult a healthcare professional about your health.',
    ),
    (
      'Why is the data labelled sample?',
      'This version uses synthetic data for demonstration until a live data source is connected.',
    ),
  ];

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Help & support',
    children: [
      Text('Frequently asked questions', style: context.tt.titleMedium),
      const SizedBox(height: AppSpacing.md),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, f) in _faqs.indexed) ...[
              if (i > 0) const Divider(),
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(f.$1, style: context.tt.titleSmall),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(f.$2, style: context.tt.bodyMedium)],
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      InfoBanner(
        'Support contact: support@rarepulse.app (placeholder, not monitored in this demo).',
        title: 'Need more help?',
        icon: Icons.support_agent_rounded,
      ),
      const SizedBox(height: AppSpacing.md),
      SecondaryButton(
        label: 'Read privacy information',
        onPressed: () => context.push(Routes.privacy),
      ),
    ],
  );
}
