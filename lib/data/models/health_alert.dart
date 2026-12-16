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
