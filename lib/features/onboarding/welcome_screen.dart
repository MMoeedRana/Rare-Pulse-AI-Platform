import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const points = [
      (
        Icons.edit_note_rounded,
        'Report symptoms',
        'Share how you feel in under a minute.',
      ),
      (
        Icons.map_outlined,
        'See area patterns',
        'Follow aggregated community activity on a map.',
      ),
      (
        Icons.notifications_active_outlined,
        'Get health alerts',
        'Be informed about unusual reporting activity.',
      ),
    ];
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              const SizedBox(height: 24),
              const Center(child: AppLogo()),
              const SizedBox(height: 24),
              Text(
                'Welcome to\n${AppConstants.appName}',
                textAlign: TextAlign.center,
                style: context.tt.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Community-level health pattern monitoring. We look at aggregated '
                'symptom reports to spot unusual activity early.',
                textAlign: TextAlign.center,
                style: context.tt.bodyLarge?.copyWith(color: context.muted),
              ),
              const SizedBox(height: 28),
              for (final p in points) ...[
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      IconBadge(p.$1),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.$2, style: context.tt.titleSmall),
                            Text(p.$3, style: context.tt.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              const InfoBanner(
                AppConstants.medicalDisclaimer,
                icon: Icons.health_and_safety_outlined,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Get started',
                onPressed: () => context.go(Routes.onboarding),
              ),
              const SizedBox(height: 10),
              SecondaryButton(
                label: 'I already have an account',
                onPressed: () => context.go(Routes.login),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
