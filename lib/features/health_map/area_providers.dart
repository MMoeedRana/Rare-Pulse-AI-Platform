import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/geo_area.dart';
import '../../data/models/risk_assessment.dart';
import '../../data/repositories/repository_providers.dart';
import '../authentication/auth_provider.dart';

/// Single source of area + risk data for dashboard, map, details and analysis.
final areaRisksProvider = FutureProvider<List<AreaRisk>>(
  (ref) => ref.watch(areaRepositoryProvider).areaRisks(),
);

final areaRiskProvider = Provider.family<AsyncValue<AreaRisk?>, String>((
  ref,
  id,
) {
  return ref
      .watch(areaRisksProvider)
      .whenData((list) => list.where((a) => a.area.id == id).firstOrNull);
});

/// The signed-in user's preferred area.
final selectedAreaProvider = Provider<AsyncValue<AreaRisk?>>((ref) {
  final id = ref.watch(authProvider)?.areaId;
  return ref
      .watch(areaRisksProvider)
      .whenData(
        (list) =>
            list.where((a) => a.area.id == id).firstOrNull ?? list.firstOrNull,
      );
});

/// Area currently highlighted on the map.
class MapSelection extends Notifier<String?> {
  @override
  String? build() => null;
  void select(String? id) => state = id;
}

final mapSelectionProvider = NotifierProvider<MapSelection, String?>(
  MapSelection.new,
);

GeoArea? areaOf(List<AreaRisk> list, String id) =>
    list.where((a) => a.area.id == id).firstOrNull?.area;
