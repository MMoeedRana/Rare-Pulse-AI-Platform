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

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'areaId': areaId,
    'phone': phone,
    'createdAt': createdAt.toIso8601String(),
    'isDemo': isDemo,
  };

  factory AppUser.fromMap(Map<dynamic, dynamic> m) => AppUser(
    id: m['id'] as String,
    name: m['name'] as String,
    email: m['email'] as String,
    areaId: m['areaId'] as String,
    phone: (m['phone'] as String?) ?? '',
    createdAt: DateTime.parse(m['createdAt'] as String),
    isDemo: (m['isDemo'] as bool?) ?? true,
  );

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

  Map<String, dynamic> toMap() => {
    'alertsEnabled': alertsEnabled,
    'high': high,
    'medium': medium,
    'low': low,
    'myAreaOnly': myAreaOnly,
    'dailySummary': dailySummary,
  };

  factory NotificationPreference.fromMap(Map<dynamic, dynamic> m) =>
      NotificationPreference(
        alertsEnabled: (m['alertsEnabled'] as bool?) ?? true,
        high: (m['high'] as bool?) ?? true,
        medium: (m['medium'] as bool?) ?? true,
        low: (m['low'] as bool?) ?? false,
        myAreaOnly: (m['myAreaOnly'] as bool?) ?? false,
        dailySummary: (m['dailySummary'] as bool?) ?? false,
      );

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
