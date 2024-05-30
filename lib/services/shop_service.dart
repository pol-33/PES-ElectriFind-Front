import 'dart:convert';
import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';

class ShopService extends BaseService {
  
  Future<List<Map<String, dynamic>>> getShopCars() async {
    final response = await super.get('/shop/cars_shop/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<Map<String, dynamic>> shopCars = List<Map<String, dynamic>>.from(jsonBody);
      return shopCars;
    } else {
      throw Exception('Error al cargar los coches de la tienda');
    }
  }

  Future<List<Map<String, dynamic>>> getShopFotos() async {
    final response = await super.get('/shop/fotos_shop/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<Map<String, dynamic>> fotos = List<Map<String, dynamic>>.from(jsonBody);
      for (var foto in fotos) {
        debugPrint(foto['name']);
      }
      return fotos;
    } else {
      throw Exception('Error al cargar los coches de la tienda');
    }
  }

   Future<List<Map<String, dynamic>>> getMyCars() async {
    final response = await super.get('/shop/my_cars/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<Map<String, dynamic>> shopCars = List<Map<String, dynamic>>.from(jsonBody);
      return shopCars;
    } else {
      throw Exception('Error al cargar los coches de la tienda');
    }
  }

  Future<List<Map<String, dynamic>>> getMyFotos() async {
    final response = await super.get('/shop/my_fotos/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<Map<String, dynamic>> fotos = List<Map<String, dynamic>>.from(jsonBody);
      return fotos;
    } else {
      throw Exception('Error al cargar las fotos del usuario');
    }
  }

  
  Future<int> purchaseCar(int carId) async {
    try {
      final response = await post('/shop/purchase_car/', {'car_id': carId.toString()});
      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return responseData['remaining_points'];
      } else {
        throw Exception('Error al realizar la compra: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  Future<int> purchaseFoto(int fotoId) async {
    try {
      final response = await post('/shop/purchase_foto/', {'foto_id': fotoId.toString()});
      if (response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        return responseData['remaining_points'];
      } else {
        throw Exception('Error al realizar la compra: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      throw Exception('Network Error: $e');
    }
  }

}