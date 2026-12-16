import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../data/models/symptom.dart';
import '../../data/models/symptom_report.dart';
import '../../data/repositories/repository_providers.dart';
import '../authentication/auth_provider.dart';

/// The signed-in user's reports (newest first). Updates dashboard + history.
class ReportsController extends AsyncNotifier<List<SymptomReport>> {
  @override
  Future<List<SymptomReport>> build() async {
    final user = ref.watch(authProvider);
    if (user == null) return [];
    return ref.watch(reportRepositoryProvider).listReports(user.id);
  }

  Future<SymptomReport> submit(ReportDraft draft) async {
    final user = ref.read(authProvider);
    if (user == null) throw const AppException('Please log in first.');
    final report = await ref
        .read(reportRepositoryProvider)
        .submit(user.id, draft);
    state = AsyncData(
      await ref.read(reportRepositoryProvider).listReports(user.id),
    );
    return report;
  }

  Future<void> clear() async {
    final user = ref.read(authProvider);
    if (user == null) return;
    await ref.read(reportRepositoryProvider).clear(user.id);
    state = const AsyncData([]);
  }
}

final reportsProvider =
    AsyncNotifierProvider<ReportsController, List<SymptomReport>>(
      ReportsController.new,
    );

class ReportDraftController extends Notifier<ReportDraft> {
  @override
  ReportDraft build() => ReportDraft(areaId: ref.read(authProvider)?.areaId);

  void toggleSymptom(SymptomType s) {
    final set = {...state.symptoms};
    set.contains(s) ? set.remove(s) : set.add(s);
    state = state.copyWith(symptoms: set);
  }

  void setSeverity(Severity s) => state = state.copyWith(severity: s);
  void setDuration(SymptomDuration d) => state = state.copyWith(duration: d);
  void setArea(String id) => state = state.copyWith(areaId: id);
  void setDescription(String t) => state = state.copyWith(description: t);
  void reset() => state = ReportDraft(areaId: ref.read(authProvider)?.areaId);
}

final reportDraftProvider =
    NotifierProvider<ReportDraftController, ReportDraft>(
      ReportDraftController.new,
    );
