
import 'dart:convert';

import 'package:http/http.dart';

import 'base_service.dart';

import '../models/charging_point.dart';

class ChargingPointService extends BaseService {

  Future<ChargingPoint> getChargingPointInfo(id) async {
    Response response = await super.getConditional('/charging_point/info/', 'id', id);

    if (response.statusCode == 200) {
      var jsonBody = jsonDecode(response.body);
      return ChargingPoint.fromJson(jsonBody);
    } else {
      throw Exception('Unable to load charging point data');
    }
  }

  Future<ChargingPoint> getChargingPointsLocations(id) async {
    Response response = await super.get('/charging_point/all/');

    if (response.statusCode == 200) {
      var jsonBody = jsonDecode(response.body);
      return ChargingPoint.fromJson(jsonBody);
    } else {
      throw Exception('Unable to load charging point data');
    }
  }
}