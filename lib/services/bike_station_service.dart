
import 'dart:convert';

import 'base_service.dart';

import '../models/bikes/bike_station.dart';

class BikeStationService extends BaseService {

  Future<BikeStation> getBikeStation(id) async {
    final response = await super.get('/charging_points/info/$id');
    
    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      BikeStation bikeStations = BikeStation.fromJson(responseBody);
      return bikeStations;
    } else {
      throw Exception('Unable to load charging point data${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getBikeStationsLocations() async {
    final response = await super.get('/charging_points/all/');
    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getBikeStationsByLocation(double lat, double lang) async {
    final response = await super.get('/charging_points/all/$lat/$lang/');
    if (response.statusCode == 200) {
      String responseBody = jsonDecode(response.body);
      final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getFavouriteBikeStations() async {
    final response = await super.get('/charging_points/fav_all/');
    if (response.statusCode == 200) {
      final responseBody = jsonDecode(response.body);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching favourite charging points: ${response.statusCode}');
    }
  }

  Future<void> saveFavouriteBikeStation(int id) async {
    final response = await super.post('/charging_points/fav_save/', {'bikeStation_id': id.toString()});
    if (response.statusCode != 201) {
      throw Exception('Error saving favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> deleteFavouriteBikeStation(int id) async {
    final response = await super.post('/charging_points/fav_delete/', {'bikeStation_id': id.toString()});
    if (response.statusCode != 204) {
      throw Exception('Error deleting favourite charging point: ${response.statusCode}');
    }
  }
}

