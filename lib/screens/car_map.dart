import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '/components/marker_icon_generator.dart';
import '/components/charging_point_component.dart';

class CarMapPage extends StatefulWidget {
  const CarMapPage({super.key});

  @override
  State<CarMapPage> createState() => CarMapPageState();
}

class CarMapPageState extends State<CarMapPage> {
  String _mapStyleString = '';
  Key _mapKey = UniqueKey();
  final Set<Marker> _markers = {};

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
            _showChargingPoint(context);
          },
        ),
      );
    }
  }

  void _showChargingPoint(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return const ChargingPoint(isVisible: true, direction: 'Street X', stars: 5, chargerType: 'Type X', price: 30.5,); // Replace with your charging point component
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
      setState(() {
        _initialCameraPosition = CameraPosition(
          target: position,
          zoom: 14.4746,
        );
        _mapKey = UniqueKey();
      });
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
      body: GoogleMap(
        key: _mapKey,
        initialCameraPosition: _initialCameraPosition,
        style: _mapStyleString,
        mapToolbarEnabled: false,
        myLocationButtonEnabled: false,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
        myLocationEnabled: true,
        markers: _markers,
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
