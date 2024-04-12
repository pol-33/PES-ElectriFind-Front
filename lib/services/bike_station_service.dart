
import 'dart:convert';

import 'base_service.dart';

import '../models/bikes/bike_station.dart';
import '../models/bikes/bike_station_info.dart';

class BikeStationService extends BaseService {

  Future<BikeStationInfo> getBikeStationInfo(id) async {
    final response = await super.get('/bike_stations/info/$id');
    
    if (response.statusCode == 200) {
      String jsonResponsePre = jsonDecode(response.body);
      var jsonResponse = jsonDecode(jsonResponsePre);
      BikeStationInfo bikeStations = BikeStationInfo.fromJson(jsonResponse);
      return bikeStations;
    } else {
      throw Exception('Unable to load bike station data${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getBikeStationsLocations() async {
    final response = await super.get('/bike_stations/all/');
    if (response.statusCode == 200) {
      String responseBody = jsonDecode(response.body);
      final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching bike stations locations: ${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getFavouriteBikeStations() async {
    final response = await super.get('/bike_stations/fav_all/');
    if (response.statusCode != 200) {
      String responseBody = jsonDecode(response.body);
      final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching favourite bike stations: ${response.statusCode}');
    }
  }

  Future<void> saveFavouriteBikeStation(int id) async {
    final response = await super.post('/bike_stations/fav_save/', {'id': id.toString()});
    if (response.statusCode != 201) {
      throw Exception('Error saving favourite bike station: ${response.statusCode}');
    }
  }

  Future<void> deleteFavouriteBikeStation(int id) async {
    final response = await super.delete('/cars/saved-cars/$id/delete/');
    if (response.statusCode != 204) {
      throw Exception('Failed to delete saved car: ${response.statusCode}');
    }
  }
}