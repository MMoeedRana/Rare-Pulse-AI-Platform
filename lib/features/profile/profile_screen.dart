import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../authentication/auth_provider.dart';
import '../health_map/area_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    final area = ref.watch(selectedAreaProvider).value?.area;
    if (user == null) return const SizedBox.shrink();

    Widget row(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: context.tt.bodyMedium)),
          Flexible(
            child: Text(
              value,
              style: context.tt.titleSmall,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return AppPage(
      title: 'Profile',
      showBack: false,
      actions: [
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => context.push(Routes.settings),
        ),
      ],
      children: [
        Center(
          child: Column(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundColor: context.cs.primary,
                    child: Text(
                      user.initials,
                      style: context.tt.headlineMedium?.copyWith(
                        color: context.cs.onPrimary,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: context.cs.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.border),
                      ),
                      child: Icon(
                        Icons.photo_camera_outlined,
                        size: 16,
                        color: context.muted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(user.name, style: context.tt.titleLarge),
              Text(
                user.email,
                style: context.tt.bodyMedium?.copyWith(color: context.muted),
              ),
              if (user.isDemo) ...[
                const SizedBox(height: 8),
                const SampleTag(label: 'Demo account'),
              ],
            ],
          ),
        ),
        const SectionHeader('Account information'),
        AppCard(
          child: Column(
            children: [
              row(Icons.person_outline_rounded, 'Name', user.name),
              const Divider(),
              row(Icons.mail_outline_rounded, 'Email', user.email),
              const Divider(),
              row(
                Icons.phone_outlined,
                'Phone',
                user.phone.isEmpty ? 'Not set' : user.phone,
              ),
              const Divider(),
              row(
                Icons.location_on_outlined,
                'My area',
                area == null ? '–' : '${area.name}, ${area.city}',
              ),
              const Divider(),
              row(
                Icons.calendar_today_outlined,
                'Member since',
                Fmt.date(user.createdAt),
              ),
              const Divider(),
              row(
                Icons.verified_user_outlined,
                'Account type',
                user.isDemo ? 'Demo (local)' : 'Verified',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (user.isDemo)
          const InfoBanner(
            AppConstants.demoAccountNotice,
            icon: Icons.science_outlined,
          ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Edit profile',
          icon: Icons.edit_outlined,
          onPressed: () => context.push(Routes.editProfile),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'My report history',
          icon: Icons.history_rounded,
          onPressed: () => context.push(Routes.history),
        ),
        const SizedBox(height: 10),
        SecondaryButton(
          label: 'Settings',
          icon: Icons.settings_outlined,
          onPressed: () => context.push(Routes.settings),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: context.cs.error,
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log out'),
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Log out?',
              message: 'You will need to log in again to access your reports.',
              confirmLabel: 'Log out',
              destructive: true,
            );
            if (ok) await ref.read(authProvider.notifier).logout();
          },
        ),
      ],
    );
  }
}
