import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/services/firebase_services.dart';
import '../../core/widgets/app_buttons.dart';
import '../../data/repositories/repository_providers.dart';
import 'notification_providers.dart';

class NotificationPreferencesScreen extends ConsumerWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(notificationPrefsProvider);
    final ctrl = ref.read(notificationPrefsProvider.notifier);
    final push = ref.watch(pushStatusProvider);

    Widget tile(
      String title,
      String sub,
      bool value,
      ValueChanged<bool>? onChanged,
    ) => SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title, style: context.tt.titleSmall),
      subtitle: Text(sub, style: context.tt.bodySmall),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      activeThumbColor: Colors.white,
    );

    return AppPage(
      title: 'Notification preferences',
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              tile(
                'Health alerts',
                'Receive alerts about unusual reporting activity',
                p.alertsEnabled,
                (v) => ctrl.update((s) => s.copyWith(alertsEnabled: v)),
              ),
            ],
          ),
        ),
        const SectionHeader('Risk levels'),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              tile(
                'High risk',
                'Strong increase above baseline',
                p.high,
                p.alertsEnabled
                    ? (v) => ctrl.update((s) => s.copyWith(high: v))
                    : null,
              ),
              const Divider(),
              tile(
                'Medium risk',
                'Moderate increase above baseline',
                p.medium,
                p.alertsEnabled
                    ? (v) => ctrl.update((s) => s.copyWith(medium: v))
                    : null,
              ),
              const Divider(),
              tile(
                'Low risk',
                'Routine updates and return to baseline',
                p.low,
                p.alertsEnabled
                    ? (v) => ctrl.update((s) => s.copyWith(low: v))
                    : null,
              ),
            ],
          ),
        ),
        const SectionHeader('Delivery'),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              tile(
                'My area only',
                'Only alerts for your selected area',
                p.myAreaOnly,
                p.alertsEnabled
                    ? (v) => ctrl.update((s) => s.copyWith(myAreaOnly: v))
                    : null,
              ),
              const Divider(),
              tile(
                'Daily summary',
                'One summary per day instead of each alert',
                p.dailySummary,
                p.alertsEnabled
                    ? (v) => ctrl.update((s) => s.copyWith(dailySummary: v))
                    : null,
              ),
            ],
          ),
        ),
        const SectionHeader('Phone notifications'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Local alerts appear on this device when new unusual activity is detected.',
                style: context.tt.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              SecondaryButton(
                label: 'Allow notifications',
                icon: Icons.notifications_active_outlined,
                onPressed: () async {
                  final ok = await ref
                      .read(notificationServiceProvider)
                      .requestPermission();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          ok ? 'Notifications allowed' : 'Notifications are not allowed. You can enable them in system settings.',
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        InfoBanner(switch (push.value) {
          PushStatus.ready => 'Firebase is configured and this device can register for push. Remote push only works once a server sends messages.',
          PushStatus.denied => 'Push permission was denied for this device.',
          _ => 'Remote push (Firebase Cloud Messaging) is not configured. Only on-device alerts are active.',
        }, icon: Icons.cloud_outlined),
      ],
    );
  }
}
