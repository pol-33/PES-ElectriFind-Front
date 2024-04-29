import 'package:flutter/material.dart';

import '../../models/cars/charging_point.dart';
import '/services/charging_point_service.dart';

class BikeFavouriteChargers extends StatefulWidget {
  const BikeFavouriteChargers({super.key});

  @override
  BikeFavouriteChargersState createState() => BikeFavouriteChargersState();
}

class BikeFavouriteChargersState extends State<BikeFavouriteChargers> {
  List<ChargingPoint> _favouriteChargingPoints = [];

  void _createFavouritesList(List<ChargingPoint> chargingPoints) {
    setState(() {
      _favouriteChargingPoints = chargingPoints;
    });
  }

  _fetchFavouriteChargingPoints() async {
    List<ChargingPoint> chargingPoints = await ChargingPointService().getFavouriteChargingPoints();
    _createFavouritesList(chargingPoints);
  }

  _deleteFavouriteChargingPoint(int id) async {
    await ChargingPointService().deleteFavouriteChargingPoint(id);
    _favouriteChargingPoints.removeWhere((element) => element.id == id);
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
                  title: Text(_favouriteChargingPoints[index].address),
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