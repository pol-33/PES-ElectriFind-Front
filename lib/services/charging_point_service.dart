import 'dart:async';
import 'dart:convert';
import 'dart:core';

import 'package:electrifind/models/cars/reservation.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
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

Future<bool> esMeva(int id, String day, String horaIni, String horaFi) async {
    final response = await super.get('/charger_reservation/reserva_meva/$id/$day/$horaIni/$horaFi');
      
  if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);

      bool reservat = responseBody['is_mine'] as bool;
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
    final response = await super.post('/charging_points/fav_save/', {'charging_point_id': id.toString()});
    if (response.statusCode != 201) {
      throw Exception('Error saving favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> deleteFavouriteChargingPoint(int id) async {
    final response = await super.post('/charging_points/fav_delete/', {'charging_point_id': id.toString()});
    if (response.statusCode != 204) {
      throw Exception('Error deleting favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> postChargingPointEvaluation(ChargingPointEvaluation evaluation) async {
  try {
    final String endpoint = '/charging_points/evaluation/${evaluation.chargingPointId}/';
    final Map<String, String> fields = {
      'charging_point_id': evaluation.chargingPointId.toString(),
      'rating': evaluation.rating.toString(),
      'comment': evaluation.comment ?? '',
      'username': evaluation.username,
    };

    if (evaluation.picture != null) {
      File imageFile = File(evaluation.picture!);
      http.StreamedResponse response = await multipartPost(endpoint, fields, imageFile);

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Successfully uploaded');
      } else if (response.statusCode == 400) {
        throw Exception('Ja heu valorat aquest carregador');
      } else {
        debugPrint('Failed to upload: ${response.statusCode}');
        throw Exception('Failed to upload');
      }
    } else {
      fields.remove('picture');
      final response = await super.postForm(endpoint, fields);

      if (response.statusCode == 201 || response.statusCode == 200) {
        debugPrint('Successfully uploaded (without picture)');
      } else if (response.statusCode == 400) {
        throw Exception('Ja heu valorat aquest carregador');
      } else {
        debugPrint('Failed to upload (without picture): ${response.statusCode}');
        throw Exception('Failed to upload (without picture)');
      }
    }
  } catch (e) {
    if (e == 'Ja heu valorat aquest carregador') {
      throw Exception('Ja heu valorat aquest carregador');
    } else {
      throw Exception('Error uploading evaluation: $e');
    }
  }
}

  Future<void> postChargingPointReservation(String focusedDay, String startTime, String endTime,String chargerId) async {
  const String endpoint = '/charger_reservation/new/';

    final Map<String, dynamic> body = {
      'charging_point_id': chargerId,
      'day': focusedDay,
      'horaIni': startTime,
      'horaFi': endTime,
    };

    try {
      final  response = await super.post(endpoint, body);
      if (response.statusCode == 201) {
        //print('Reservation created successfully');
      } else if (response.statusCode == 400) {
        throw Exception('Todos los campos son obligatorios o algún otro error de validación');
      } else if (response.statusCode == 404) {
        throw Exception('Usuario no encontrado');
      } else {
        throw Exception('Failed to upload: ${response.statusCode}');
      }
    } catch (e) {
      //print('There was an error: $e');
      throw Exception(e.toString());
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
    List<ChargingPointEvaluation> evaluations = jsonResponse.map((json) {
      ChargingPointEvaluation evaluation = ChargingPointEvaluation.fromJson(json);
      // Adjust the image URL
      if (evaluation.picture != null && evaluation.picture!.isNotEmpty) {
        if (evaluation.picture!.startsWith('/')) {
          evaluation.picture = 'http://10.0.2.2:8080${evaluation.picture}';
        } else if (!evaluation.picture!.startsWith('http')) {
          evaluation.picture = 'http://10.0.2.2:8080/${evaluation.picture}';
        }
      }
      return evaluation;
    }).toList();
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

  Future<void> deleteReserva(int chargingPointId, String day, String horaIni, String horaFi) async {
    final response = await super.delete('/charger_reservation/delete/$chargingPointId/$day/$horaIni/$horaFi/');
    if (response.statusCode == 204) {
      debugPrint('Reservation deleted successfully');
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

  Future<void> reportChargingPoint(int chargingPointId, String issueDescription) async {
  Map<String, String> body = {
    'charging_point_id': chargingPointId.toString(),
    'comment': issueDescription, // changed 'description' to 'comment'
  };
  try {
    final response = await super.post('/charging_points/report/$chargingPointId', body);
    if (response.statusCode != 201) {
      throw Exception('Error reporting charging point: ${response.statusCode}');
    }
  } catch (error) {
    throw Exception('Failed to report charging point: $error');
  }
}

Future<void> reportChargingPointEvaluation(int chargingPointId, int evaluationId, String issueDescription) async {
  Map<String, String> body = {
    'charging_point_id': chargingPointId.toString(),
    'evaluation_id': evaluationId.toString(),
    'comment': issueDescription, // changed 'description' to 'comment'
  };
  try {
    final response = await super.post('/charging_points/report_rating/$chargingPointId/$evaluationId', body);
    if (response.statusCode != 201) {
      throw Exception('Error reporting charging point evaluation: ${response.statusCode}');
    }
  } catch (error) {
    throw Exception('Failed to report charging point evaluation: $error');
  }
}

  Future<bool> isPointReported(int chargingPointId) async {
    try {
      final response = await super.get('/charging_points/check_reported/$chargingPointId/');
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

  Future<String> getChargingPointEvaluationAIRecap(int chargerId) {
    return super.get('/charging_points/evaluations_get_recap/$chargerId/').then((response) {
      if (response.statusCode == 200) {
        Map<String, dynamic> body = jsonDecode(response.body);
        return body['response'];
      } else {
        throw Exception('Error fetching AI recap: ${response.statusCode}');
      }
    });
  }
}
