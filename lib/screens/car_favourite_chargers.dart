import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '/models/charging_point.dart';
import '/services/base_service.dart';

class CarFavouriteChargers extends StatefulWidget {
  const CarFavouriteChargers({super.key});

  @override
  CarFavouriteChargersState createState() => CarFavouriteChargersState();
}

class CarFavouriteChargersState extends State<CarFavouriteChargers> {
  List<ChargingPoint> _favouriteChargingPoints = [];

  void _createFavouritesList(List<ChargingPoint> chargingPoints) {
    setState(() {
      _favouriteChargingPoints = chargingPoints;
    });
  }

  List<ChargingPoint> _parseFavouriteChargingPoints(String responseBody) {
    final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
    return parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
  }

  _fetchFavouriteChargingPoints() async {
    try {
      BaseService baseService = BaseService();
      //http.Response response = await baseService.get('/charging_points/fav_all/');
      http.Response response = await baseService.get('/charging_points/all/');
      String jsonResponsePre = jsonDecode(response.body);
      List<ChargingPoint> chargingPoints = _parseFavouriteChargingPoints(jsonResponsePre);

      // For testing purposes
      chargingPoints.removeRange(0, 995);
      chargingPoints.add(
        ChargingPoint(
          id: 0,
          adress: 'charger adress (testing purposes)',
          speed: 'speed Molt ràpid',
          connection: 'Tipus 2',
          isVisible: true, stars: 4, chargerType: '', price: 10.0, latitud: 41.38809501359741, longitud: 2.1125133711407837, direction: '', kw: 10, provinence: '', municipi: '', muncode: '',
        ),
      );
      _createFavouritesList(chargingPoints);
    } on Exception catch (e) {
      throw Exception('Error fetching favourite charging points: $e');
    }
  }

  _deleteFavouriteChargingPoint(int id) async {
    try {
      BaseService baseService = BaseService();
      http.Response response = await baseService.post('/charging_points/fav_delete/', {'id': id.toString()});
      if (response.statusCode == 200) {
        setState(() {
          _favouriteChargingPoints.removeWhere((element) => element.id == id);
        });
      }
    } on Exception catch (e) {
      debugPrint('Error deleting favourite charging point: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchFavouriteChargingPoints();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 65.0), // Add 50 pixels of padding at the top
            child: Text(
              'Favourite Chargers',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 20.0),
              itemCount: _favouriteChargingPoints.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(_favouriteChargingPoints[index].adress),
                  subtitle: Text("${_favouriteChargingPoints[index].speed} - ${_favouriteChargingPoints[index].connection}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      _deleteFavouriteChargingPoint(_favouriteChargingPoints[index].id);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}