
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
  String numplaces;

  ChargingPoint(this.id, this.speed, this.connection, this.latitud, this.longitud, this.adress, this.kw, this.provinence, this.municipi, this.muncode, this.numplaces);

  static ChargingPoint fromJson(dynamic json) {
    String id = json['id'];
    String speed = json['speed'];
    String connection = json['connection'];
    Double latitud = json['latitud'];
    Double longitud = json['longitud'];
    String adress = json['adress'];
    Int kw = json['kw'];
    String provinence = json['provinence'];
    String municipi = json['municipi'];
    String muncode = json['muncode'];
    String numplaces = json['numplaces'];
    return ChargingPoint(id, speed, connection, latitud, longitud, adress, kw, provinence, municipi, muncode, numplaces);
  }
}