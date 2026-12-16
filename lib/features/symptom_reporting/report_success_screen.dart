import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';

class ReportSuccessScreen extends StatelessWidget {
  const ReportSuccessScreen({super.key, this.reportId});
  final String? reportId;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(Routes.home);
      },
      child: Scaffold(
        body: SafeArea(
          child: ContentWidth(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) =>
                        Transform.scale(scale: v, child: child),
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 60,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('Report submitted', style: context.tt.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Thank you for helping your community stay informed.',
                    textAlign: TextAlign.center,
                    style: context.tt.bodyLarge?.copyWith(color: context.muted),
                  ),
                  if (reportId != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: context.cs.surface,
                        border: Border.all(color: context.border),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        'Report ID: $reportId',
                        style: context.tt.titleSmall,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const InfoBanner(
                    AppConstants.medicalDisclaimer,
                    icon: Icons.health_and_safety_outlined,
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: 'View my history',
                    onPressed: () {
                      context.go(Routes.home);
                      context.push(Routes.history);
                    },
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: 'Back to home',
                    onPressed: () => context.go(Routes.home),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
