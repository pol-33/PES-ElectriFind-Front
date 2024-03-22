import 'dart:async';
import 'select_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '/components/marker_icon_generator.dart';

class CarMapPage extends StatefulWidget {
  const CarMapPage({super.key});

  @override
  State<CarMapPage> createState() => CarMapPageState();
}

class CarMapPageState extends State<CarMapPage> {
  String _mapStyleString = '';
  Key _mapKey = UniqueKey();
  final Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(41.38809501359741, 2.1125133711407837), // FIB: 41.38809501359741, 2.1125133711407837
    zoom: 14.4746,
  );

  Future<LatLng> _getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return LatLng(position.latitude, position.longitude);
  }

  Future<void> _createMarkers(List<LatLng> positions) async {
    _markers.clear();

    // Create a MarkerGenerator
    final markerGenerator = MarkerGenerator(100);

    // Generate the BitmapDescriptor for the marker icon
    final icon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.electric_car,  // Replace with your icon
      Colors.white,  // Replace with your icon color
      Colors.blue,  // Replace with your circle color
      Colors.red,  // Replace with your background color
    );

    for (var i = 0; i < positions.length; i++) {
      _markers.add(
        Marker(
          markerId: MarkerId(i.toString()),
          position: positions[i],
          icon: icon,
          onTap: () {
            // Code to show the charger's info goes here
          },
        ),
      );
    }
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
      setState(() {
        _initialCameraPosition = CameraPosition(
          target: position,
          zoom: 14.4746,
        );
        _mapKey = UniqueKey();
      });
    });
  }

  void _showSearchScreen(BuildContext context) async {
    final ruta = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SearchScreen()),
    );

    if (ruta != null) {
        print("PROBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA");
        _dibujarRuta(ruta);
    }
  }

  void _dibujarRuta(dynamic ruta) {
    // Procesar la respuesta del backend y extraer los puntos de la ruta
            print("PROBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA2");

    final List<LatLng> points = [];
    final steps = ruta['legs'][0]['steps'];
    for (var step in steps) {
      points.add(LatLng(step['start_location']['lat'], step['start_location']['lng']));
      points.add(LatLng(step['end_location']['lat'], step['end_location']['lng']));
    }

    // Crear una Polyline para representar la ruta
    setState(() {
    _polylines.add(Polyline(
      polylineId: PolylineId('ruta'),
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
    rootBundle.loadString('assets/map_style.json').then((string) {
      setState(() {
        _mapStyleString = string;
      });
    });
    _setMapLocation();
    _createMarkers([
      const LatLng(41.38809501359741, 2.1125133711407837),
      const LatLng(41.382357607512425, 2.123443038300879),
      // Add more positions here
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack (
        children: [
          GoogleMap(
          key: _mapKey,
          initialCameraPosition: _initialCameraPosition,
          style: _mapStyleString,
          mapToolbarEnabled: false,
          onMapCreated: (GoogleMapController controller) {
            _controller.complete(controller);
          },
          myLocationEnabled: true,
          markers: _markers,
          polylines: _polylines,
        ),

          
        Positioned (
            top:50,
            left: 10,
            right: 10,
            child: ElevatedButton(
              onPressed: () {
                _showSearchScreen(context);
              },
              child: Text('Buscar aqui'),
            )
          ),
        ],
      ),
    );
  }
}
