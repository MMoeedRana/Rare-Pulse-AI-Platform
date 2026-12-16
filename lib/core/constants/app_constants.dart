/// App-wide constants.
class AppConstants {
  AppConstants._();

  static const appName = 'Rare Pulse AI';
  static const tagline = 'Community health pattern monitoring';
  static const version = '1.0.0';

  static const maxContentWidth = 640.0;
  static const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const userAgentPackage = 'com.rarepulse.rare_pulse_ai';

  static const demoDataNotice =
      'Synthetic sample data for demonstration. Not real community reports.';
  static const medicalDisclaimer =
      'Rare Pulse AI shows aggregated reporting patterns only. It does not '
      'provide medical diagnoses. If you feel unwell, consult a qualified '
      'healthcare professional.';
  static const demoAccountNotice =
      'Demo account stored on this device only. It is not a verified '
      'server account.';
}

class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

class AppRadius {
  AppRadius._();
  static const sm = 10.0;
  static const md = 14.0;
  static const lg = 20.0;
  static const pill = 999.0;
}
