import 'dart:convert';
import 'package:electrifind/services/base_service.dart';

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
}
