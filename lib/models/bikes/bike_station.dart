class BikeStation {
  final int stationId;
  final double latitud;
  final double longitud;
  final double altitud;
  final String address;
  final String postalCode;
  final int capacity;
  final int stars;

  BikeStation({
    required this.stationId,
    required this.latitud,
    required this.longitud,
    required this.altitud,
    required this.address,
    required this.postalCode,
    required this.capacity,
    required this.stars,
  });

  static BikeStation fromJson(dynamic json) {
    int stationId = json['station_id'] is String ? int.tryParse(json['station_id']) ?? 0 : json['station_id'];
    double latitud = json['latitud']?.toDouble() ?? 0.0;
    double longitud = json['longitud']?.toDouble() ?? 0.0;
    double altitud = json['altitud']?.toDouble() ?? 0.0;
    String address = json['adreca'] ?? '';
    String postalCode = json['codi_postal'] is String ? json['codi_postal'] : json['codi_postal'].toString();
    int capacity = json['capacitat'] is int ? json['capacitat'] : 0;
    
    return BikeStation(
      stationId: stationId,
      latitud: latitud,
      longitud: longitud,
      altitud: altitud,
      address: address,
      postalCode: postalCode,
      capacity: capacity,
      stars: 4,
    );
  }
}