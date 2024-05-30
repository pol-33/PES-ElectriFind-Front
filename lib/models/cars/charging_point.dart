import 'dart:math';

class ChargingPoint {
  final int id;
  final bool isVisible;
  final String direction;
  final int stars;
  final String chargerType;
  final double price;
  final String speed;
  final String connection;
  final double latitud;
  final double longitud;
  final String address;
  final int kw;
  final String provinence;
  final String municipi;
  final String muncode;
  final bool occupied;
  final bool occupiedByYou;
  final bool reported;

  ChargingPoint({
    required this.id,
    required this.isVisible,
    required this.direction,
    required this.stars,
    required this.chargerType,
    required this.price,
    required this.speed,
    required this.connection,
    required this.latitud,
    required this.longitud,
    required this.address,
    required this.kw,
    required this.provinence,
    required this.municipi,
    required this.muncode,
    required this.occupied,
    required this.occupiedByYou,
    required this.reported
  });

  int get getId => id;

  static ChargingPoint fromJson(dynamic json) {
    int id = json['chargint_point_id'] is String ? int.tryParse(json['charging_point_id']) ?? 0 : json['charging_point_id'];
    String address = json['adreca'] ?? '';
    String speed = json['tipus_velocitat'] ?? '';
    String connection = json['connexio'] ?? '';
    double latitud = json['latitud']?.toDouble() ?? 0.0;
    double longitud = json['longitud']?.toDouble() ?? 0.0;
    int kw = json['kw'] is int ? json['kw'] : 0;
    String provinence = json['provinence'] ?? '';
    String municipi = json['municipi'] ?? '';
    String muncode = json['muncode'] ?? '';
    String chargerType = json['connexio'] ?? '';
    double price = json['preu'] is double ? json['preu'] : 0.5;
    bool occupied = json['occupied'] ?? false;
    bool occupiedByYou = json['occupied_by_you'] ?? false;
    bool reported = json['reported'] ?? false;
    return ChargingPoint(
      id: id,
      isVisible: true,
      direction: '',
      stars: Random().nextInt(5) + 1,
      chargerType: chargerType,
      price: price,
      speed: speed,
      connection: connection,
      latitud: latitud,
      longitud: longitud,
      address: address,
      kw: kw,
      provinence: provinence,
      municipi: municipi,
      muncode: muncode,
      occupied: occupied,
      occupiedByYou: occupiedByYou,
      reported: reported
    );
  }
}