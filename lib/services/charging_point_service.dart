
import 'dart:convert';
import 'dart:ffi';

import 'package:electrifind/models/cars/reservation.dart';
import 'package:flutter/foundation.dart';

import 'base_service.dart';

import '../models/cars/charging_point.dart';
import '../models/cars/rating.dart';

class ChargingPointService extends BaseService {

  Future<ChargingPoint> getChargingPoint(id) async {
    final response = await super.get('/charging_points/info/$id');
    
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      ChargingPoint chargingPoints = ChargingPoint.fromJson(responseBody);
      return chargingPoints;
    } else {
      throw Exception('Unable to load charging point data${response.statusCode}');
    }
  }

  Future<List<Reservation>> getReservations(id, day) async {
    final response = await super.get('/charger_reservation/info/$id/$day');
        
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      List<Reservation> reservations = Reservation.fromJson(responseBody) as List<Reservation>;
      return reservations;
    } else {
      throw Exception('Unable to load charging point data${response.statusCode}');
    }
  }

  Future<bool> reservat(int id, String day, String horaIni, String horaFi) async {
  final response = await super.get('/charger_reservation/reservat/$id/$day/$horaIni/$horaFi');
      
  if (response.statusCode == 200) {
    final response2 = utf8.decode(response.bodyBytes);
    final responseBody = jsonDecode(response2);

    bool reservat = responseBody['available'] as bool;
    return reservat;
  } else {
    throw Exception('Unable to load charging point data${response.statusCode}');
  }
}

  Future<List<ChargingPoint>> getChargingPointsLocations() async {
    final response = await super.get('/charging_points/all/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<ChargingPoint> chargingPoints = parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
      return chargingPoints;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

  Future<List<ChargingPoint>> getChargingPointsByLocation(double lat, double lang) async {
    final response = await super.get('/charging_points/all/$lat/$lang/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
      List<ChargingPoint> chargingPoints = parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
      return chargingPoints;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

  Future<List<ChargingPoint>> getFavouriteChargingPoints() async {
    final response = await super.get('/charging_points/fav_all/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<ChargingPoint> chargingPoints = parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
      return chargingPoints;
    } else {
      throw Exception('Error fetching favourite charging points: ${response.statusCode}');
    }
  }

  Future<void> saveFavouriteChargingPoint(int id) async {
    final response = await super.post('/charging_points/fav_save/', {'charging_point_id': id.toString()}, headers: {});
    if (response.statusCode != 201) {
      throw Exception('Error saving favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> deleteFavouriteChargingPoint(int id) async {
    final response = await super.post('/charging_points/fav_delete/', {'charging_point_id': id.toString()}, headers: {});
    if (response.statusCode != 204) {
      throw Exception('Error deleting favourite charging point: ${response.statusCode}');
    }
  }


    Future<void> postChargingPointEvaluation(ChargingPointEvaluation evaluation) async {

      Map<String, String> body = {
        'charging_point_id': evaluation.chargingPointId.toString(),
        'rating': evaluation.rating.toString(),
        'comment': evaluation.comment ?? '',
        'picture_path': evaluation.picturePath ?? '',
        'username': evaluation.username
      };
      final response = await super.post(
        '/charging_points/evaluation/${evaluation.chargingPointId}/',
        body, headers: {}
      );

      


    if (response.statusCode == 201) {

    } else {
      throw Exception('Error posting charging point evaluation: ${response.statusCode}');
    }
  } 

  Future<void> postChargingPointReservation(DateTime focusedDay, String startTime, String endTime, int chargerId) async {

      Map<String, String> body = {
        'charging_point_id': chargerId.toString(),
        'day': focusedDay.toString(),
        'horaIni': startTime, 
        'horaFi': endTime,
      };
      final response = await super.post(
        '/charger_reservation/new/',
        body, headers: {}
      );

    if (response.statusCode == 201) {

    } else {
      throw Exception('Error posting charging point evaluation: ${response.statusCode}');
    }
  } 

  Future<double> getAverageRating(int chargingPointId) async {
    final response = await super.get('/charging_points/average_rating/$chargingPointId');
    
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final averageRating = jsonResponse['average_rating'];
      if (averageRating is num) {
        return averageRating.toDouble();
      } else {
        throw Exception('Average rating is not a number');
      }
    } else {
      throw Exception('Error fetching average rating: ${response.statusCode}');
    }
}




  Future<List<ChargingPointEvaluation>> getChargingPointEvaluations(int chargingPointId) async {
    final response = await super.get('/charging_points/evaluations/$chargingPointId');
    
    if (response.statusCode == 200) {
      final List<dynamic> jsonResponse = jsonDecode(response.body);
      List<ChargingPointEvaluation> evaluations = jsonResponse.map((json) => ChargingPointEvaluation.fromJson(json)).toList();
      return evaluations;
    } else {
      throw Exception('Error fetching charging point evaluations: ${response.statusCode}');
    }

  }  

  Future<String?> getUserName(int chargingPointId) async {
    final response = await super.get('/charging_points/user_name/$chargingPointId');
    
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return jsonResponse['user_name'];
    } else {
      throw Exception('Error fetching user name: ${response.statusCode}');
    }
  }

  Future<void> deleteChargingPointEvaluation(int chargingPointId, int evaluationId) async {
  final response = await super.delete('/charging_points/evaluation/delete/$chargingPointId/$evaluationId');
  if (response.statusCode == 204) {
    debugPrint('Evaluation deleted successfully');
  } else if (response.statusCode == 403) {
    debugPrint('User does not have permission to delete this evaluation');
  } else if (response.statusCode == 404) {
    debugPrint('Evaluation not found');
  } else {
    debugPrint('Error: ${response.statusCode}');
  }
}

  Future<List<String>> getChargerTypes() async {
    final response = await super.get('/charging_points/types/');
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = responseBody as List<dynamic>;
      List<String> chargingPointTypes = parsed.cast<String>();
      return chargingPointTypes;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }

}

