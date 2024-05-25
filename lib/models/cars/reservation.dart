import 'dart:math';

import 'package:electrifind/models/user.dart';

class Reservation {
  final int id;
  final int chargingPointId;
  final int userId;
  final String day;
  final String horaIni;
  final String horaFi;

  Reservation({
    required this.id,
    required this.chargingPointId,
    required this.userId,
    required this.day,
    required this.horaIni,
    required this.horaFi,
  });

  static Reservation fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'],
      chargingPointId: json['charging_point_id'],
      userId: json['user_id'],
      day: json['day'],
      horaIni: json['hora_ini'],
      horaFi: json['hora_fi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'charging_point_id': chargingPointId,
      'user_id': userId,
      'day': day,
      'hora_ini': horaIni,
      'hora_fi': horaFi,
    };
  }
}