import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/air_station.dart';

class ThirdPartyService {

  Future<List<AirStation>> get() async {
    http.Response response;
    try {
      String uri = 'http://nattech.fib.upc.edu:40470/airepurapi';
      response = await http.get(
        Uri.parse(uri),
        headers: {
          'Content-Type': 'application/json'
        },
      );
    // ignore: unused_catch_clause
    } on Exception catch (e) {
      throw Exception('Network Error: $e');
    }
    if (response.statusCode == 200) {
      final response2 = utf8.decode(response.bodyBytes);
      final responseBody = jsonDecode(response2);
      final parsed = (responseBody as List).cast<Map<String, dynamic>>();
      List<AirStation> airStations = parsed.map<AirStation>((json) => AirStation.fromJson(json)).toList();
      return airStations;
    } else {
      throw Exception('Error fetching charging points locations: ${response.statusCode}');
    }
  }
}