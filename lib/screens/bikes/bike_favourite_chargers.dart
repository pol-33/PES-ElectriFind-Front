import 'package:flutter/material.dart';

import '/services/bike_station_service.dart';
import '/models/bikes/bike_station.dart';
import '/components/bikes/bike_station_component.dart';

class BikeFavouriteChargers extends StatefulWidget {
  const BikeFavouriteChargers({super.key});

  @override
  BikeFavouriteChargersState createState() => BikeFavouriteChargersState();
}

class BikeFavouriteChargersState extends State<BikeFavouriteChargers> {
  List<BikeStation> _favouriteBikeStations = [];

  void _createFavouritesList(List<BikeStation> bikeStations) {
    setState(() {
      _favouriteBikeStations = bikeStations;
    });
  }

  _fetchFavouriteBikeStations() async {
    List<BikeStation> bikeStations = await BikeStationService().getFavouriteBikeStations();
    _createFavouritesList(bikeStations);
  }

  _deleteFavouriteBikeStation(int id) async {
    await BikeStationService().deleteFavouriteBikeStation(id);
    setState(() {
      _favouriteBikeStations.removeWhere((element) => element.stationId == id);
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchFavouriteBikeStations();
  }

  void _showBikeStationComponent(BuildContext context, BikeStation bikeStation) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return BikeStationComponent(
          id: bikeStation.stationId,
          isFavorite: true,
          isVisible: true, 
          direction: bikeStation.address, 
          stars: bikeStation.stars, 
          capacity: bikeStation.capacity,
          height: bikeStation.altitud,
        );
      },
    ).then((_) async {
      _fetchFavouriteBikeStations();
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
              itemCount: _favouriteBikeStations.length,
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () {
                    _showBikeStationComponent(context, _favouriteBikeStations[index]);
                  },
                  child: ListTile(
                    title: Text(_favouriteBikeStations[index].address),
                    subtitle: Text("Capacitat: ${_favouriteBikeStations[index].capacity} - Codi postal: ${_favouriteBikeStations[index].postalCode}"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        _deleteFavouriteBikeStation(_favouriteBikeStations[index].stationId);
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