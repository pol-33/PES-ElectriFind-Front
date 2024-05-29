import 'dart:convert';
import 'package:electrifind/services/session_service.dart';
import 'package:electrifind/services/authentication_service.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:path/path.dart';

class BaseService {
  final String _baseUrl = 'http://10.0.2.2:8080/api';   // Uncomment this if you are using an Android emulator
  // final String _baseUrl = 'http://localhost:8080/api';    // Uncomment this if you are using an iOS emulator
  // final String _baseUrl = 'http://nattech.fib.upc.edu:40440/api';
  // final String _baseUrl = 'http://nattech.fib.upc.edu:40330/api';

  Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    try {
      return await _retryOn401(() async {
        String uri = _baseUrl + endpoint;
        String token = await SessionService.getAuthToken();
        return await http.post(
          Uri.parse(uri),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        );
      });
    } on Exception catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  Future<http.Response> postForm(String endpoint, Map<String, String> fields) async {
  try {
    return await _retryOn401(() async {
      String uri = _baseUrl + endpoint;
      String token = await SessionService.getAuthToken();
      return await http.post(
        Uri.parse(uri),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Bearer $token',
        },
        body: fields,
      );
    });
  } on Exception catch (e) {
    throw Exception('Network Error: $e');
  }
}


  Future<http.Response> get(String endpoint) async {
    try {
      return await _retryOn401(() async {
        String uri = _baseUrl + endpoint;
        String token = await SessionService.getAuthToken();
        return await http.get(
          Uri.parse(uri),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      });
    } on Exception catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  Future<http.Response> delete(String endpoint) async {
    try {
      return await _retryOn401(() async {
        String uri = _baseUrl + endpoint;
        String token = await SessionService.getAuthToken();
        return await http.delete(
          Uri.parse(uri),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      });
    } on Exception catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  Future<http.Response> put(String endpoint, Map<String, String> body) async {
    try {
      return await _retryOn401(() async {
        String uri = _baseUrl + endpoint;
        String token = await SessionService.getAuthToken();
        return await http.put(
          Uri.parse(uri),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode(body),
        );
      });
    } on Exception catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  Future<http.Response> getConditional(String endpoint, String a, String b) async {
    try {
      return await _retryOn401(() async {
        String uri = _baseUrl + endpoint;
        String token = await SessionService.getAuthToken();
        return await http.get(
          Uri.parse(uri),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
            a: b,
          },
        );
      });
    } on Exception catch (e) {
      throw Exception('Network Error: $e');
    }
  }

  Future<http.StreamedResponse> multipartPost(String endpoint, Map<String, String> fields, File? file) async {
    String uri = _baseUrl + endpoint;
    String token = await SessionService.getAuthToken();

    var request = http.MultipartRequest('POST', Uri.parse(uri))
      ..headers['Authorization'] = 'Bearer $token';

    fields.forEach((key, value) {
      request.fields[key] = value;
    });

    if (file != null) {
      request.files.add(await http.MultipartFile.fromPath('picture', file.path, filename: basename(file.path)));
    }

    return await request.send();
  }

  Future<http.Response> _retryOn401(Future<http.Response> Function() request) async {
    http.Response response = await request();
    if (response.statusCode == 401) {
      await AuthenticationService().refreshToken();
      response = await request();
    }
    return response;
  }
}
