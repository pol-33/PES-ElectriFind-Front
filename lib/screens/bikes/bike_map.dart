import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:math';

import 'package:electrifind/components/bikes/bike_stations_filter_menu.dart';
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/models/air_station.dart';
import 'package:electrifind/screens/bikes/search_screen_bikes.dart';
import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/services/route_service.dart';
import 'package:electrifind/services/third_party_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import 'package:confetti/confetti.dart';

import 'package:electrifind/services/user_service.dart';
import 'package:electrifind/models/user.dart';

import '/components/marker_icon_generator.dart';
import '/components/bikes/bike_station_component.dart';
import '/models/bikes/bike_station.dart';
import '/services/bike_station_service.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BikeMapPage extends StatefulWidget {
  final List<String>? directRoute;
  const BikeMapPage(this.directRoute, {super.key});

  @override
  State<BikeMapPage> createState() => BikeMapPageState();
}

class BikeMapPageState extends State<BikeMapPage> {
  String _mapStyleString = '';
  List<BikeStation> _bikeStations = [];
  List<AirStation> _airStations = [];
  Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  List<BikeStation> _favouriteBikeStations = [];

  List<dynamic> route = [];

  List<LatLng> _pointsCovered = [];
  List<LatLng> _pointsToCover = [];

  Map<String, dynamic> origenRuta = {};
  Map<String, dynamic> destiRuta = {};

  late GoogleMapController _controller;
  Key _mapKey = UniqueKey();
  late ConfettiController _confettiController;
  late String keyApi;

  final TextEditingController destinoController = TextEditingController();

  bool routeCreated = false;
  bool destinationSelected = false;
  bool showButtonInici = true;
  bool showArrivalButton = false;

  String destination = '';
  String origin = '';
  String origen = '';
  String desti = '';
  int minInicials = 0;
  int minFinals = 0;
  int temps = 0;
  int minMitj = 0;
  String t1 = "", t2 = "", t3 = "";
  final FocusNode _focusNodeDesti = FocusNode();

  int filterPreviousMinHeight = 0;
  int filterPreviousMaxHeight = 200;
  int filterPreviousStars = 0;
  String? filterPreviousChargerType;
  int filterPreviousMinCapacity = 1;

  Timer? _locationUpdateTimer;

  late User user;
  String action = ' ';
  int puntsGuanyats = 0;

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
            markerId: MarkerId(bikeStations[i].stationId.toString()),
            position: LatLng(bikeStations[i].latitud, bikeStations[i].longitud),
            icon: icon,
            onTap: () {
              _showBikeStationComponent(context, bikeStations[i]);
            },
          ),
        );
      }
    });
  }

  Future<void> _createMarkersAir(List<AirStation> airStations) async {

    // Create a MarkerGenerator
    final markerGenerator = MarkerGenerator(90);

    // Generate the BitmapDescriptor for the marker icon
    final icon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.cloud,  // Replace with your icon
      Colors.white,  // Replace with your icon color
      const Color.fromARGB(255, 255, 0, 0),  // Replace with your circle color
      const Color.fromARGB(255, 0, 147, 20),  // Replace with your background color
    );
      
    setState(() {     

      for (var i = 0; i < airStations.length; i++) {
        _markers.add(
          Marker(
            markerId: MarkerId(airStations[i].latitud.toString() + airStations[i].longitud.toString()),
            position: LatLng(airStations[i].latitud, airStations[i].longitud),
            icon: icon,
            onTap: () {
              _showAirStationIca(airStations[i], context);
            },
          ),
        );
      }
    });
  }

  _fetchFavouriteBikeStations() async {
    _favouriteBikeStations = await BikeStationService().getFavouriteBikeStations();
  }

  bool _esChargeFavorit(int stationId) {
    return _favouriteBikeStations.any((bikeStation) => bikeStation.stationId == stationId);
  }

  void _showBikeStationComponent(BuildContext context, BikeStation bikeStation) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return BikeStationComponent(
          isFavorite: _esChargeFavorit(bikeStation.stationId),
          isVisible: true,
          bikeStation: bikeStation,
        );
      },
    ).then((_) async {
      _fetchFavouriteBikeStations();
    });
  }
  void _showAirStationIca(AirStation airStation, BuildContext context) {
    showModalBottomSheet(
      backgroundColor: const Color.fromARGB(255, 33, 33, 33),
      context: context,
      builder: (context) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              ListTile(
                title: Text(
                  'ICA = ${airStation.ica.toString()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            ]
          )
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
              title: Text(AppLocalizations.of(context)?.locationPermissionTitle ?? "Permís de ubicació"),
              content:  Text(AppLocalizations.of(context)?.locationPermissionContent ?? "Aquesta aplicació necessita el permís d'ubicació per funcionar correctament."),
              actions: <Widget>[
                TextButton(
                  child: Text(AppLocalizations.of(context)?.ok ?? 'OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text(AppLocalizations.of(context)?.locationPermissionOpenSettingsButton ?? "Obre la configuració"),
                  onPressed: () {
                    Navigator.of(context).pop();
                    openAppSettings();
                  },
                ),
              ],
            );
          },
        );
      } else {
        setState(() {
          _mapKey = UniqueKey();
        });
      }
    }
  }

  void _setMapLocation() async {
    _getCurrentLocation().then((LatLng position) {
      if (mounted) {
        setState(() {
          _initialCameraPosition = CameraPosition(target: position, zoom: 14.4746);
        });
        if (!destinationSelected){
          _controller.animateCamera(
            CameraUpdate.newCameraPosition(_initialCameraPosition),
          );
        }
      }
    });
  }

  void _showSearchScreen(locationData){

    if (locationData != null) {
      destination = locationData['name'];
      destinationSelected = true;
      final Map<String, dynamic> location = locationData['location'];

      final CameraPosition cameraPosition = CameraPosition(
        target: LatLng(location['lat'], location['lng']),
        zoom: 17.0,
      );

      _controller.animateCamera(
        CameraUpdate.newCameraPosition(cameraPosition),
      );

      setState((){
        _markers.add(
          Marker(
            markerId: MarkerId(destination),
            position: LatLng(location['lat'], location['lng']),
            icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          ),
        );
      });
    }
  }

  double haversine(double lat1, double lon1, double lat2, double lon2) {
    double R = 6371; // Radio de la Tierra en kilómetros
    double dLat = _toRadians(lat2 - lat1);
    double dLon = _toRadians(lon2 - lon1);
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  // Función para convertir grados a radianes
  double _toRadians(double degrees) {
    return degrees * pi / 180;
  }

  int calculateContamination(double lat, double lng){
    // Calcular distancias y pesos
    List<double> distancias = _airStations.map((estacion) =>
        haversine(lat, lng, estacion.latitud, estacion.longitud)).toList();
    List<double> pesos = distancias.map((distancia) => 1 / distancia).toList();

    // Calcular el ICA ponderado
    double icaPunto = 0;
    double sumaPesos = 0;

    for (int i = 0; i < _airStations.length; i++) {
      icaPunto += _airStations[i].ica * pesos[i];
      sumaPesos += pesos[i];
    }

    icaPunto /= sumaPesos;
    
    return icaPunto.toInt();
  }

  void showRouteScreen(BuildContext context) async {
    route = [];
    _pointsCovered = [];
    _pointsToCover = [];
    origenRuta = {};
    destiRuta = {};
    _polylines.clear();

    final routeData = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SearchScreenBikes(destino: destination)),
    );

    if (routeData != null) {
      setState((){
        destinationSelected = false;
        _processRoutesData(routeData);
      });

      // Unfocus the text field
      FocusScope.of(context).unfocus();  // Add this line
      _focusNodeDesti.unfocus();  // Add this line

      int contaminacio = calculateContamination(destiRuta['lat'], destiRuta['lng']);
      if(contaminacio < 50){
      }
      else if(contaminacio < 100){
        setState((){
          mostrarPopup(context, AppLocalizations.of(context)?.contaminationAcceptableMessage(contaminacio) ?? 'Vigila, el teu destí te un index de contaminació del aire aproximat de $contaminacio, considerat acceptable però pot ser un risc per a grups sensibles');
        });
      }
      else if(contaminacio < 150){
        setState((){
          mostrarPopup(context, AppLocalizations.of(context)?.contaminationSensitiveMessage(contaminacio) ??'Vigila, el teu destí te un index de contaminació del aire aproximat de $contaminacio, per sobre del límit considerat acceptable, i és perjudicial per a grups sensibles');
        });
      }
      else{
        setState((){
          mostrarPopup(context, AppLocalizations.of(context)?.contaminationUnsafeMessage(contaminacio) ??'Vigila, el teu destí te un index de contaminació del aire aproximat de $contaminacio, per sobre del límit considerat segur, i és perjudicial per a la salut');
        });
      }
    }
  }

  int extractDuration(String duration) {
    List<String> lst = duration.split(' ');
    String st = lst[0];
    return int.parse(st);
  }
   
  void _processRoutesData(Map<String, dynamic> routesData) {

    List<String> keys = ['route_to_origin_station', 'route_between_stations', 'route_from_destination_station'];
    BikeStation originStation;
    BikeStation destinationStation;

    t1 = routesData['route_to_origin_station']['duration'];
    t3 = routesData['route_from_destination_station']['duration'];
    t2 = routesData['route_between_stations']['duration'];

    int it1 = extractDuration(t1);
    int it2 = extractDuration(t2);
    int it3 = extractDuration(t3);
    
    temps = it3 + it2 + it1;
    origin = routesData['route_to_origin_station']['start_address'];


    if (temps < 20) {
      action = "rute_bike_short";
      puntsGuanyats = 1;
    } else if (temps >= 20 && temps <= 60) {
      action = "rute_bike_medium";
      puntsGuanyats = 3;
    } else if (temps > 60) {
      action = "rute_bike_long";
      puntsGuanyats = 5;
    }

    if (temps < 20) {
      action = "rute_bike_short";
      puntsGuanyats = 1;
    } else if (temps >= 20 && temps <= 60) {
      action = "rute_bike_medium";
      puntsGuanyats = 3;
    } else if (temps > 60) {
      action = "rute_bike_long";
      puntsGuanyats = 5;
    }

    for (String key in keys) {
      if (routesData.containsKey(key)) {
        String mode = routesData[key]['mode'];
        Color c = mode == 'walking' ? Colors.purple : Colors.blue;
        route = routesData[key]['points'];
  
        if (routesData.containsKey('origin_station') && routesData.containsKey('destination_station')) {
          originStation = BikeStation.fromJson(routesData['origin_station']);
          origen = originStation.address;

          destinationStation = BikeStation.fromJson(routesData['destination_station']);
          desti = destinationStation.address;

          origenRuta = {
            'lat': routesData['route_to_origin_station']['start_location']['lat'],
            'lng': routesData['route_to_origin_station']['start_location']['lng'],
          };

          destiRuta = {
            'lat': routesData['route_from_destination_station']['end_location']['lat'],
            'lng': routesData['route_from_destination_station']['end_location']['lng'],
          };


          _drawRoute(route, c, originStation, destinationStation);
   
        }
      }      
    }
  
    setState(() {
      routeCreated = true;
    });
  }

    List<LatLng> _extractPointsFromRoute(List<dynamic> route) {
    List<LatLng> points = [];

    for (dynamic point in route) {
      if (point is List<dynamic> && point.length >= 2) {
        double lat = point[0].toDouble();
        double lng = point[1].toDouble();
        points.add(LatLng(lat, lng));
      }
    }
    return points;
  }

  Future<void> _drawRoute(List route, Color c, BikeStation origin, BikeStation destination) async {
    List<LatLng> points = _extractPointsFromRoute(route);

    _pointsToCover.addAll(points);
    
    final markerGenerator = MarkerGenerator(90);

    _markers = {
      Marker(
        markerId: MarkerId(origin.stationId.toString()),
        position: LatLng(origin.latitud, origin.longitud),
        icon: await markerGenerator.createBitmapDescriptorFromIconData(
          Icons.electric_bike,  
          Colors.white,  
          const Color(0xFF00FF11),  
          const Color(0xFF006493),  
        ),
        onTap: () {
          _showBikeStationComponent(context, origin);
        },
      ),
      Marker(
        markerId: MarkerId(destination.stationId.toString()),
        position: LatLng(destination.latitud, destination.longitud),
        icon: await markerGenerator.createBitmapDescriptorFromIconData(
          Icons.electric_bike,  
          Colors.white,  
          const Color(0xFFFF0D00),  
          const Color(0xFF006493),  
        ),
        onTap:() {
          _showBikeStationComponent(context, destination);
        },
      ),
      Marker(
          markerId: const MarkerId('origenRuta'),
          position: LatLng(origenRuta['lat'], origenRuta['lng']),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
        Marker(
          markerId: const MarkerId('destiRuta'),
          position: LatLng(destiRuta['lat'], destiRuta['lng']),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        ),
      };

    setState(() {
      _polylines.add(Polyline(
        polylineId: PolylineId('ruta_${route.hashCode}'),
        points: points,
        color: c,
        width: 5,
      ));
    });
  }

  double _distanceBetween(LatLng point1, LatLng point2) {
    double dx = point2.latitude - point1.latitude;
    double dy = point2.longitude - point1.longitude;

    return math.sqrt(dx * dx + dy * dy);
  }

  LatLng _findClosestPointOnRoute(LatLng currentPosition, List<LatLng> pointsToCover) {

    LatLng closestPoint = const LatLng(double.infinity, double.infinity);
    double closestDistance = double.infinity;

    for (LatLng point in pointsToCover) {
      double distance = _distanceBetween(currentPosition, point);
      if (distance < closestDistance) {
        closestPoint = point;
        closestDistance = distance;
      }
    }

    return closestPoint;
  }

  Future<void> _updateCurrentPosition() async {

    LatLng currentPosition = await _getCurrentLocation();

    LatLng closestPoint = _findClosestPointOnRoute(currentPosition, _pointsToCover);

    int closestPointIndex = _pointsToCover.indexOf(closestPoint);

    _pointsCovered.addAll(_pointsToCover.getRange(0, closestPointIndex + 1));

    _pointsToCover.removeRange(0, closestPointIndex);

    if (_pointsToCover.length <= 3) {
      showArrivalButton = true;
    }
    
    // Actualiza las polilíneas en el mapa
    _updatePolylines(); 

  }

  void _updatePolylines() {

    setState(() {     
      _polylines.add(Polyline(
        polylineId: const PolylineId('ruta_recorrida'),
        points: _pointsCovered,
        color: Colors.orange,
        width: 5,
      ));
    });
  }


  @override
  void initState() {
    super.initState();
    _fetchUserInfo();
    _confettiController = ConfettiController(duration: const Duration(seconds: 5));
    _askForLocationPermission();
    _fetchFavouriteBikeStations();
    rootBundle.loadString('assets/map_style.json').then((string) {
      setState(() {
        _mapStyleString = string;
      });
    });
    dotenv.load().then((value) {
      setState(() {
        keyApi = dotenv.env['GOOGLE_MAPS_API_KEY']!;
      });
      if(widget.directRoute != null){
        directRoute();
      }
    });
  }

  directRoute() async{
    BaseService bS = BaseService();
    
    http.Response response = await bS.get('/routesBikes/get_route_bikes/?origin=${widget.directRoute?[0]}&destination=${widget.directRoute?[1]}&apiKey=$keyApi');

    if (response.statusCode == 200) {
      final Map<String, dynamic> responseData = jsonDecode(response.body);
      
      List<String> keys = [
        'origin_station',
        'destination_station',
        'route_to_origin_station',
        'route_between_stations',
        'route_from_destination_station',
      ];

      Map<String, dynamic> routesData = {};

      if (keys.every((key) => responseData.containsKey(key))) {
        for (String key in keys) {
          routesData[key] = responseData[key];
        }

        if (mounted) {
          setState((){
            destinationSelected = false;
            _processRoutesData(routesData);
          });
          int contaminacio = calculateContamination(destiRuta['lat'], destiRuta['lng']);
          if(contaminacio < 50){
          }
          else if(contaminacio < 100){
            setState((){
              mostrarPopup(context, 'Vigila, el teu destí te un index de contaminació del aire aproximat de $contaminacio, considerat acceptable però pot ser un risc per a grups sensibles');
            });
          }
          else if(contaminacio < 150){
            setState((){
              mostrarPopup(context, 'Vigila, el teu destí te un index de contaminació del aire aproximat de $contaminacio, per sobre del límit considerat acceptable, i és perjudicial per a grups sensibles');
            });
          }
          else{
            setState((){
              mostrarPopup(context, 'Vigila, el teu destí te un index de contaminació del aire aproximat de $contaminacio, per sobre del límit considerat segur, i és perjudicial per a la salut');
            });
          }
        }
      } 
      else {
        if (mounted) {
          setState(() {
            mostrarPopup(context, 'No se ha podido obtener la ruta');
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          mostrarPopup(context, 'Error al conectar con el servidor');
        });
      }
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  _fetchBikeStations() async {
    List<BikeStation> bikeStations = await BikeStationService().getBikeStationsLocations();
    setState(() {
      _bikeStations = bikeStations;
    });
  }

  _fetchAirPoints() async {
    List<AirStation> airStations = await ThirdPartyService().get();
    setState(() {
      _airStations = airStations;
    });
  }

  Future<void> _fetchUserInfo() async {
    user = await UserService().getUserInfo();
  }

  void mostrarPopup(BuildContext context, String mensaje) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title:  Text(AppLocalizations.of(context)?.careful ?? "Compte!"),
          content: Text(mensaje),
          actions: <Widget>[
            TextButton(
              child:  Text(AppLocalizations.of(context)?.ok ?? 'OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _arribadaDesti() async {

    await UserService().updateUserPoints(user.email, action);
    await _fetchUserInfo();
    setState(() {
      _polylines.clear();
      _confettiController.play();
      routeCreated = !routeCreated;
      showButtonInici = true;
      showArrivalButton = false;
      _locationUpdateTimer?.cancel();
      _createMarkers(_bikeStations);
      _polylines.clear();
    });

    if (mounted) {
      showDialog(
      context: context,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 4), () {
          Navigator.of(context).pop();
        });

        return AlertDialog(
          title:  Center(child: Text(AppLocalizations.of(context)?.congratulations ??'¡Enhorabona!')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(AppLocalizations.of(context)?.earnedPoints(puntsGuanyats) ?? 'Has guanyat $puntsGuanyats punts'),
              Text(AppLocalizations.of(context)?.totalPoints(user.punts) ??'Tus puntos: ${user.punts}'),
            ],
          ),
        );
      },
    );
    }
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
            myLocationButtonEnabled: false,
            polylines: _polylines,
            scrollGesturesEnabled: !destinationSelected,
            onMapCreated: (GoogleMapController controller) async {
              _controller = controller;
              _setMapLocation();
              await _fetchBikeStations();
              if (!routeCreated) {
                _createMarkers(_bikeStations);
              }
              await _fetchAirPoints();
              _createMarkersAir(_airStations);
            },
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            markers: _markers,
          ),

          Positioned(
            top: 130, // 11% from the top
            left: MediaQuery.of(context).size.width * 0.6, // 70% from the left
            right: MediaQuery.of(context).size.width * 0.06, // 3% from the right
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(300, 50),
                backgroundColor: Colors.greenAccent[300]
              ),
              onPressed: () {
                _showFiltersDialog(context);
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.filter_alt, color: Colors.white70),
                  const SizedBox(width: 10),
                  Text(AppLocalizations.of(context)?.filter ?? 'Filtrar', style: const TextStyle(color: Colors.white70, fontSize: 16))
                ],
              ),
            ),
          ),

          Positioned(
            top: 60,
            left: 10,
            right: 10,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: destinoController,
                    focusNode: _focusNodeDesti,
                    decoration: InputDecoration(
                      hintText: AppLocalizations.of(context)?.searchHere ?? "Buscar aqui",
                      filled: true,
                      fillColor: Colors.greenAccent[300],
                      contentPadding: const EdgeInsets.all(15.0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30.0),
                      ),
                    ),
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search, color: Colors.white70),
                  onPressed: () async {
                    FocusScope.of(context).unfocus(); // This line hides the keyboard and unselects the TextField

                    final String destino = destinoController.text;
                    
                    BaseService bS = BaseService();
                    
                    http.Response response = await bS.get('/routes/get-info/?address=$destino&apiKey=$keyApi');

                    if (response.statusCode == 200) {
                      final Map<String, dynamic> locationData = jsonDecode(response.body);
                      _showSearchScreen(locationData);
                      destinoController.text = '';
                    } else {
                      if (mounted) {
                        setState(() {
                          mostrarPopup(context, AppLocalizations.of(context)?.routeCalculationError ?? "Error al calcular la ruta");
                        });
                      }
                    }
                  },
                ),
              ],
            ),
          ),
          // replace this with your actual condition     
          routeCreated ? 
            Align(
              child: DraggableScrollableSheet(
              initialChildSize: 0.4,
              minChildSize: 0.1,
              maxChildSize: 0.4,
              builder: (BuildContext context, scrollController) {
                return Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Container(
                      color: Colors.black,
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: 1,
                        itemBuilder: (BuildContext context, int index) {
                          return  Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 15),
                              ListTile(
                                title: Row(
                                  children: [
                                    const SizedBox(width: 5), 
                                    Text(
                                      AppLocalizations.of(context)?.route ?? "Ruta:",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 27,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 13),
                           
                                    ElevatedButton(
                                      style: ButtonStyle(
                                      backgroundColor: MaterialStateProperty.all<Color>(Colors.red),
                                      minimumSize: MaterialStateProperty.all<Size?>(const Size(100, 30)),
                                      ),
                                      onPressed: () {
                                        if(widget.directRoute != null){
                                          Navigator.pop(context);
                                        }
                                        else{
                                          setState(() {
                                            routeCreated = !routeCreated;
                                            showButtonInici = true;
                                            showArrivalButton = false;
                                            _locationUpdateTimer?.cancel();
                                            _createMarkers(_bikeStations);
                                            _polylines.clear();
                                          });
                                        }
                                      },
                                      child: Text(
                                        AppLocalizations.of(context)?.routeCanceled ?? "Cancel·la la ruta",
                                        style: const TextStyle(color: Colors.white),
                                      ),
                                    ),

                                    const SizedBox(width: 10), // Añade un espacio entre los botones

                                    Visibility (
                                      visible: showButtonInici,
                                      child: ElevatedButton(
                                          style: ButtonStyle(
                                            backgroundColor: MaterialStateProperty.all<Color>(Colors.green),
                                            minimumSize: MaterialStateProperty.all<Size?>(const Size(100, 30)),
                                          ),
                                          onPressed: () async{
                                            await RouteService().saveRoute(origin, destination, DateTime.now(), 0, 0);
                                            setState(() {
                                              _updateCurrentPosition();
                                              showButtonInici = false; // Oculta el botón después de hacer clic en él
                                              _locationUpdateTimer = Timer.periodic(
                                                const Duration(seconds: 1),
                                                (Timer timer) {
                                                  _updateCurrentPosition();
                                                },
                                              );
                                            });
                                          }, 
                                          child: Text(
                                            AppLocalizations.of(context)?.beginRoute ?? "Iniciar ruta",
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                        ),
                                      ),

                                      Visibility (
                                        visible: showArrivalButton,
                                        child: ElevatedButton(
                                          style: ButtonStyle(
                                            backgroundColor: MaterialStateProperty.all<Color>(Colors.orange),
                                            minimumSize: MaterialStateProperty.all<Size?>(const Size(100, 30)),
                                          ),
                                          onPressed: () async{
                                            _arribadaDesti();
                                            if(widget.directRoute != null){
                                              await Future.delayed(const Duration(seconds: 5));
                                              Navigator.pop(context);
                                            }
                                          }, 

                                          child: Text(
                                            AppLocalizations.of(context)?.destination ?? "Destí",
                                            style: const TextStyle(color: Colors.white),
                                          ),
                                        ),
                                      )
                                  ],
                                ),
                              ),  

                            Row(
                              children: [
                                const SizedBox(width: 20),
                                const Icon(
                                  Icons.access_time,
                                  color: altreTurquesa,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  AppLocalizations.of(context)?.minutesParameter(temps) ?? '$temps minuts',
                                  style: const TextStyle(
                                    color: altreTurquesa,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),

                        const SizedBox(height: 15), // Espacio entre el ListTile y la imagen
                        Padding(
                          padding: const EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
                          child: Row(
                            children: [
                              const SizedBox(width: 10),
                              const Image(
                                image: AssetImage(caminar),
                                height: 30, // Establece la altura deseada de la imagen en pixels
                              ),

                          const SizedBox(width: 12),
                          Text(
                            t1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                        const SizedBox(height: 15),
                        Padding(
                          padding: const EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
                          child: Row(
                            children: [
                              const SizedBox(width: 10),
                              const Image(
                                image: AssetImage(puntBici),
                                height: 35, 
                              ),
                                const SizedBox(width: 12),
                                Text(
                                  origen,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                          const SizedBox(height: 15),
                          
                          Padding(
                            padding: const EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
                            child: Row(
                              children: [
                                const SizedBox(width: 10),
                                const Image(
                                  image: AssetImage(puntBici),
                                  height: 35, // Establece la altura deseada de la imagen en pixels
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  desti,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 15),
                          Padding(
                            padding: const EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
                            child: Row(
                              children: [
                                const SizedBox(width: 10),
                                const Image(
                                  image: AssetImage(caminar),
                                  height: 30, // Establece la altura deseada de la imagen en pixels
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  t3,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 45),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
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
                            child: Text(AppLocalizations.of(context)?.directions ?? "Direccions", style: const TextStyle(color: Colors.white)),
                          ),
                          const SizedBox(width: 10), 
                          ElevatedButton(
                            style: const ButtonStyle(backgroundColor: MaterialStatePropertyAll<Color>(Colors.red)),
                            onPressed: () {
                              setState(() {
                                destinationSelected = !destinationSelected;
                                _createMarkers(_bikeStations);
                                _polylines.clear();
                                showButtonInici = true;
                                showArrivalButton = false;
                              });
                            },
                            child: Text(AppLocalizations.of(context)?.cancel ?? 'Cancel·lar', style: const TextStyle(color: Colors.white)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Container(),
          Positioned(
            left: 0,
            top: MediaQuery.of(context).size.height / 2, // Altura centrada en la pantalla
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple
              ], 
            ),
          ),
          Positioned(
            bottom: _calculateFabPosition(), // Use the function to calculate the position
            left: 16.0, // Fixed position from the left
            child: FloatingActionButton(
              onPressed: _setMapLocation,
              child: const Icon(Icons.location_on),
            ),
          ),
          Positioned(
            bottom: _calculateZoomButtonPosition(), // Use the function to calculate the position
            right: 16.0, // Fixed position from the right
            child: Column(
              children: [
                FloatingActionButton(
                  heroTag: "zoom_in",
                  mini: true,
                  onPressed: () {
                    _controller.animateCamera(CameraUpdate.zoomIn());
                  },
                  child: const Icon(Icons.add),
                ),
                FloatingActionButton(
                  heroTag: "zoom_out",
                  mini: true,
                  onPressed: () {
                    _controller.animateCamera(CameraUpdate.zoomOut());
                  },
                  child: const Icon(Icons.remove),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _calculateFabPosition() {
    if (routeCreated) {
      return 340.0; // Adjust this value based on your UI
    }
    return 25.0;
  }
  
  double _calculateZoomButtonPosition() {
    if (routeCreated) {
      return 340.0; // Adjust this value based on your UI
    }
    return 25.0;
  }

  void _showFiltersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BikeStationsFilterMenu(
          onFilter: getFilteredBikeStationsLocations,
          minHeight: filterPreviousMinHeight,
          maxHeight: filterPreviousMaxHeight,
          stars: filterPreviousStars,
          chargerType: filterPreviousChargerType,
          minCapacity: filterPreviousMinCapacity,
        );
      },
    );
  }

  getFilteredBikeStationsLocations(int minHeight, int maxHeight, int stars, String? chargerType, int minCapacity) {
    List<BikeStation> filteredBikeStations = _bikeStations.where((bikeStation) => bikeStation.altitud >= minHeight && bikeStation.altitud <= maxHeight).toList();
    filteredBikeStations = filteredBikeStations.where((bikeStation) => bikeStation.stars >= stars).toList();
    filteredBikeStations = filteredBikeStations.where((bikeStation) => bikeStation.capacity >= minCapacity).toList();
    _createMarkers(filteredBikeStations);

    filterPreviousMinHeight = minHeight;
    filterPreviousMaxHeight = maxHeight;
    filterPreviousStars = stars;
    filterPreviousChargerType = chargerType;
    filterPreviousMinCapacity = minCapacity;
  }
}

