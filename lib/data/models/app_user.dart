class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.areaId,
    required this.createdAt,
    this.phone = '',
    this.isDemo = true,
  });

  final String id;
  final String name;
  final String email;
  final String areaId;
  final String phone;
  final DateTime createdAt;

  /// True for local demo accounts (not verified server accounts).
  final bool isDemo;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  AppUser copyWith({String? name, String? phone, String? areaId}) => AppUser(
    id: id,
    name: name ?? this.name,
    email: email,
    areaId: areaId ?? this.areaId,
    phone: phone ?? this.phone,
    createdAt: createdAt,
    isDemo: isDemo,
  );
}

class NotificationPreference {
  const NotificationPreference({
    this.alertsEnabled = true,
    this.high = true,
    this.medium = true,
    this.low = false,
    this.myAreaOnly = false,
    this.dailySummary = false,
  });

  final bool alertsEnabled;
  final bool high;
  final bool medium;
  final bool low;
  final bool myAreaOnly;
  final bool dailySummary;

  NotificationPreference copyWith({
    bool? alertsEnabled,
    bool? high,
    bool? medium,
    bool? low,
    bool? myAreaOnly,
    bool? dailySummary,
  }) => NotificationPreference(
    alertsEnabled: alertsEnabled ?? this.alertsEnabled,
    high: high ?? this.high,
    medium: medium ?? this.medium,
    low: low ?? this.low,
    myAreaOnly: myAreaOnly ?? this.myAreaOnly,
    dailySummary: dailySummary ?? this.dailySummary,
  );
}
