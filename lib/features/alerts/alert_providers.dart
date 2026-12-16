import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/health_alert.dart';
import '../../data/repositories/repository_providers.dart';

class AlertsController extends AsyncNotifier<List<HealthAlert>> {
  @override
  Future<List<HealthAlert>> build() =>
      ref.watch(alertRepositoryProvider).listAlerts();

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
