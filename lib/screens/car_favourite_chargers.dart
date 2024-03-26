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

  List<ChargingPoint> parseFavouriteChargingPoints(String responseBody) {
    final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
    return parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
  }

  _fetchFavouriteChargingPoints() async {
    try {
      BaseService baseService = BaseService();
      http.Response response = await baseService.get('/charging_points/all/');
      String jsonResponsePre = response.body;
      List<ChargingPoint> chargingPoints = parseFavouriteChargingPoints(jsonResponsePre);
      _createFavouritesList(chargingPoints);
    } on Exception catch (e) {
      debugPrint('Error fetching favourite charging points: $e');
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
                  title: Text('Charger ${index + 1}'),
                  subtitle: const Text('Location'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      // Implement delete functionality here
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