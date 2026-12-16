enum AwarenessCategory {
  hygiene('Hygiene'),
  fever('Fever'),
  respiratory('Respiratory'),
  hydration('Hydration'),
  seasonal('Seasonal'),
  infection('Infection prevention'),
  medicalCare('When to seek care');

  const AwarenessCategory(this.label);
  final String label;
}

class AwarenessArticle {
  const AwarenessArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.paragraphs,
    required this.keyPoints,
    required this.readMinutes,
  });

  final String id;
  final String title;
  final String summary;
  final AwarenessCategory category;
  final List<String> paragraphs;
  final List<String> keyPoints;
  final int readMinutes;
}
