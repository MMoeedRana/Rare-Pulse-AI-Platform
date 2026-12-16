class GeoArea {
  const GeoArea({
    required this.id,
    required this.name,
    required this.city,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String name;
  final String city;

  /// Approximate area centre (never a user's position).
  final double lat;
  final double lng;
}
