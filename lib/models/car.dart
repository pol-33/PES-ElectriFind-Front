
class Car {
  int id;
  String brand;
  String vehicle;
  double batteryKwh;
  double accSec;
  int topSpeedKmh;
  int rangeKm;
  int efficiencyWhKm;

  Car({
      required this.id,
      required this.brand,
      required this.vehicle,
      required this.batteryKwh,
      required this.accSec,
      required this.topSpeedKmh,
      required this.rangeKm,
      required this.efficiencyWhKm
});

  static Car fromJson(Map<String, dynamic> json) {

    int id = json['id'];
    String brand = json['brand'];
    String vehicle = json['vehicle'];
    double batteryKwh = json['battery_kwh'];
    double accSec = json['acc_sec'];
    int topSpeedKmh = json['top_speed_km_h'];
    int rangeKm = json['range_km'];
    int efficiencyWhKm = json['efficiency_wh_km'];
    return Car(
      id: id,
      brand: brand,
      vehicle: vehicle,
      batteryKwh: batteryKwh,
      accSec: accSec,
      topSpeedKmh: topSpeedKmh,
      rangeKm: rangeKm,
      efficiencyWhKm: efficiencyWhKm
  );
  }
}