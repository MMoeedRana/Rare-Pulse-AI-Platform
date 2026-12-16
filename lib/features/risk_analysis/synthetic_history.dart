import 'dart:math';

import '../../data/models/symptom.dart';

/// Deterministic synthetic report history for one area: 21 baseline days
/// followed by the 7 most recent days (oldest -> newest). Not real data.
class AreaHistory {
  const AreaHistory({
    required this.areaId,
    required this.daily,
    required this.symptomWeights,
    required this.combination,
  });

  final String areaId;
  final List<int> daily;

  /// Share of reports mentioning each symptom.
  final Map<SymptomType, double> symptomWeights;
  final List<SymptomType> combination;

  static const baselineDays = 21;
  static const windowDays = 7;
}

class SyntheticHistory {
  SyntheticHistory._();

  static const _baselineMean = <String, double>{
    'johar-town': 15.4,
    'iqbal-town': 20.5,
    'model-town': 12.3,
    'dha': 9.6,
    'township': 15.6,
  };
  static const _recent = <String, List<int>>{
    'johar-town': [14, 17, 22, 27, 33, 39, 46],
    'iqbal-town': [20, 22, 24, 27, 29, 32, 34],
    'model-town': [12, 11, 13, 12, 14, 12, 13],
    'dha': [9, 10, 8, 9, 10, 9, 11],
    'township': [16, 18, 19, 21, 22, 25, 26],
  };
  // fever, cough, headache, weakness, fatigue, bodyPain, soreThroat, nausea, other
  static const _weights = <String, List<double>>{
    'johar-town': [.46, .38, .22, .17, .32, .20, .14, .06, .04],
    'iqbal-town': [.30, .34, .26, .18, .22, .17, .20, .08, .05],
    'model-town': [.18, .22, .28, .12, .20, .16, .15, .09, .06],
    'dha': [.16, .19, .25, .10, .18, .14, .17, .08, .07],
    'township': [.28, .30, .21, .16, .26, .19, .18, .10, .05],
  };
  static const _combos = <String, List<SymptomType>>{
    'johar-town': [SymptomType.fever, SymptomType.cough, SymptomType.fatigue],
    'iqbal-town': [SymptomType.cough, SymptomType.soreThroat],
    'model-town': [SymptomType.headache, SymptomType.fatigue],
    'dha': [SymptomType.headache, SymptomType.soreThroat],
    'township': [SymptomType.fever, SymptomType.cough],
  };

  /// Same input always gives the same output.
  static AreaHistory forArea(String areaId) {
    final mean = _baselineMean[areaId] ?? 10;
    final seed = areaId.codeUnits.fold(0, (a, b) => a + b);
    final baseline = [
      for (var i = 0; i < AreaHistory.baselineDays; i++)
        max(0, (mean + _noise(seed, i) * 2.5).round()),
    ];
    final recent =
        _recent[areaId] ?? List.filled(AreaHistory.windowDays, mean.round());
    final w = _weights[areaId] ?? List.filled(SymptomType.values.length, 0.1);
    return AreaHistory(
      areaId: areaId,
      daily: [...baseline, ...recent],
      symptomWeights: {
        for (final (i, s) in SymptomType.values.indexed) s: w[i],
      },
      combination: _combos[areaId] ?? const [SymptomType.fever],
    );
  }

  /// Pseudo-random value in [-1, 1], deterministic for (seed, i).
  static double _noise(int seed, int i) {
    final x = sin(seed * 12.9898 + i * 78.233) * 43758.5453;
    return (x - x.floorToDouble()) * 2 - 1;
  }
}
