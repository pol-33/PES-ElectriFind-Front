import 'dart:async';
import 'package:electrifind/screens/bikes/select_route.dart';
import 'package:electrifind/screens/select_destination.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '/components/marker_icon_generator.dart';
import '/components/bikes/bike_station_component.dart';
import '/models/bikes/bike_station.dart';
import '/services/bike_station_service.dart';

class BikeMapPage extends StatefulWidget {
  const BikeMapPage({super.key});

  @override
  State<BikeMapPage> createState() => BikeMapPageState();
}

class BikeMapPageState extends State<BikeMapPage> {
  String _mapStyleString = '';
  List<BikeStation> _bikeStations = [];
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  List<BikeStation> _favouriteBikeStations = [];

  late GoogleMapController _controller;

  bool routeCreated = false;
  bool destinationSelected = false;
  String destination = '';

  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(41.38809501359741, 2.1125133711407837), // FIB: 41.38809501359741, 2.1125133711407837
    zoom: 14.4746,
  );

  Future<LatLng> _getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return LatLng(position.latitude, position.longitude);
  }

  Future<void> _createMarkers(List<BikeStation> bikeStations) async {

    // Create a MarkerGenerator
    final markerGenerator = MarkerGenerator(90);

    // Generate the BitmapDescriptor for the marker icon
    final icon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.electric_bike,  // Replace with your icon
      Colors.white,  // Replace with your icon color
      const Color(0xFFFDFF00),  // Replace with your circle color
      const Color(0xFF006493),  // Replace with your background color
    );
      
    setState(() {
      _markers.clear();      

      for (var i = 0; i < bikeStations.length; i++) {
        _markers.add(
          Marker(
            markerId: MarkerId(bikeStations[i].id.toString()),
            position: LatLng(bikeStations[i].latitud, bikeStations[i].longitud),
            icon: icon,
            onTap: () async {
              debugPrint('Charging point tapped: ${bikeStations[i].id}');
              BikeStation bikeStation = await _getBikeStation(bikeStations[i].id);
              debugPrint('Charging point tapped 2: ${bikeStation.id}');
              if (mounted) {
                _showBikeStationComponent(context, bikeStation);
              }
            },
          ),
        );
      }
    });
  }

  Future<BikeStation> _getBikeStation(int id) async {
    return await BikeStationService().getBikeStation(id);
  }

  _fetchFavouriteBikeStations() async {
    _favouriteBikeStations = await BikeStationService().getFavouriteBikeStations();
  }

  bool _esChargeFavorit(int id) {
    return _favouriteBikeStations.any((bikeStation) => bikeStation.id == id);
  }

  void _showBikeStationComponent(BuildContext context, BikeStation bikeStation) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return BikeStationComponent(
          id: bikeStation.id,
          isFavorite: _esChargeFavorit(bikeStation.id),
          isVisible: true, 
          direction: bikeStation.address, 
          stars: bikeStation.stars, 
          chargerType: bikeStation.chargerType, 
          price: bikeStation.price,
        );
      },
    ).then((_) async {
      _fetchFavouriteBikeStations();
    });
  }

  Future<void> _askForLocationPermission() async {
    PermissionStatus permission = await Permission.location.status;
    if (!permission.isGranted) {
      PermissionStatus newPermission = await Permission.location.request();
      if (!newPermission.isGranted) {
        // Handle the case where the user did not grant the permission
        // Go back to the previous screen
        if (!mounted) return;
        Navigator.pop(context);

        // Show a message to the user that the app needs the location permission
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Location permission'),
              content: const Text('This app needs the location permission to work properly.'),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text('Open settings'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    openAppSettings();
                  },
                ),
              ],
            );
          },
        );
      }
      else {
        _setMapLocation();
      }
    }
  }

  void _setMapLocation() async {
    _getCurrentLocation().then((LatLng position) {
      if (mounted) {
        setState(() {
          _initialCameraPosition = CameraPosition(target: position, zoom: 14.4746);
        });
        _controller.animateCamera(
          CameraUpdate.newCameraPosition(_initialCameraPosition),
        );
      }
    });
  }

  void _showSearchScreen(BuildContext context) async {
    
    final locationData = await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const SelectDestination()),
    );

    if (locationData != null) {
      destination = locationData['end_address'];
      destinationSelected = true;
      final Map<String, dynamic> location = locationData['end_location'];

      final CameraPosition cameraPosition = CameraPosition(
        target: LatLng(location['lat'], location['lng']),
        zoom: 14.0,
      );

      _controller.animateCamera(
        CameraUpdate.newCameraPosition(cameraPosition),
      );
      setState(() {
        _markers.clear();
      });
    }
  }

  void showRouteScreen(BuildContext context) async {
    final routeData = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SearchScreen(destino: destination)),
    );
    if (routeData != null) {
        _dibujarRuta(routeData);
        setState((){
          destinationSelected = false;
        });
    }
  }

  void _dibujarRuta(dynamic ruta) {
    // Procesar la respuesta del backend y extraer los puntos de la ruta 
    List<LatLng> points = [];

    if (ruta is List<dynamic>) {
      for (dynamic point in ruta) {
        if (point is List<dynamic> && point.length >= 2) {
          double lat = point[0].toDouble();
          double lng = point[1].toDouble();
          points.add(LatLng(lat, lng));
        }
      }
    }

    routeCreated = true;
    _markers.clear(); 

    // Crear una Polyline para representar la ruta
    setState(() {
      _polylines.add(Polyline(
        polylineId: const PolylineId('ruta'),
        points: points,
        color: Colors.blue,
        width: 5,
        ));
    });
  }

  @override
  void initState() {
    super.initState();
    _askForLocationPermission();
    _fetchFavouriteBikeStations();
    rootBundle.loadString('assets/map_style.json').then((string) {
      setState(() {
        _mapStyleString = string;
      });
    });
  }

  _fetchBikeStations() async {
    List<BikeStation> bikeStations = await BikeStationService().getBikeStationsLocations();
    setState(() {
      _bikeStations = bikeStations;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack (
        children: [
          GoogleMap(
            initialCameraPosition: _initialCameraPosition,
            style: _mapStyleString,
            mapToolbarEnabled: false,
            myLocationButtonEnabled: false,
            polylines: _polylines,
            onMapCreated: (GoogleMapController controller) async {
              _controller = controller;
              _setMapLocation();
              await _fetchBikeStations();
              if (!routeCreated) {
                _createMarkers(_bikeStations);
              }
            },
            myLocationEnabled: true,
            markers: _markers,
          ),
          Positioned(
            top: 50,
            left: 100,
            right: 10,
            child: ElevatedButton(
              onPressed: () {
                _showSearchScreen(context);
              },
              child: const Text('Buscar aquí'),
            ),
          ), // replace this with your actual condition     
          routeCreated 
          ? Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 32.0),
                child: ElevatedButton(
                  style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.red)),
                  onPressed: () {
                    setState((){
                      routeCreated = !routeCreated;
                      _createMarkers(_bikeStations);
                      _polylines.clear();
                    });
                  },
                  child: const Text('Cancel·lar ruta', style: TextStyle(color: Colors.white)),
                ),
              )
            )
          : Container(),
          destinationSelected 
          ? Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: 260,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10), // set the border radius
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(destination, style: const TextStyle(fontSize: 14, color: Colors.black)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.blue)),
                            onPressed: () {
                              showRouteScreen(context);
                            },
                            child: const Text('Directions', style: TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(width: 10), 
                          ElevatedButton(
                            style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.red)),
                            onPressed: () {
                              setState(() {
                                destinationSelected = !destinationSelected;
                                _createMarkers(_bikeStations);
                                _polylines.clear();
                              });
                            },
                            child: const Text('Cancel·lar', style: TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Container(),
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 25.0),
        child: FloatingActionButton(
          onPressed: _setMapLocation,
          child: const Icon(Icons.location_on),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.miniStartFloat,
    );
  }
}

