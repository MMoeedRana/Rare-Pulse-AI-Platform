import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/location_service.dart';
import 'memory_repositories.dart';
import 'repositories.dart';

/// Swap these implementations to move from local/demo data to REST APIs.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => DemoAuthRepository(),
);
final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => MemoryReportRepository(),
);
final areaRepositoryProvider = Provider<AreaRepository>(
  (ref) => MemoryAreaRepository(),
);
final alertRepositoryProvider = Provider<AlertRepository>(
  (ref) => MemoryAlertRepository(),
);
final awarenessRepositoryProvider = Provider<AwarenessRepository>(
  (ref) => MemoryAwarenessRepository(),
);
final locationServiceProvider = Provider<LocationService>(
  (ref) => GeolocatorLocationService(),
);
