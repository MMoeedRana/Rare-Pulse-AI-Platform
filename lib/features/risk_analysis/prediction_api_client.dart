import 'package:dio/dio.dart';

/// Base URL comes from the environment, e.g.
/// `flutter run --dart-define=API_BASE_URL=https://ml.example.com`.
/// No secrets are stored in source code.
const mlApiBaseUrl = String.fromEnvironment('API_BASE_URL');

// ---- Typed requests / responses (contract for a Python/scikit-learn API) ----

class AreaRiskRequest {
  const AreaRiskRequest({
    required this.areaId,
    required this.dailyCounts,
    required this.symptomCounts,
  });
  final String areaId;

  /// Oldest -> newest daily report counts (baseline + current window).
  final List<int> dailyCounts;
  final Map<String, int> symptomCounts;

  Map<String, dynamic> toJson() => {
    'area_id': areaId,
    'daily_counts': dailyCounts,
    'symptom_counts': symptomCounts,
  };
}

class AreaRiskResponse {
  const AreaRiskResponse({
    required this.riskLevel,
    required this.anomalyScore,
    required this.forecast,
    required this.reasons,
    required this.modelVersion,
  });
  final String riskLevel; // low | medium | high
  final double anomalyScore;
  final List<int> forecast;
  final List<String> reasons;
  final String modelVersion;

  /// Throws [FormatException] on malformed payloads (never invents values).
  factory AreaRiskResponse.fromJson(Map<String, dynamic> j) {
    final level = j['risk_level'];
    if (level is! String || !const ['low', 'medium', 'high'].contains(level)) {
      throw const FormatException('Invalid risk_level');
    }
    final score = j['anomaly_score'];
    final version = j['model_version'];
    if (score is! num || version is! String) {
      throw const FormatException('Invalid response');
    }
    return AreaRiskResponse(
      riskLevel: level,
      anomalyScore: score.toDouble(),
      forecast: [
        for (final v in (j['forecast'] as List? ?? const []))
          (v as num).round(),
      ],
      reasons: [
        for (final v in (j['reasons'] as List? ?? const [])) v as String,
      ],
      modelVersion: version,
    );
  }
}

class SymptomPatternRequest {
  const SymptomPatternRequest({
    required this.areaId,
    required this.symptomCounts,
  });
  final String areaId;
  final Map<String, int> symptomCounts;
  Map<String, dynamic> toJson() => {
    'area_id': areaId,
    'symptom_counts': symptomCounts,
  };
}

class SymptomPatternResponse {
  const SymptomPatternResponse({
    required this.topCombination,
    required this.modelVersion,
  });
  final List<String> topCombination;
  final String modelVersion;
  factory SymptomPatternResponse.fromJson(Map<String, dynamic> j) =>
      SymptomPatternResponse(
        topCombination: [
          for (final v in j['top_combination'] as List) v as String,
        ],
        modelVersion: j['model_version'] as String,
      );
}

class AnomalyRequest {
  const AnomalyRequest({required this.areaId, required this.dailyCounts});
  final String areaId;
  final List<int> dailyCounts;
  Map<String, dynamic> toJson() => {
    'area_id': areaId,
    'daily_counts': dailyCounts,
  };
}

class AnomalyResponse {
  const AnomalyResponse({required this.isAnomaly, required this.score});
  final bool isAnomaly;
  final double score;
  factory AnomalyResponse.fromJson(Map<String, dynamic> j) => AnomalyResponse(
    isAnomaly: j['is_anomaly'] as bool,
    score: (j['score'] as num).toDouble(),
  );
}

class TrendRequest {
  const TrendRequest({
    required this.areaId,
    required this.dailyCounts,
    this.horizonDays = 3,
  });
  final String areaId;
  final List<int> dailyCounts;
  final int horizonDays;
  Map<String, dynamic> toJson() => {
    'area_id': areaId,
    'daily_counts': dailyCounts,
    'horizon_days': horizonDays,
  };
}

class TrendResponse {
  const TrendResponse({required this.forecast});
  final List<int> forecast;
  factory TrendResponse.fromJson(Map<String, dynamic> j) => TrendResponse(
    forecast: [for (final v in j['forecast'] as List) (v as num).round()],
  );
}

/// Dio client for the future ML backend. Every call throws on failure;
/// callers must fall back to demo mode and must never fabricate a success.
class PredictionApiClient {
  PredictionApiClient({Dio? dio, String baseUrl = mlApiBaseUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 8),
              headers: {'Accept': 'application/json'},
            ),
          );

  final Dio _dio;

  bool get isConfigured => _dio.options.baseUrl.isNotEmpty;

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final res = await _dio.post<dynamic>(path, data: body);
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Unexpected response');
    }
    return data;
  }

  Future<AreaRiskResponse> predictAreaRisk(AreaRiskRequest r) async =>
      AreaRiskResponse.fromJson(
        await _post('/api/v1/predict/area-risk', r.toJson()),
      );

  Future<SymptomPatternResponse> predictSymptomPattern(
    SymptomPatternRequest r,
  ) async => SymptomPatternResponse.fromJson(
    await _post('/api/v1/predict/symptom-pattern', r.toJson()),
  );

  Future<AnomalyResponse> detectAnomaly(AnomalyRequest r) async =>
      AnomalyResponse.fromJson(
        await _post('/api/v1/predict/anomaly', r.toJson()),
      );

  Future<TrendResponse> forecastTrend(TrendRequest r) async =>
      TrendResponse.fromJson(
        await _post('/api/v1/predict/forecast', r.toJson()),
      );
}
