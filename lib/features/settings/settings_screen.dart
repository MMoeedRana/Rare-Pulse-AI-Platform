import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/services/location_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/repositories/repository_providers.dart';
import 'settings_provider.dart';
import '../../core/constants/app_constants.dart';

final _locationStatusProvider = FutureProvider.autoDispose<LocationStatus>(
  (ref) => ref.watch(locationServiceProvider).status(),
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  String _themeLabel(ThemeMode m) => switch (m) {
    ThemeMode.system => 'System default',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  Future<void> _pickTheme(BuildContext context, WidgetRef ref) async {
    final current = ref.read(settingsProvider).themeMode;
    final picked = await showModalBottomSheet<ThemeMode>(
      context: context,
      builder: (ctx) => SafeArea(
        child: RadioGroup<ThemeMode>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(ctx, v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Theme',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
              for (final m in ThemeMode.values)
                RadioListTile<ThemeMode>(value: m, title: Text(_themeLabel(m))),
            ],
          ),
        ),
      ),
    );
    if (picked != null) {
      await ref.read(settingsProvider.notifier).setTheme(picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(settingsProvider.select((s) => s.themeMode));
    final loc = ref.watch(_locationStatusProvider);

    Widget item(IconData icon, String title, String? sub, VoidCallback onTap) =>
        ListTile(
          leading: IconBadge(icon, size: 38),
          title: Text(title, style: context.tt.titleSmall),
          subtitle: sub == null ? null : Text(sub, style: context.tt.bodySmall),
          trailing: Icon(Icons.chevron_right_rounded, color: context.muted),
          onTap: onTap,
        );

    return AppPage(
      title: 'Settings',
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              item(
                Icons.notifications_outlined,
                'Notification settings',
                'Alert types and delivery',
                () => context.push(Routes.notificationPrefs),
              ),
              const Divider(),
              item(
                Icons.my_location_rounded,
                'Location permission',
                loc.value?.label ?? 'Checking…',
                () async {
                  final svc = ref.read(locationServiceProvider);
                  final s = await svc.status();
                  if (s == LocationStatus.deniedForever ||
                      s == LocationStatus.serviceDisabled) {
                    await svc.openSettings();
                  } else {
                    await svc.request();
                  }
                  ref.invalidate(_locationStatusProvider);
                },
              ),
              const Divider(),
              item(
                Icons.palette_outlined,
                'Theme',
                _themeLabel(mode),
                () => _pickTheme(context, ref),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              item(
                Icons.privacy_tip_outlined,
                'Privacy information',
                null,
                () => context.push(Routes.privacy),
              ),
              const Divider(),
              item(
                Icons.storage_outlined,
                'Data management',
                null,
                () => context.push(Routes.data),
              ),
              const Divider(),
              item(
                Icons.help_outline_rounded,
                'Help & support',
                null,
                () => context.push(Routes.help),
              ),
              const Divider(),
              item(
                Icons.info_outline_rounded,
                'About Rare Pulse AI',
                null,
                () => context.push(Routes.about),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
