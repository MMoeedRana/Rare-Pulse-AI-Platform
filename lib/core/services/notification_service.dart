import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Local (on-device) notifications. Remote push is separate and not active
/// unless Firebase is configured.
abstract class NotificationService {
  /// Asks the OS for permission; returns whether notifications are allowed.
  Future<bool> requestPermission();
  Future<void> show({
    required int id,
    required String title,
    required String body,
  });
}

class NoopNotificationService implements NotificationService {
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {}
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService._(this._plugin);
  final FlutterLocalNotificationsPlugin _plugin;

  /// Returns null when the plugin cannot initialise (app still works).
  static Future<LocalNotificationService?> init() async {
    try {
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      return LocalNotificationService._(plugin);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        return await android.requestNotificationsPermission() ?? false;
      }
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'health_alerts',
            'Health alerts',
            channelDescription:
                'Alerts about unusual symptom reporting activity',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (_) {
      // Notification failures must never break the app.
    }
  }
}
