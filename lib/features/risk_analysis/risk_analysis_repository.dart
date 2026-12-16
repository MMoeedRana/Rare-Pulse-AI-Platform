import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/sample_data.dart';
import '../../data/repositories/repository_providers.dart';
import '../../data/repositories/repositories.dart';
import 'prediction_api_client.dart';
import 'risk_analysis_service.dart';

abstract class RiskAnalysisRepository {
  Future<AnalysisResult> analyze();
}

/// Aggregates anonymous local reports per area and runs the analysis service.
class DefaultRiskAnalysisRepository implements RiskAnalysisRepository {
  DefaultRiskAnalysisRepository(
    this._service,
    this._reports, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final RiskAnalysisService _service;
  final ReportRepository _reports;
  final DateTime Function() _clock;

  @override
  Future<AnalysisResult> analyze() async => _service.analyze(
    areas: SampleData.areas,
    reports: await _reports.allReports(),
    now: _clock(),
  );
}

/// Null unless `--dart-define=API_BASE_URL=...` is supplied.
final predictionApiClientProvider = Provider<PredictionApiClient?>((ref) {
  if (mlApiBaseUrl.isEmpty) return null;
  return PredictionApiClient();
});

final riskAnalysisServiceProvider = Provider<RiskAnalysisService>(
  (ref) => RiskAnalysisService(client: ref.watch(predictionApiClientProvider)),
);

final riskAnalysisRepositoryProvider = Provider<RiskAnalysisRepository>(
  (ref) => DefaultRiskAnalysisRepository(
    ref.watch(riskAnalysisServiceProvider),
    ref.watch(reportRepositoryProvider),
  ),
);
