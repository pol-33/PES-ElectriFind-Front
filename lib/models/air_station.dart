class AirStation {
  final int ica;
  final double latitud;
  final double longitud;

  AirStation({
    required this.ica,
    required this.latitud,
    required this.longitud
  });

  static AirStation fromJson(Map<String, dynamic> json) {
    int ica = json['ica'];
    double latitud = json['latitud'];
    double longitud = json['longitud'];
    return AirStation(
      ica: ica,
      latitud: latitud,
      longitud: longitud,
    );
  }
}