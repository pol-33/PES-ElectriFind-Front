import 'dart:convert';
import 'package:electrifind/services/base_service.dart';

class GameService extends BaseService {
  
  Future<Map<String, dynamic>> getNewSudoku() async {
    final response = await super.get('/sudoku/new_sudoku/');

    if (response.statusCode == 200) {
      Map<String, dynamic> data = json.decode(response.body);
      return data;
    } else {
      throw Exception('Error al cargar el sudoku');
    }
  }

}
