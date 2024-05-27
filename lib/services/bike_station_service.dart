
import 'dart:convert';

import 'base_service.dart';

import '../models/bikes/bike_station.dart';

class BikeStationService extends BaseService {

  Future<BikeStation> getBikeStation(id) async {
    final response = await super.get('/bike_stations/info/$id');
    
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      BikeStation bikeStations = BikeStation.fromJson(responseBody);
      return bikeStations;
    } else {
      throw Exception('Unable to load charging point data${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getBikeStationsLocations() async {
    final response = await super.get('/bike_stations/all/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getBikeStationsByLocation(double lat, double lang) async {
    final response = await super.get('/bike_stations/all/$lat/$lang/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

  Future<List<BikeStation>> getFavouriteBikeStations() async {
    final response = await super.get('/bike_stations/fav_all/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<BikeStation> bikeStations = parsed.map<BikeStation>((json) => BikeStation.fromJson(json)).toList();
      return bikeStations;
    } else {
      throw Exception('Error fetching favourite charging points: ${response.statusCode}');
    }
  }

  Future<void> saveFavouriteBikeStation(int id) async {
    final response = await super.post('/bike_stations/fav_save/', {'bikeStation_id': id.toString()}, headers: {});
    if (response.statusCode != 201) {
      throw Exception('Error saving favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> deleteFavouriteBikeStation(int id) async {
    final response = await super.post('/bike_stations/fav_delete/', {'bikeStation_id': id.toString()}, headers: {});
    if (response.statusCode != 204) {
      throw Exception('Error deleting favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> reportStation(int stationId, String issueDescription) async {
    Map<String, String> body = {
      'station_id': stationId.toString(),
      'comment': issueDescription, 
    };
    try {
      final response = await super.post('/bike_stations/report/$stationId/', body, headers: {});
      if (response.statusCode != 201) {
        throw Exception('Error reporting bike station: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Failed to report bike station: $error');
    }
}

  Future<bool> isPointReported(int stationtId) async {
    try {
      final response = await super.get('/bike_stations/check_reported/$stationtId/');
      if (response.statusCode == 200) {
        final response2 = utf8.decode(response.bodyBytes);
        final responseBody = jsonDecode(response2);
        bool isReported = responseBody['reported'];
        return isReported;
      } else {
        throw Exception('Error checking report status: ${response.statusCode}');
      }
    } catch (error) {
      throw Exception('Failed to check report status: $error');
    }
  }
}

