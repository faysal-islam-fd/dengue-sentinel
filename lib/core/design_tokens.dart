import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF00B3A4);
  static const Color primaryDark = Color(0xFF008E84);
  static const Color accentCoral = Color(0xFFFF7A59);
  static const Color accentAmber = Color(0xFFFFB020);
  static const Color bg = Color(0xFF111417);
  static const Color surface = Color(0xFF171B1F);
  static const Color surfaceAlt = Color(0xFF1E242A);
  static const Color textPrimary = Color(0xFFE9EDF2);
  static const Color textSecondary = Color(0xFFAAB4BF);
  static const Color success = Color(0xFF23C16B);
  static const Color warning = Color(0xFFFFB020);
  static const Color error = Color(0xFFFF5A52);
}

enum RiskLevel { low, moderate, high, critical }

extension RiskLevelX on RiskLevel {
  String get label => switch (this) {
        RiskLevel.low => 'Low',
        RiskLevel.moderate => 'Moderate',
        RiskLevel.high => 'High',
        RiskLevel.critical => 'Critical',
      };

  Color get color => switch (this) {
        RiskLevel.low => AppColors.primary,
        RiskLevel.moderate => AppColors.accentAmber,
        RiskLevel.high => AppColors.accentCoral,
        RiskLevel.critical => AppColors.error,
      };
}
