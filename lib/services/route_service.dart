import 'dart:convert';

import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/models/cars/previous_route.dart';

class RouteService extends BaseService {
  Future<List<PreviousRoute>> getSavedRoutesCar() async {
    final response = await super.get('/routes/saved-routes/car');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<PreviousRoute> savedRoutes =
          jsonBody.map((sc) => PreviousRoute.fromJson(sc)).toList();
      return savedRoutes;
    } else {
      throw Exception('Unable to load saved routes');
    }
  }


  Future<List<PreviousRoute>> getSavedRoutesBike() async {
    final response = await super.get('/routes/saved-routes/bike');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<PreviousRoute> savedRoutes =
          jsonBody.map((sc) => PreviousRoute.fromJson(sc)).toList();
      return savedRoutes;
    } else {
      throw Exception('Unable to load saved routes');
    }
  }


  Future<void> deleteSavedRoute(int savedRouteId) async {
    final response =
        await super.delete('/routes/saved-routes/$savedRouteId/delete/');
    if (response.statusCode != 204) {
      throw Exception('Failed to delete saved route');
    }
  }

  Future<PreviousRoute> saveRoute(String origin, String destination, DateTime createdAt, int carId, int battery) async {
    Map<String, String> body = {
      'origin': origin,
      'destination': destination,
      'created_at': createdAt.toString(),
      'car_id': carId.toString(),
      'battery': battery.toString()
    };
    final response = await super.post('/routes/saved-routes/save/', body, headers: {});
    if (response.statusCode == 201) {
      Map<String, dynamic> responseBody = jsonDecode(response.body);
      return PreviousRoute.fromJson(responseBody);
    } else {
      throw Exception('Failed to save route');
    }
  }
}

