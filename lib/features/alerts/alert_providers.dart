import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/health_alert.dart';
import '../../data/models/risk_assessment.dart';
import '../../data/repositories/repository_providers.dart';
import '../authentication/auth_provider.dart';
import '../health_map/area_providers.dart';
import '../notifications/notification_providers.dart';
import 'alert_generator.dart';

class AlertsController extends AsyncNotifier<List<HealthAlert>> {
  @override
  Future<List<HealthAlert>> build() async {
    final repo = ref.watch(alertRepositoryProvider);
    var list = await repo.listAlerts();
    try {
      final risks = await ref.watch(areaRisksProvider.future);
      final fresh = const AlertGenerator().generate(
        risks: risks,
        existing: list,
        now: DateTime.now(),
      );
      if (fresh.isNotEmpty) {
        for (final a in fresh) {
          await repo.add(a);
        }
        list = await repo.listAlerts();
        await _notify(fresh, risks);
      }
    } catch (_) {
      // Analysis problems must not hide existing alerts.
    }
    return list;
  }

  Future<void> _notify(List<HealthAlert> fresh, List<AreaRisk> risks) async {
    final prefs = ref.read(notificationPrefsProvider);
    if (!prefs.alertsEnabled) return;
    final myArea = ref.read(authProvider)?.areaId;
    final service = ref.read(notificationServiceProvider);
    for (final a in fresh) {
      final allowed = switch (a.level) {
        RiskLevel.high => prefs.high,
        RiskLevel.medium => prefs.medium,
        RiskLevel.low => prefs.low,
      };
      if (!allowed || (prefs.myAreaOnly && a.areaId != myArea)) continue;
      await service.show(
        id: a.id.hashCode & 0x7fffffff,
        title: a.title,
        body: a.message,
      );
    }
  }

  Future<void> markRead(String id, {bool read = true}) async {
    await ref.read(alertRepositoryProvider).markRead(id, read: read);
    state = AsyncData(await ref.read(alertRepositoryProvider).listAlerts());
  }

  Future<void> markAllRead() async {
    await ref.read(alertRepositoryProvider).markAllRead();
    state = AsyncData(await ref.read(alertRepositoryProvider).listAlerts());
  }
}

final alertsProvider =
    AsyncNotifierProvider<AlertsController, List<HealthAlert>>(
      AlertsController.new,
    );

final unreadAlertCountProvider = Provider<int>(
  (ref) => ref.watch(alertsProvider).value?.where((a) => !a.isRead).length ?? 0,
);
