
import 'dart:convert';

import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/services/session_service.dart';

import '../models/user.dart';

class UserService extends BaseService {

  Future<User> getUserInfo() async {
    final response = await super.get('/users/info/');
    if (response.statusCode == 200) {
      dynamic jsonBody = jsonDecode(response.body);
      User user = User.fromJson(jsonBody);
      return user;
    } else {
      throw Exception('Unable to load user info');
    }
  }

  Future<void> deleteUserCars() async {
    final response = await super.delete('/cars/users/delete-cars/');
    if (response.statusCode == 204) {
    } else {
      throw Exception('Unable to delete user cars');
    }
  }

  Future<void> deleteUser(String email) async {
    final response = await super.delete('/users/delete/?email=$email' );
    if (response.statusCode == 200) {
      SessionService.deleteTokens();
    } else {
      throw Exception('Unable to delete user account');
    }
  }

  Future<void> updateUserPoints(String email, String action) async {
    Map<String, String> body = {
      'email': email,
      'action': action,
    };
    final response = await super.put('/users/updatePoints/', body);
    if (response.statusCode != 200) {
      throw Exception('Unable to update user points');
    }
  }

  Future<bool> generateCode(String email) async {
    Map<String, String> data = {
      'email': email,
    };
    final response = await super.post('/users/generateCode/', data);
    if (response.statusCode == 204) {
      return true;
    } else {
      throw Exception('Unable to generate recuperation code');
    }
  }

  Future<bool> forgotPassword(
      String email,
      String code,
      String newPassword)
  async {
    Map<String, String> data = {
      'email': email,
      'code': code,
      'new': newPassword,
    };
    
    final response = await super.post('/users/forgotPassword/', data);
    if (response.statusCode == 204) {
      return true;
    } else {
      throw Exception('Invalid credentials');
    }
  }

  Future<void> changeProfilePhoto(int fotoId) async {
  final response = await super.post('/users/selecciona_foto/', {'foto_id': fotoId.toString()});
 
  if (response.statusCode == 200) {
  } else {
    throw Exception('Error al cambiar la foto de perfil: ${response.statusCode} ${response.body}');
  }
  
}
}



  

  




