
import 'dart:convert';


import 'package:electrifind/models/saved_car.dart';
import 'package:electrifind/services/base_service.dart';
import 'package:http/http.dart';


class CarService extends BaseService {
  Future<List<SavedCar>> getSavedCars() async {
    Response response = await super.get('/cars/saved-cars/');

    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<SavedCar> savedCars = jsonBody.map((sc) => SavedCar.fromJson(sc)).toList();
      return savedCars;
    } else {
      throw Exception('Unable to load saved cars');
    }
  }
}
