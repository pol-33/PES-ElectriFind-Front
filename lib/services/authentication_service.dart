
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

    Response response = await super.post('/users/login/', loginData, headers: {});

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

    Response response = await super.post('/users/register/', registrationData, headers: {});

    if (response.statusCode == 200) {
      loginUser(email, password);
      return true;
    } else {
      throw Exception('Invalid credentials');
    }
  }

  Future<bool> logoutUser() async {
    //Response response = await super.post('/users/logout/', {});
    
    SessionService.deleteTokens();
    //if (response.statusCode == 200) {
      return true;
    /*} else {
      throw Exception('Logout Error');
    }*/
  }
  
  Future<bool> changePassword(
      //String username,
      String password,
      String newPassword)
  async {
    Map<String, String> registrationData = {
      //'name': username,
      'password': password,
      'newPassword': newPassword,
    };
    //canviar el path de register
    Response response = await super.post('/users/changePassword/', registrationData, headers: {});

    if (response.statusCode == 204) {
      //aqui ns que hauria de posar
      return true;
    } else {
      throw Exception('Invalid credentials');
    }
  }

  Future<bool> changeName(
      //String username,
      String name)
  async {
    Map<String, String> registrationData = {
      'name': name,
      'extra': ' '
    };
    
    Response response = await super.post('/users/editProfile/', registrationData, headers: {});

    if (response.statusCode == 204) {
      //aqui ns que hauria de posar
      
      return true;
    } else {
      
      throw Exception('Invalid credentials');
    }
  }

  Future<bool> refreshToken() async {
    String? refreshToken = await SessionService.getRefreshToken();
    if (refreshToken == null) {
      //throw Exception('Refresh token not found');
      return false;
    }

    Map<String, String> refreshData = {
      'refresh': refreshToken,
    };

    try {
      Response response = await super.post('/users/login/refresh/', refreshData, headers: {});

      if (response.statusCode == 200) {
        var jsonBody = jsonDecode(response.body);
        String newToken = jsonBody['access'];

        if (newToken == null) {
          return false;
        }
        SessionService.setTokens(newToken, refreshToken);
        return true;
      } else {
        throw Exception('Failed to refresh token');
      }
    } catch (e) {
      // If an exception was thrown, the server is not running
      return false;
    }
  }

  Future<bool> forgotPassword(
      //String username,
      String code,
      String newPassword)
  async {
    Map<String, String> registrationData = {
      //'name': username,
      'code': code,
      'new': newPassword,
    };
    //canviar el path de register
    Response response = await super.post('/users/forgotPassword/', registrationData, headers: {});

    if (response.statusCode == 204) {
      //aqui ns que hauria de posar
      return true;
    } else {
      throw Exception('Invalid credentials');
    }
  }
}