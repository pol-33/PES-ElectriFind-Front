
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'base_service.dart';

import '../models/bikes/bike_station.dart';
import '../models/bikes/rating_station.dart';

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
    final response = await super.post('/bike_stations/fav_save/', {'bikeStation_id': id.toString()});
    if (response.statusCode != 201) {
      throw Exception('Error saving favourite charging point: ${response.statusCode}');
    }
  }

  Future<void> deleteFavouriteBikeStation(int id) async {
    final response = await super.post('/bike_stations/fav_delete/', {'bikeStation_id': id.toString()});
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
      final response = await super.post('/bike_stations/report/$stationId/', body);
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

  Future<void> postBikeStationEvaluation(StationEvaluation evaluation) async {
  try {
    final String endpoint = '/bike_stations/evaluation/${evaluation.bikeStationId}/';
    final Map<String, String> fields = {
      'bike_station_id': evaluation.bikeStationId.toString(),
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
        throw Exception('Ja heu valorat aquesta estacio');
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
    if (e == 'Ja heu valorat aquesta estacio') {
      throw Exception('Ja heu valorat aquesta estacio');
    } else {
      throw Exception('Error uploading evaluation: $e');
    }
  }
}
Future<double> getAverageRating(int stationtId) async {
    final response = await super.get('/bike_stations/average_rating/$stationtId');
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

  Future<List<StationEvaluation>> getBikeStationEvaluations(int stationtId) async {
  final response = await super.get('/bike_stations/evaluations/$stationtId');
  if (response.statusCode == 200) {
    final List<dynamic> jsonResponse = jsonDecode(response.body);
    List<StationEvaluation> evaluations = jsonResponse.map((json) {
      StationEvaluation evaluation = StationEvaluation.fromJson(json);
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


  Future<String?> getUserName(int stationId) async {
    final response = await super.get('/bike_stations/user_name/$stationId');
    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return jsonResponse['user_name'];
    } else {
      throw Exception('Error fetching user name: ${response.statusCode}');
    }
  }

  Future<void> deleteBikeStationEvaluation(int stationId, int evaluationId) async {
    final response = await super.delete('/bike_stations/evaluation/delete/$stationId/$evaluationId');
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

  Future<void> reportBikeStationEvaluation(int stationId, int evaluationId, String issueDescription) async {
  Map<String, String> body = {
    'bike_station_id': stationId.toString(),
    'evaluation_id': evaluationId.toString(),
    'comment': issueDescription, 
  };
  try {
    final response = await super.post('/bike_stations/report_rating/$stationId/$evaluationId', body);
    if (response.statusCode != 201) {
      throw Exception('Error reporting bike station evaluation: ${response.statusCode}');
    }
  } catch (error) {
    throw Exception('Failed to report bike station evaluation: $error');
  }
}

  Future<String> getBikeStationEvaluationAIRecap(int stationId) {
    return super.get('/bike_stations/evaluations_get_recap/$stationId/').then((response) {
      if (response.statusCode == 200) {
        Map<String, dynamic> body = jsonDecode(response.body);
        return body['response'];
      } else {
        throw Exception('Error fetching AI recap: ${response.statusCode}');
      }
    });
  }

}

