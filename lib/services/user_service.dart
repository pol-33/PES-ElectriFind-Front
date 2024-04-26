
import 'dart:convert';

import 'package:electrifind/services/base_service.dart';
import 'package:http/http.dart';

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

  
}