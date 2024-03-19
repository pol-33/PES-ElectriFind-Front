
import 'dart:ffi';

class ChargingPoint {
  String id;
  String speed;
  String connection;
  Double latitud;
  Double longitud;
  String adress;
  Int kw;
  String provinence;
  String municipi;
  String muncode;

  ChargingPoint(this.id, this.speed, this.connection, this.latitud, this.longitud, this.adress, this.kw, this.provinence, this.municipi, this.muncode);

  static ChargingPoint fromJson(dynamic json) {
    String id = json['id'];
    String adress = json['adreca'];
    String speed = json['tipus_velocitat'];
    String connection = json['connexio'];
    Double latitud = json['latitud'];
    Double longitud = json['longitud'];
    Int kw = json['kw'];
    String provinence = json['provinence'];
    String municipi = json['municipi'];
    String muncode = json['muncode'];
    return ChargingPoint(id, speed, connection, latitud, longitud, adress, kw, provinence, municipi, muncode);
  }
}