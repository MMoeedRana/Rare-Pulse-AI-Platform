import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/services/firebase_services.dart';
import '../core/services/notification_service.dart';
import '../data/local/local_db.dart';
import '../data/repositories/repository_providers.dart';
import '../features/settings/settings_provider.dart';
import 'app.dart';

/// Initialises services and starts the app.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final db = await LocalDb.open();
  final firebase = await initFirebase();
  final notifications = await LocalNotificationService.init();
  runApp(
    ProviderScope(
      overrides: [
        sharedPrefsProvider.overrideWithValue(prefs),
        localDbProvider.overrideWithValue(db),
        firebaseAvailableProvider.overrideWithValue(firebase),
        if (notifications != null)
          notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: const RarePulseApp(),
    ),
  );
}
