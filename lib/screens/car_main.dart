import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
//import 'package:electrifind/CarSelect.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

class CarMainPage extends StatefulWidget {
  const CarMainPage({super.key});

  @override
  State<CarMainPage> createState() => CarMainPageState();
}

class CarMainPageState extends State<CarMainPage> {
  String _mapStyleString = '';

  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  CameraPosition _initialCameraPosition = const CameraPosition(
    target: LatLng(41.38809501359741, 2.1125133711407837), // FIB: 41.38809501359741, 2.1125133711407837
    zoom: 14.4746,
    
  );
  
  Key _mapKey = UniqueKey();

  Future<LatLng> _getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    return LatLng(position.latitude, position.longitude);
  }

  @override
  void initState() {
    super.initState();
    rootBundle.loadString('assets/map_style.json').then((string) {
      setState(() {
        _mapStyleString = string;
      });
    });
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: GoogleMap(
        key: _mapKey,
        initialCameraPosition: _initialCameraPosition,
        style: _mapStyleString,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
        myLocationEnabled: true,
      ),
    );
  }
}
