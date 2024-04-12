class ChargingPointInfo {
  final int id;
  final bool isVisible;
  final String adress;
  final int stars;
  final String chargerType;
  final double price;
  
  String speed;
  double latitud;
  double longitud;
  int kw;
  String provinence;
  String municipi;
  String muncode;

  ChargingPointInfo({
    required this.id,
    required this.isVisible,
    required this.adress,
    required this.stars,
    required this.chargerType,
    required this.price,
    required this.speed,
    required this.latitud,
    required this.longitud,
    required this.kw,
    required this.provinence,
    required this.municipi,
    required this.muncode,
  });

  int get getId => id;

  static ChargingPointInfo fromJson(dynamic json) {
    int id = json['id'] is String ? int.tryParse(json['id']) ?? 0 : json['id'];
    String adress = json['adreca'] ?? '';
    String speed = json['tipus_velocitat'] ?? '';
    String connection = json['connexio'] ?? '';
    double latitud = json['latitud']?.toDouble() ?? 0.0;
    double longitud = json['longitud']?.toDouble() ?? 0.0;
    int kw = json['kw'] is String ? int.tryParse(json['kw']) ?? 0 : json['kw'];
    String provinence = json['provincia'] ?? '';
    String municipi = json['municipi'] ?? '';
    String muncode = json['codimun'] ?? '';
    return ChargingPointInfo(
      id: id,
      isVisible: true,
      stars: 4,
      price: 30.5,
      adress: adress,
      speed: speed,
      chargerType: connection,
      latitud: latitud,
      longitud: longitud,
      kw: kw,
      provinence: provinence,
      municipi: municipi,
      muncode: muncode,
    );
  }
}