import 'dart:async';
import 'dart:ffi';
import '../models/charging_point_info.dart';
import 'select_route.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '/components/marker_icon_generator.dart';
import '/components/charging_point_component.dart';
import '/models/charging_point.dart';
import '/services/base_service.dart';
import '/services/charging_point_service.dart';

class CarMapPage extends StatefulWidget {
  const CarMapPage({super.key});

  @override
  State<CarMapPage> createState() => CarMapPageState();
}

class CarMapPageState extends State<CarMapPage> {
  String _mapStyleString = '';
  List<ChargingPoint> _chargingPoints = [];
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  List<ChargingPoint> _favouriteChargingPoints = [];

  late GoogleMapController _controller;

  bool routeCreated = false;

  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(41.38809501359741, 2.1125133711407837), // FIB: 41.38809501359741, 2.1125133711407837
    zoom: 14.4746,
  );

  Future<LatLng> _getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return LatLng(position.latitude, position.longitude);
  }

  Future<void> _createMarkers(List<ChargingPoint> chargingPoints) async {

    // Create a MarkerGenerator
    final markerGenerator = MarkerGenerator(90);

    // Generate the BitmapDescriptor for the marker icon
    final icon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.electric_car,  // Replace with your icon
      Colors.white,  // Replace with your icon color
      const Color(0xFFFDFF00),  // Replace with your circle color
      const Color(0xFF006493),  // Replace with your background color
    );
      
    setState(() {
      _markers.clear();      

      for (var i = 0; i < chargingPoints.length; i++) {
        _markers.add(
          Marker(
            markerId: MarkerId(chargingPoints[i].id.toString()),
            position: LatLng(chargingPoints[i].latitud, chargingPoints[i].longitud),
            icon: icon,
            onTap: () async {
              //ChargingPointService chargingPointService = ChargingPointService();
              debugPrint('Charging point tapped: ${chargingPoints[i].id}');
              //ChargingPointInfo chargingPointInfo = chargingPointService.getChargingPointInfo(chargingPoints[i].id);
              ChargingPointInfo chargingPointInfo = await _getChargingPointInfo(chargingPoints[i].id);
              debugPrint('Charging point tapped 2: ${chargingPointInfo.id}');
              if (mounted) {
                _showChargingPointComponent(context, chargingPointInfo);
              }
            },
          ),
        );
      }
    });
  }

  Future<ChargingPointInfo> _getChargingPointInfo(int id) async {
    //ChargingPointService chargingPointService = ChargingPointService();
    //return await chargingPointService.getChargingPointInfo(id);
    BaseService baseService = BaseService();
    http.Response response = await baseService.get('/charging_points/info/$id');
    if (response.statusCode == 200) {
      String jsonResponsePre = jsonDecode(response.body);
      var jsonResponse = jsonDecode(jsonResponsePre);
      ChargingPointInfo chargingPoints = ChargingPointInfo.fromJson(jsonResponse);
      return chargingPoints;
    } else {
      throw Exception('Unable to load charging point data${response.statusCode}');
    }
  }

  List<ChargingPoint> _parseFavouriteChargingPoints(String responseBody) {
    final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
    return parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
  }

  _fetchFavouriteChargingPoints() async {
    try {
      BaseService baseService = BaseService();
      http.Response response = await baseService.get('/charging_points/fav_all/');
      String jsonResponsePre = jsonDecode(response.body);
      List<ChargingPoint> chargingPoints = _parseFavouriteChargingPoints(jsonResponsePre);
      setState(() {
        _favouriteChargingPoints = chargingPoints;
      });
    } on Exception catch (e) {
      debugPrint('Error fetching favourite charging points: $e');
    }
  }

  bool _esChargeFavorit(int id) {
    return _favouriteChargingPoints.any((chargingPoint) => chargingPoint.id == id);
  }

  void _showChargingPointComponent(BuildContext context, ChargingPointInfo chargingPointInfo) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return ChargingPointComponent(
          id: chargingPointInfo.id,
          isFavorite: _esChargeFavorit(chargingPointInfo.id),
          isVisible: true, 
          direction: chargingPointInfo.adress, 
          stars: chargingPointInfo.stars, 
          chargerType: chargingPointInfo.chargerType, 
          price: chargingPointInfo.price,
        );
      },
    );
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
    final ruta = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SearchScreen()),
    );

    if (ruta != null) {
        setState(() {
          _dibujarRuta(ruta);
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
    _fetchFavouriteChargingPoints();
    rootBundle.loadString('assets/map_style.json').then((string) {
      setState(() {
        _mapStyleString = string;
      });
    });
  }

  List<ChargingPoint> _parseChargingPoints(String responseBody) {
    final parsed = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
    return parsed.map<ChargingPoint>((json) => ChargingPoint.fromJson(json)).toList();
  }

  _fetchChargingPoints() async {
    try {
      BaseService baseService = BaseService();
      http.Response response = await baseService.get('/charging_points/all/');
      String jsonResponsePre = jsonDecode(response.body);
      List<ChargingPoint> chargingPoints = _parseChargingPoints(jsonResponsePre);
      setState(() {
        _chargingPoints = chargingPoints;
      });
    } on Exception catch (e) {
      debugPrint('Error fetching charging points: $e');
    }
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
              await _fetchChargingPoints();
              if (!routeCreated) {
                _createMarkers(_chargingPoints);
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
                      _createMarkers(_chargingPoints);
                      _polylines.clear();
                    });
                  },
                  child: const Text('Cancel·lar ruta', style: TextStyle(color: Colors.white)),
                ),
              )
            )
          : Container() // render an empty container when isVisible is false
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

