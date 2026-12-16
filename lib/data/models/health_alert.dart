import 'risk_assessment.dart';

class HealthAlert {
  const HealthAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.areaId,
    required this.level,
    required this.createdAt,
    required this.recommendations,
    this.isRead = false,
    this.isSample = true,
  });

  final String id;
  final String title;
  final String message;
  final String areaId;
  final RiskLevel level;
  final DateTime createdAt;
  final List<String> recommendations;
  final bool isRead;
  final bool isSample;

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'message': message,
    'areaId': areaId,
    'level': level.name,
    'createdAt': createdAt.toIso8601String(),
    'recommendations': recommendations,
    'isRead': isRead,
    'isSample': isSample,
  };

  factory HealthAlert.fromMap(Map<dynamic, dynamic> m) => HealthAlert(
    id: m['id'] as String,
    title: m['title'] as String,
    message: m['message'] as String,
    areaId: m['areaId'] as String,
    level: RiskLevel.values.byName(m['level'] as String),
    createdAt: DateTime.parse(m['createdAt'] as String),
    recommendations: [
      for (final r in m['recommendations'] as List) r as String,
    ],
    isRead: (m['isRead'] as bool?) ?? false,
    isSample: (m['isSample'] as bool?) ?? true,
  );

  HealthAlert copyWith({bool? isRead}) => HealthAlert(
    id: id,
    title: title,
    message: message,
    areaId: areaId,
    level: level,
    createdAt: createdAt,
    recommendations: recommendations,
    isRead: isRead ?? this.isRead,
    isSample: isSample,
  );
}
