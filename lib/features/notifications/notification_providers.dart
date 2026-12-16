import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/firebase_services.dart';
import '../../data/models/app_user.dart';
import '../../data/repositories/repository_providers.dart';

const _prefsKey = 'notification_prefs';

/// Notification preferences, persisted in the local database.
class NotificationPrefsController extends Notifier<NotificationPreference> {
  @override
  NotificationPreference build() {
    final raw = ref.read(localDbProvider).prefs.get(_prefsKey);
    if (raw is Map) {
      try {
        return NotificationPreference.fromMap(raw);
      } catch (_) {}
    }
    return const NotificationPreference();
  }

  void update(NotificationPreference Function(NotificationPreference) f) {
    state = f(state);
    ref.read(localDbProvider).prefs.put(_prefsKey, state.toMap());
  }
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsController, NotificationPreference>(
      NotificationPrefsController.new,
    );

/// FCM readiness. `notConfigured` unless Firebase is configured; even when
/// `ready`, remote delivery needs a server that sends messages.
final pushStatusProvider = FutureProvider<PushStatus>((ref) async {
  if (!ref.watch(firebaseAvailableProvider)) return PushStatus.notConfigured;
  return PushMessagingService().init();
});
