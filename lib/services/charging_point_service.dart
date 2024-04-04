
import 'dart:convert';

import 'package:http/http.dart';

import 'base_service.dart';

import '../models/charging_point.dart';
import '../models/charging_point_info.dart';

class ChargingPointService extends BaseService {

  Future<ChargingPointInfo> getChargingPointInfo(id) async {
    Response response = await super.get('/charging_points/info/' + id);

    if (response.statusCode == 200) {
      var jsonBody = jsonDecode(response.body);
      jsonBody = jsonDecode(jsonBody);
      return ChargingPointInfo.fromJson(jsonBody);
    } else {
      throw Exception('Unable to load charging point data');
    }
  }

  Future<ChargingPoint> getChargingPointsLocations() async {
    Response response = await super.get('/charging_point/all/');

    if (response.statusCode == 200) {
      var jsonBody = jsonDecode(response.body);
      return ChargingPoint.fromJson(jsonBody);
    } else {
      throw Exception('Unable to load charging point data');
    }
  }
}