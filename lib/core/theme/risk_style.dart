import 'package:material_ui/material_ui.dart';

import '../../data/models/risk_assessment.dart';
import 'app_colors.dart';

extension RiskLevelStyle on RiskLevel {
  Color get color => switch (this) {
    RiskLevel.low => AppColors.success,
    RiskLevel.medium => AppColors.warning,
    RiskLevel.high => AppColors.danger,
  };

  IconData get icon => switch (this) {
    RiskLevel.low => Icons.check_circle_rounded,
    RiskLevel.medium => Icons.error_rounded,
    RiskLevel.high => Icons.warning_rounded,
  };

  String get colorName => switch (this) {
    RiskLevel.low => 'Green',
    RiskLevel.medium => 'Amber',
    RiskLevel.high => 'Red',
  };
}
