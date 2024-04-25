import 'package:flutter/material.dart';

import '../../models/cars/charging_point.dart';
import '/services/charging_point_service.dart';
import '/models/cars/charging_point_info.dart';
import '/components/cars/charging_point_component.dart';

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

  _fetchFavouriteChargingPoints() async {
    List<ChargingPoint> chargingPoints = await ChargingPointService().getFavouriteChargingPoints();
    _createFavouritesList(chargingPoints);
  }

  _deleteFavouriteChargingPoint(int id) async {
    await ChargingPointService().deleteFavouriteChargingPoint(id);
    setState(() {
      _favouriteChargingPoints.removeWhere((element) => element.id == id);
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchFavouriteChargingPoints();
  }

  Future<ChargingPointInfo> _getChargingPointInfo(int id) async {
    return await ChargingPointService().getChargingPointInfo(id);
  }

  void _showChargingPointComponent(BuildContext context, ChargingPointInfo chargingPointInfo) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return ChargingPointComponent(
          id: chargingPointInfo.id,
          isFavorite: true,
          isVisible: true, 
          direction: chargingPointInfo.adress, 
          stars: chargingPointInfo.stars, 
          chargerType: chargingPointInfo.chargerType, 
          price: chargingPointInfo.price,
        );
      },
    ).then((_) async {
      _fetchFavouriteChargingPoints();
    });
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
                return InkWell(
                  onTap: () async {
                    ChargingPointInfo chargingPointInfo = await _getChargingPointInfo(_favouriteChargingPoints[index].id);
                    if (context.mounted) {
                      _showChargingPointComponent(context, chargingPointInfo);
                    }
                  },
                  child: ListTile(
                    title: Text(_favouriteChargingPoints[index].adress),
                    subtitle: Text("${_favouriteChargingPoints[index].speed} - ${_favouriteChargingPoints[index].connection}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        _deleteFavouriteChargingPoint(_favouriteChargingPoints[index].id);
                      },
                    ),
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