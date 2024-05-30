import 'package:flutter/material.dart';

import '/services/charging_point_service.dart';
import '/models/cars/charging_point.dart';
import '/components/cars/charging_point_component.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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

  void _showChargingPointComponent(BuildContext context, ChargingPoint chargingPoint) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return ChargingPointComponent(
          id: chargingPoint.id,
          isFavorite: true,
          isVisible: true, 
          direction: chargingPoint.address, 
          stars: chargingPoint.stars, 
          chargerType: chargingPoint.chargerType, 
          price: chargingPoint.price,
          kw: chargingPoint.kw,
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
          Padding(
            padding: const EdgeInsets.only(top: 65.0), 
            child: Text(
              AppLocalizations.of(context)?.favouriteChargers ?? "Carregadors preferits",
              style: const TextStyle(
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
                  onTap: () {
                    _showChargingPointComponent(context, _favouriteChargingPoints[index]);
                  },
                  child: ListTile(
                    title: Text(_favouriteChargingPoints[index].address),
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