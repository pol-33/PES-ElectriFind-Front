import 'dart:convert';

import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/models/cars/saved_car.dart';

class CarService extends BaseService {
  Future<List<SavedCar>> getSavedCars() async {
    final response = await super.get('/cars/saved-cars/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<SavedCar> savedCars =
          jsonBody.map((sc) => SavedCar.fromJson(sc)).toList();
      return savedCars;
    } else {
      throw Exception('Unable to load saved cars');
    }
  }


  Future<void> deleteSavedCar(int savedCarId) async {
    final response =
        await super.delete('/cars/saved-cars/$savedCarId/delete/');
    if (response.statusCode != 204) {
      throw Exception('Failed to delete saved car');
    }
  }

  Future<List<String>> getAllBrands() async {
    final response = await super.get('/cars/brands/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<String> brands = List<String>.from(jsonBody);
      return brands;
    } else {
      throw Exception('Failed to load brands');
    }
  }

  Future<Set<String>> getBrandModels(String brand) async {
    final response = await super.get('/cars/brands/$brand/models/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      Set<String> models = Set<String>.from(jsonBody);
      return models;
    } else {
      throw Exception('Failed to load models for brand $brand');
    }
  }

  Future<void> updateSavedCar(int savedCarId, String newName, String newDescription) async {
    Map<String, String> body = {
      'new_name': newName,
      'new_description': newDescription,
    };
    final response = await super.put('/cars/saved-cars/$savedCarId/update/', body);
    if (response.statusCode != 200) {
      throw Exception('Failed to update saved car');
    }
  }

  Future<SavedCar> saveCar(String carBrand, String carModel, String carName, String carDescription) async {
    Map<String, String> body = {
      'car_brand': carBrand,
      'car_model': carModel,
      'car_name': carName,
      'car_description': carDescription
    };
    final response = await super.post('/cars/saved-cars/save/', body, headers: {});
    if (response.statusCode == 201) {
      Map<String, dynamic> responseBody = jsonDecode(response.body);
      return SavedCar.fromJson(responseBody);
    } else {
      throw Exception('Failed to save car');
    }
  }
}

