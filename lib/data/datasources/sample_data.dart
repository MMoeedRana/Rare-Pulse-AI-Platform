import '../models/app_user.dart';
import '../models/awareness_article.dart';
import '../models/geo_area.dart';
import '../models/health_alert.dart';
import '../models/risk_assessment.dart';
import '../models/symptom.dart';
import '../models/symptom_report.dart';

/// Synthetic sample data (Lahore). Not real community reports.
class SampleData {
  SampleData._();

  static const demoEmail = 'demo@rarepulse.app';
  static const demoPassword = 'Demo1234';
  static const demoUserId = 'demo-user';
  static const defaultAreaId = 'johar-town';

  static const areas = <GeoArea>[
    GeoArea(
      id: 'johar-town',
      name: 'Johar Town',
      city: 'Lahore',
      lat: 31.4697,
      lng: 74.2728,
    ),
    GeoArea(
      id: 'iqbal-town',
      name: 'Iqbal Town',
      city: 'Lahore',
      lat: 31.5110,
      lng: 74.2890,
    ),
    GeoArea(
      id: 'model-town',
      name: 'Model Town',
      city: 'Lahore',
      lat: 31.4833,
      lng: 74.3231,
    ),
    GeoArea(id: 'dha', name: 'DHA', city: 'Lahore', lat: 31.4686, lng: 74.4087),
    GeoArea(
      id: 'township',
      name: 'Township',
      city: 'Lahore',
      lat: 31.4382,
      lng: 74.3039,
    ),
  ];

  static AppUser demoUser() => AppUser(
    id: demoUserId,
    name: 'Ayesha Khan',
    email: demoEmail,
    areaId: defaultAreaId,
    phone: '',
    createdAt: DateTime.now().subtract(const Duration(days: 45)),
  );

  static List<SymptomReport> demoReports() {
    final now = DateTime.now();
    SymptomReport r(
      String id,
      int daysAgo,
      List<SymptomType> s,
      Severity sev,
      SymptomDuration d,
      String area, [
      String note = '',
    ]) => SymptomReport(
      id: id,
      userId: demoUserId,
      createdAt: now.subtract(Duration(days: daysAgo, hours: 2)),
      symptoms: s,
      severity: sev,
      duration: d,
      areaId: area,
      description: note,
      isSample: true,
    );
    return [
      r(
        'RP-DEMO01',
        2,
        [SymptomType.fever, SymptomType.cough, SymptomType.fatigue],
        Severity.moderate,
        SymptomDuration.oneToTwoDays,
        'johar-town',
        'Started after a long commute.',
      ),
      r(
        'RP-DEMO02',
        9,
        [SymptomType.headache, SymptomType.weakness],
        Severity.mild,
        SymptomDuration.today,
        'johar-town',
      ),
      r(
        'RP-DEMO03',
        21,
        [SymptomType.soreThroat, SymptomType.cough],
        Severity.mild,
        SymptomDuration.threeToFiveDays,
        'iqbal-town',
        'Throat irritation, no fever.',
      ),
    ];
  }

  static List<HealthAlert> alerts() {
    final now = DateTime.now();
    HealthAlert a(
      String id,
      String title,
      String msg,
      String area,
      RiskLevel level,
      Duration ago, {
      bool read = false,
    }) => HealthAlert(
      id: id,
      title: title,
      message: msg,
      areaId: area,
      level: level,
      createdAt: now.subtract(ago),
      isRead: read,
      recommendations: recommendationsFor(level),
    );
    return [
      a(
        'al-1',
        'Unusual rise in fever and cough reports',
        'Sample reports in Johar Town are about 83% above the usual baseline, led by fever, cough and fatigue.',
        'johar-town',
        RiskLevel.high,
        const Duration(hours: 5),
      ),
      a(
        'al-2',
        'Reporting above baseline',
        'Iqbal Town shows a moderate increase in cough and sore throat reports over the last week.',
        'iqbal-town',
        RiskLevel.medium,
        const Duration(days: 1, hours: 3),
      ),
      a(
        'al-3',
        'Gradual increase in fever reports',
        'Township reports are 35% above baseline. Watch for further changes.',
        'township',
        RiskLevel.medium,
        const Duration(days: 2, hours: 8),
      ),
      a(
        'al-4',
        'Reporting back near baseline',
        'Model Town activity is close to its usual level.',
        'model-town',
        RiskLevel.low,
        const Duration(days: 4),
        read: true,
      ),
      a(
        'al-5',
        'Routine weekly summary',
        'DHA reporting remained steady with no unusual patterns.',
        'dha',
        RiskLevel.low,
        const Duration(days: 9),
        read: true,
      ),
      a(
        'al-6',
        'Moderate increase in headache reports',
        'Johar Town saw a temporary rise in headache and fatigue reports.',
        'johar-town',
        RiskLevel.medium,
        const Duration(days: 16),
        read: true,
      ),
      a(
        'al-7',
        'Spike in respiratory symptom reports',
        'Iqbal Town recorded a sharp rise in cough reports that later eased.',
        'iqbal-town',
        RiskLevel.high,
        const Duration(days: 28),
        read: true,
      ),
    ];
  }

  static List<String> recommendationsFor(RiskLevel level) => switch (level) {
    RiskLevel.high => [
      'Wash hands frequently with soap and water.',
      'Avoid crowded indoor places where possible.',
      'Wear a mask if you have cough or cold symptoms.',
      'Stay home and rest if you feel unwell.',
      'Seek medical care if symptoms are severe or persist.',
    ],
    RiskLevel.medium => [
      'Practise regular hand hygiene.',
      'Cover coughs and sneezes with a tissue or elbow.',
      'Drink plenty of fluids and rest when tired.',
      'Monitor your symptoms and report any changes.',
    ],
    RiskLevel.low => [
      'Keep up good hygiene habits.',
      'Stay hydrated and maintain a balanced diet.',
      'Report symptoms early if you feel unwell.',
    ],
  };

  static const articles = <AwarenessArticle>[
    AwarenessArticle(
      id: 'hand-hygiene',
      title: 'Hand hygiene that works',
      summary: 'Simple handwashing steps that reduce the spread of common infections.',
      category: AwarenessCategory.hygiene,
      readMinutes: 3,
      paragraphs: [
        'Clean hands are one of the most effective ways to lower the chance of passing on or catching common infections.',
        'Wash with soap and clean water for at least 20 seconds, covering palms, backs of hands, between fingers and under nails. If soap is not available, use an alcohol-based hand rub.',
      ],
      keyPoints: [
        'Wash before eating and preparing food.',
        'Wash after using the toilet and after coughing or sneezing.',
        'Wash after touching shared surfaces in public places.',
      ],
    ),
    AwarenessArticle(
      id: 'fever-care',
      title: 'Caring for a fever at home',
      summary: 'General comfort measures and warning signs to watch for.',
      category: AwarenessCategory.fever,
      readMinutes: 4,
      paragraphs: [
        'A fever is a raised body temperature and is often a sign that the body is responding to an infection. This information is educational and is not a diagnosis.',
        'Rest, light clothing and regular fluids can help you feel more comfortable. Check your temperature at regular intervals and note any changes.',
      ],
      keyPoints: [
        'Drink fluids often and rest.',
        'Dress lightly and keep the room comfortably cool.',
        'Follow a healthcare professional’s advice on medicines.',
        'Seek care for very high fever, confusion or fever lasting several days.',
      ],
    ),
    AwarenessArticle(
      id: 'respiratory-etiquette',
      title: 'Protecting your respiratory health',
      summary: 'Cough etiquette, ventilation and when a mask can help.',
      category: AwarenessCategory.respiratory,
      readMinutes: 3,
      paragraphs: [
        'Respiratory infections spread through droplets and close contact. Small habits make a real difference in shared spaces.',
        'Cover your mouth and nose with a tissue or your elbow when you cough or sneeze, then dispose of tissues and clean your hands.',
      ],
      keyPoints: [
        'Open windows to improve airflow indoors.',
        'Consider a well-fitting mask in crowded places or when you are unwell.',
        'Avoid smoking and smoky environments.',
      ],
    ),
    AwarenessArticle(
      id: 'stay-hydrated',
      title: 'Staying hydrated in hot weather',
      summary: 'How much to drink and signs you may need more fluids.',
      category: AwarenessCategory.hydration,
      readMinutes: 2,
      paragraphs: [
        'Your body loses more water through sweat in warm weather and when you have a fever. Drinking regularly helps maintain energy and concentration.',
        'Water, oral rehydration solutions, soups and fruit with high water content all contribute to your fluid intake.',
      ],
      keyPoints: [
        'Sip fluids throughout the day instead of waiting until thirsty.',
        'Dark urine, dizziness and dry mouth can signal low fluid levels.',
        'Limit very sugary drinks.',
      ],
    ),
    AwarenessArticle(
      id: 'seasonal-illness',
      title: 'Seasonal illness awareness',
      summary:
          'Why cough, cold and flu-like illness rise at certain times of year.',
      category: AwarenessCategory.seasonal,
      readMinutes: 3,
      paragraphs: [
        'Changes in weather, air quality and indoor crowding can increase common seasonal illnesses such as colds, flu-like illness and throat infections.',
        'Staying up to date with recommended vaccinations, sleeping well and eating a balanced diet support your general resilience.',
      ],
      keyPoints: [
        'Keep warm during cold spells and avoid sudden temperature changes.',
        'Ask a healthcare provider about seasonal vaccines.',
        'Stay home when unwell to protect others.',
      ],
    ),
    AwarenessArticle(
      id: 'prevent-spread-home',
      title: 'Preventing infection spread at home',
      summary: 'Practical steps when someone in the household is unwell.',
      category: AwarenessCategory.infection,
      readMinutes: 4,
      paragraphs: [
        'When one person is unwell, small changes at home can reduce the chance that others become ill.',
        'Where possible, let the unwell person rest in a separate, well-ventilated room and use their own towels and utensils.',
      ],
      keyPoints: [
        'Clean frequently touched surfaces such as handles and switches.',
        'Wash shared items and bedding with warm water and detergent.',
        'Everyone should wash hands often.',
      ],
    ),
    AwarenessArticle(
      id: 'when-to-seek-care',
      title: 'When to seek medical care',
      summary: 'Warning signs that need prompt attention from a professional.',
      category: AwarenessCategory.medicalCare,
      readMinutes: 3,
      paragraphs: [
        'Rare Pulse AI cannot diagnose or treat. If you are worried about your health, contact a healthcare professional.',
        'Seek urgent care for difficulty breathing, chest pain, confusion, persistent vomiting, signs of dehydration, or a high fever that does not settle.',
      ],
      keyPoints: [
        'Call local emergency services for severe or life-threatening symptoms.',
        'Seek care sooner for infants, older adults and people with chronic conditions.',
        'Symptoms lasting more than a few days deserve a professional check.',
      ],
    ),
    AwarenessArticle(
      id: 'safe-food-water',
      title: 'Safe food and water habits',
      summary: 'Reduce stomach infections with safe storage and preparation.',
      category: AwarenessCategory.hygiene,
      readMinutes: 3,
      paragraphs: [
        'Unsafe food and water can cause nausea and stomach illness. Careful preparation lowers the risk.',
        'Use clean or boiled water, cook food thoroughly and keep raw and cooked foods separate.',
      ],
      keyPoints: [
        'Refrigerate leftovers promptly.',
        'Wash fruits and vegetables before eating.',
        'Avoid food that has been left out for hours.',
      ],
    ),
  ];
}
