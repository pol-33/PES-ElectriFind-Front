import 'package:flutter/material.dart';

class BikeStation {
  final int stationId;
  final double latitud;
  final double longitud;
  final double altitud;
  final String address;
  final String postalCode;
  final int capacity;
  final int stars;
  final int mechanicalAvailability;
  final int electricalAvailability;
  final int docksAvailable;

  BikeStation({
    required this.stationId,
    required this.latitud,
    required this.longitud,
    required this.altitud,
    required this.address,
    required this.postalCode,
    required this.capacity,
    required this.stars,
    required this.mechanicalAvailability,
    required this.electricalAvailability,
    required this.docksAvailable,
  });

  static BikeStation fromJson(dynamic json) {
    int stationId = json['station_id'] is String ? int.tryParse(json['station_id']) ?? 0 : json['station_id'];
    double latitud = json['latitud']?.toDouble() ?? 0.0;
    double longitud = json['longitud']?.toDouble() ?? 0.0;
    double altitud = json['altitud']?.toDouble() ?? 0.0;
    String address = json['adreca'] ?? '';
    String postalCode = json['codi_postal'] is String ? json['codi_postal'] : json['codi_postal'].toString();
    int capacity = json['capacitat'] is int ? json['capacitat'] : 0;
    //int totalAvailability = json['num_bikes_available'] is int ? json['num_bikes_available'] : 0;
    int mechanicalAvailability = json['num_bikes_available_types']['mechanical'] is int ? json['num_bikes_available_types']['mechanical'] : 0;
    int electricalAvailability = json['num_bikes_available_types']['ebike'] is int ? json['num_bikes_available_types']['ebike'] : 0;
    int docksAvailable = json['num_docks_available'] is int ? json['num_docks_available'] : 0;

    return BikeStation(
      stationId: stationId,
      latitud: latitud,
      longitud: longitud,
      altitud: altitud,
      address: address,
      postalCode: postalCode,
      capacity: capacity,
      stars: 4,
      mechanicalAvailability: mechanicalAvailability,
      electricalAvailability: electricalAvailability,
      docksAvailable: docksAvailable,
    );
  }
}