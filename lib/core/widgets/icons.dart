import 'package:material_ui/material_ui.dart';

import '../../data/models/awareness_article.dart';
import '../../data/models/symptom.dart';

extension SymptomIcon on SymptomType {
  IconData get icon => switch (this) {
    SymptomType.fever => Icons.device_thermostat_rounded,
    SymptomType.cough => Icons.air_rounded,
    SymptomType.headache => Icons.psychology_alt_outlined,
    SymptomType.weakness => Icons.battery_2_bar_rounded,
    SymptomType.fatigue => Icons.bedtime_outlined,
    SymptomType.bodyPain => Icons.accessibility_new_rounded,
    SymptomType.soreThroat => Icons.record_voice_over_outlined,
    SymptomType.nausea => Icons.sick_outlined,
    SymptomType.other => Icons.more_horiz_rounded,
  };
}

extension CategoryIcon on AwarenessCategory {
  IconData get icon => switch (this) {
    AwarenessCategory.hygiene => Icons.clean_hands_rounded,
    AwarenessCategory.fever => Icons.thermostat_rounded,
    AwarenessCategory.respiratory => Icons.air_rounded,
    AwarenessCategory.hydration => Icons.water_drop_outlined,
    AwarenessCategory.seasonal => Icons.wb_sunny_outlined,
    AwarenessCategory.infection => Icons.shield_outlined,
    AwarenessCategory.medicalCare => Icons.local_hospital_outlined,
  };
}
