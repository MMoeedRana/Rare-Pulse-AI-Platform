import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/location_service.dart';
import '../../core/services/notification_service.dart';
import '../local/local_db.dart';
import 'firebase_auth_repository.dart';
import 'hive_repositories.dart';
import 'repositories.dart';

/// Overridden in bootstrap (and in tests) with the opened database.
final localDbProvider = Provider<LocalDb>(
  (ref) => throw UnimplementedError('LocalDb not opened'),
);

/// True only when Firebase initialised with real platform configuration.
final firebaseAvailableProvider = Provider<bool>((ref) => false);

/// Swap these implementations to move from local data to REST APIs.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final db = ref.watch(localDbProvider);
  return ref.watch(firebaseAvailableProvider)
      ? FirebaseAuthRepository(db)
      : HiveAuthRepository(db);
});
final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => HiveReportRepository(ref.watch(localDbProvider)),
);
final alertRepositoryProvider = Provider<AlertRepository>(
  (ref) => HiveAlertRepository(ref.watch(localDbProvider)),
);
final awarenessRepositoryProvider = Provider<AwarenessRepository>(
  (ref) => StaticAwarenessRepository(),
);
final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NoopNotificationService(),
);

/// True when accounts are local demo accounts.
final isDemoAuthProvider = Provider<bool>(
  (ref) => ref.watch(authRepositoryProvider).isDemo,
);
