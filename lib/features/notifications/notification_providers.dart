import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_user.dart';

class NotificationPrefsController extends Notifier<NotificationPreference> {
  @override
  NotificationPreference build() => const NotificationPreference();
  void update(NotificationPreference Function(NotificationPreference) f) =>
      state = f(state);
}

final notificationPrefsProvider =
    NotifierProvider<NotificationPrefsController, NotificationPreference>(
      NotificationPrefsController.new,
    );
