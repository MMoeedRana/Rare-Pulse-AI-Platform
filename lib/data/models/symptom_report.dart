import 'symptom.dart';

class SymptomReport {
  const SymptomReport({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.symptoms,
    required this.severity,
    required this.duration,
    required this.areaId,
    this.description = '',
    this.isSample = false,
  });

  final String id;
  final String userId;
  final DateTime createdAt;
  final List<SymptomType> symptoms;
  final Severity severity;
  final SymptomDuration duration;
  final String areaId;
  final String description;

  /// True for synthetic demo records.
  final bool isSample;

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'createdAt': createdAt.toIso8601String(),
    'symptoms': symptoms.map((s) => s.name).toList(),
    'severity': severity.name,
    'duration': duration.name,
    'areaId': areaId,
    'description': description,
    'isSample': isSample,
  };

  /// Throws if the record is malformed (callers skip corrupt records).
  factory SymptomReport.fromMap(Map<dynamic, dynamic> m) => SymptomReport(
    id: m['id'] as String,
    userId: m['userId'] as String,
    createdAt: DateTime.parse(m['createdAt'] as String),
    symptoms: [
      for (final n in m['symptoms'] as List)
        SymptomType.values.byName(n as String),
    ],
    severity: Severity.values.byName(m['severity'] as String),
    duration: SymptomDuration.values.byName(m['duration'] as String),
    areaId: m['areaId'] as String,
    description: (m['description'] as String?) ?? '',
    isSample: (m['isSample'] as bool?) ?? false,
  );

  /// Used to detect accidental duplicate submissions.
  String get signature =>
      '$areaId|${severity.name}|${duration.name}|'
      '${(symptoms.map((s) => s.name).toList()..sort()).join(',')}|$description';
}

/// In-progress report form state.
class ReportDraft {
  const ReportDraft({
    this.symptoms = const {},
    this.severity,
    this.duration,
    this.areaId,
    this.description = '',
  });

  final Set<SymptomType> symptoms;
  final Severity? severity;
  final SymptomDuration? duration;
  final String? areaId;
  final String description;

  bool get isComplete =>
      symptoms.isNotEmpty &&
      severity != null &&
      duration != null &&
      areaId != null;

  ReportDraft copyWith({
    Set<SymptomType>? symptoms,
    Severity? severity,
    SymptomDuration? duration,
    String? areaId,
    String? description,
  }) => ReportDraft(
    symptoms: symptoms ?? this.symptoms,
    severity: severity ?? this.severity,
    duration: duration ?? this.duration,
    areaId: areaId ?? this.areaId,
    description: description ?? this.description,
  );
}
