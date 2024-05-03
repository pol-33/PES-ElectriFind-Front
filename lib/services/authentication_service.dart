
import 'dart:convert';
import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/services/session_service.dart';
import 'package:http/http.dart';

class AuthenticationService extends BaseService {
  Future<bool> loginUser(
      String email,
      String password)
  async {
    Map<String,String> loginData = {
      'email': email,
      'password': password,
    };

    Response response = await super.post('/users/login/', loginData);

    if (response.statusCode == 200) {
      var jsonBody = jsonDecode(response.body);
      String token = jsonBody['access'];
      String refreshToken = jsonBody['refresh'];
      SessionService.setTokens(token, refreshToken);
      return true;
    } else {
      throw Exception('Wrong email or password');
    }
  }

  Future<bool> registerUser(
      String username,
      String email,
      String password)
  async {
    Map<String, String> registrationData = {
      'email': email,
      'name': username,
      'password': password,
    };

    Response response = await super.post('/users/register/', registrationData);

    if (response.statusCode == 200) {
      loginUser(email, password);
      return true;
    } else {
      throw Exception('Invalid credentials');
    }
  }

  Future<bool> logoutUser() async{
    Response response = await super.post('/users/logout/', {});
    
    if (response.statusCode == 200) {
      SessionService.deleteTokens();
      return true;
    } else {
      throw Exception('Logout Error');
    }
  }
}