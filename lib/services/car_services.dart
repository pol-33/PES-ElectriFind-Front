import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:electrifind/models/saved_car.dart';

class CarService {
  Future<List<SavedCar>> getSavedCars() async {
    final response = await http.get(Uri.parse('http://10.0.2.2:8000/api/cars/saved-cars/'));
    print(response.body);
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
        //await http.delete(Uri.parse('/api/delete-saved-car/$savedCarId/'));
        await http.delete(Uri.parse('http://10.0.2.2:8000/api/cars/saved-cars/$savedCarId/delete/'));
    if (response.statusCode != 204) {
      throw Exception('Failed to delete saved car');
    }
  }

  Future<List<String>> getAllBrands() async {
    final response = await http.get(Uri.parse('http://10.0.2.2:8000/api/cars/brands/'));
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<String> brands = List<String>.from(jsonBody);
      return brands;
    } else {
      throw Exception('Failed to load brands');
    }
  }

  Future<Set<String>> getBrandModels(String brand) async {
    final response = await http.get(Uri.parse('http://10.0.2.2:8000/api/cars/brands/$brand/models/'));
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      Set<String> models = Set<String>.from(jsonBody);
      return models;
    } else {
      throw Exception('Failed to load models for brand $brand');
    }
}

  Future<void> updateSavedCar(int savedCarId, String newName, String newDescription) async {
  final response = await http.put(
    Uri.parse('http://10.0.2.2:8000/api/cars/saved-cars/$savedCarId/update/'),
    body: jsonEncode({
      'new_name': newName,
      'new_description': newDescription,
    }),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to update saved car');
  }
}
  Future<SavedCar> saveCar(String userEmail, String carBrand, String carModel, String carName, String carDescription) async {
  final response = await http.post(
    Uri.parse('http://10.0.2.2:8000/api/cars/saved-cars/save/'),
    body: jsonEncode({
      //'user_email': userEmail,
      'user_email': 'correo_electronico@example.com',
      'car_brand': carBrand,
      'car_model': carModel,
      'car_name': carName,
      'car_description': carDescription,
    }),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
  );
  print(response.body);
  if (response.statusCode == 200) {
    Map<String, dynamic> responseBody = jsonDecode(response.body);
    return SavedCar.fromJson(responseBody);
  } else {
    throw Exception('Failed to save car');
  }
}


}

