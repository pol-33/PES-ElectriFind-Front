import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:electrifind/components/cars/charging_points_filter_menu.dart';
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/cars/select_route.dart';
import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/services/route_service.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:electrifind/models/user.dart';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:label_marker/label_marker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:confetti/confetti.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '/components/marker_icon_generator.dart';
import '../../components/cars/charging_point_component.dart';
import '../../models/cars/charging_point.dart';
import '/services/charging_point_service.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CarMapPage extends StatefulWidget {
  final List<String>? directRoute;

  const CarMapPage(this.directRoute);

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
  Key _mapKey = UniqueKey();
  late ConfettiController _confettiController;
  late String keyApi; 

  final TextEditingController destinoController = TextEditingController();

  List<dynamic> route = [];

  List<LatLng> _pointsCovered = [];
  List<LatLng> _pointsToCover = [];

  bool routeCreated = false;
  bool destinationSelected = false;
  bool showButtonInici = true;
  bool showArrivalButton = false;
  String destination = '';

  int filterPreviousMinKW = 0;
  int filterPreviousMaxKW = 500;
  int filterPreviousStars = 0;
  String? filterPreviousChargerType;
  double filterPreviousMaxPrice = 0.5;
  
  String duration = "";
  String temps = "";

  Timer? _locationUpdateTimer;

  late User user;
  String action = ' ';
  int puntsGuanyats = 0;

  Map<String, Color> colorMap = {
    'rojo': Colors.red,
    'azul': Colors.blue,
    'verde': Colors.green,
    'amarillo': Colors.yellow,
    'naranja': Colors.orange,
    'rosa': const Color.fromARGB(255, 227, 125, 159),
    'lila': const Color.fromARGB(255, 155, 31, 176),
    'plateado': const Color.fromARGB(255, 191, 190, 190),
    'dorado':  const Color.fromARGB(255, 243, 202, 66),
  };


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

    final occupiedIcon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.electric_car,  // Replace with your icon
      Colors.white,  // Replace with your icon color
      Colors.red,  // Replace with your circle color
      const Color(0xFF006493),  // Replace with your background color
    );
      
    setState(() {
      _markers.clear();      

      for (var i = 0; i < chargingPoints.length; i++) {
        _markers.add(
          Marker(
            markerId: MarkerId(chargingPoints[i].id.toString()),
            position: LatLng(chargingPoints[i].latitud, chargingPoints[i].longitud),
            icon: chargingPoints[i].occupied ? occupiedIcon : icon,
            onTap: () {
                _showChargingPointComponent(context, chargingPoints[i]);
              }
          ),
        );
      }
    });
  }

  Future<void> _createCustomIcon() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? selectedColorName = prefs.getString('selectedColor');

    Color carColor;
    if (selectedColorName != null && colorMap.containsKey(selectedColorName)) {
      carColor = colorMap[selectedColorName]!;
    } else {
      carColor = Colors.black;  // color por defecto si no hay un coche seleccionado
    }

    final markerGenerator = MarkerGenerator(90);

    LatLng currentPosition = await _getCurrentLocation();

    final customCarIcon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.directions_car,
      carColor,
      Colors.black,
      Colors.white,
    );

    final marker = Marker(
      markerId: const MarkerId('custom_marker'),
      position: currentPosition,
      icon: customCarIcon,
    );

    setState(() {
      _markers.add(marker);
    });
  }

  Future<void> _createCustomIcon() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? selectedColorName = prefs.getString('selectedColor');

    Color carColor;
    if (selectedColorName != null && colorMap.containsKey(selectedColorName)) {
      carColor = colorMap[selectedColorName]!;
    } else {
      carColor = Colors.black;  // color por defecto si no hay un coche seleccionado
    }

    final markerGenerator = MarkerGenerator(90);

    LatLng currentPosition = await _getCurrentLocation();

    final customCarIcon = await markerGenerator.createBitmapDescriptorFromIconData(
      Icons.directions_car,
      carColor,
      Colors.black,
      Colors.white,
    );

    final marker = Marker(
      markerId: const MarkerId('custom_marker'),
      position: currentPosition,
      icon: customCarIcon,
    );

    setState(() {
      _markers.add(marker);
    });
  }

  _fetchFavouriteChargingPoints() async {
    _favouriteChargingPoints = await ChargingPointService().getFavouriteChargingPoints();
  }

  bool _esChargeFavorit(int id) {
    return _favouriteChargingPoints.any((chargingPoint) => chargingPoint.id == id);
  }

  void _showChargingPointComponent(BuildContext context, ChargingPoint chargingPoint) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext context) {
        return ChargingPointComponent(
          id: chargingPoint.id,
          isFavorite: _esChargeFavorit(chargingPoint.id),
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
              title: Text(AppLocalizations.of(context)?.locationPermissionTitle?? "Permís d'ubicació"),
              content: Text(AppLocalizations.of(context)?.locationPermissionContent ?? "Aquesta aplicació necessita el permís d'ubicació per funcionar correctament."),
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
        if (!destinationSelected) {
          _controller.animateCamera(
            CameraUpdate.newCameraPosition(_initialCameraPosition),
          );
        }
      }
    });
  }

  void _showSearchScreen(locationData) async {

    if (locationData != null) {
      destination = locationData['name'];
      setState(() {
        destinationSelected = true;
      });
      final Map<String, dynamic> location = locationData['location'];

      final CameraPosition cameraPosition = CameraPosition(
        target: LatLng(location['lat'], location['lng']),
        zoom: 17.0,
      );

      _controller.animateCamera(
        CameraUpdate.newCameraPosition(cameraPosition),
      );

      List<ChargingPoint> puntsPropers = await ChargingPointService().getChargingPointsByLocation(location['lat'], location['lng']);
      setState(() async{
        await _createMarkers(puntsPropers);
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

  void showRouteScreen(BuildContext context) async {
    route = [];
    _pointsCovered = [];
    _pointsToCover = [];
    _polylines.clear();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SearchScreen(destino: destination)),
    );

    final routeData = result['routeData'];
    battery = result['battery'];
    carId = result['carId'];

    if (routeData != null) {
      _dibujarRuta(routeData);
      setState(() {
        destinationSelected = false;
      });

      // Unfocus the text field
      FocusScope.of(context).unfocus();  // Add this line
      _focusNodeDesti.unfocus();  // Add this line
    }
  }


  double _convertirTemps(String temps) {
    double hours;
      if (temps.contains('h')) {
        List<String> parts = temps.split(' ');
        hours = int.parse(parts[0].replaceAll('h', '')) + int.parse(parts[1].replaceAll('min', '')) / 60;
      } else {
        hours = int.parse(temps.replaceAll('min', '')) / 60;
      }
    return hours;
  }

  void _dibujarRuta(dynamic routeData) {

    setState(() {
      _markers.clear();
      temps = routeData['total_duration'];
      double h = _convertirTemps(temps);

      if (h < 1) {
        action = "rute_car_short";
        puntsGuanyats = 3;
      } else if (h >= 1 && h <= 3) {
        action = "rute_car_medium";
        puntsGuanyats = 5;
      } else if (h > 3) {
        action = "rute_car_long";
        puntsGuanyats = 8;
      }

      for (dynamic stop in routeData['stops']) {
        double lat = stop['location']['lat'];
        double lng = stop['location']['lng'];
        duration = stop['duration'];
        _markers.addLabelMarker(
            LabelMarker(
              label: duration,
              markerId: MarkerId(lat.toString() + lng.toString()),
              position: LatLng(lat, lng),
              backgroundColor: Colors.red,
              textStyle: const TextStyle(fontSize: 40)
            )
        ).then((value) => setState(() {}));
      }
    });

    routeCreated = true;

    route = routeData['points'];
    List<LatLng> points = [];

    for (dynamic point in route) {
      double lat = point[0].toDouble();
      double lng = point[1].toDouble();
      points.add(LatLng(lat, lng));
    }

    _pointsToCover.addAll(points);

    // Agregar marcador de inicio
    double startLat = routeData['start_location']['lat'];
    double startLng = routeData['start_location']['lng'];
    _markers.add(
      Marker(
        markerId: const MarkerId('start'),
        position: LatLng(startLat, startLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );

    // Agregar marcador de fin
    double endLat = routeData['end_location']['lat'];
    double endLng = routeData['end_location']['lng'];
    _markers.add(
      Marker(
        markerId: const MarkerId('end'),
        position: LatLng(endLat, endLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    );

    // Crear una Polyline para representar la ruta
    setState(() {
      _polylines.add(Polyline(
        polylineId: const PolylineId('ruta'),
        points: _pointsToCover,
        color: Colors.blue,
        width: 5,
        )
      );
    });

    LatLng southwest = LatLng(
        min(startLat, endLat),
        min(startLng, endLng)
    );

    LatLng northeast = LatLng(
        max(startLat, endLat),
        max(startLng, endLng)
    );

    LatLngBounds bounds = LatLngBounds(southwest: southwest, northeast: northeast);
    _controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 50));
  }


  double _distanceBetween(LatLng point1, LatLng point2) {
    double dx = point2.latitude - point1.latitude;
    double dy = point2.longitude - point1.longitude;

    return sqrt(dx * dx + dy * dy);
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
     _createCustomIcon();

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
    _fetchFavouriteChargingPoints();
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
    http.Response response = await bS.get('/routes/get-route/?origin=${widget.directRoute?[0]}&destination=${widget.directRoute?[1]}&carId=${widget.directRoute?[2]}&batteryPercentage=${widget.directRoute?[3]}&apiKey=$keyApi');
    if (response.statusCode == 200) {
      final Map<String, dynamic> routeData = jsonDecode(response.body);
      _dibujarRuta(routeData);
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  _fetchChargingPoints() async {
    List<ChargingPoint> chargingPoints = await ChargingPointService().getChargingPointsLocations();
    setState(() {
      _chargingPoints = chargingPoints;
    });
  }



  _fetchUserInfo() async {
    user = await UserService().getUserInfo();
  }

  _fetchUserInfo() async {
    user = await UserService().getUserInfo();
  }

  void mostrarPopup(BuildContext context, String mensaje) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)?.careful ?? 'Compte!'),
          content: Text(mensaje),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context)?.ok ?? 'OK'),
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
      _createMarkers(_chargingPoints);
      _polylines.clear();
    });

    showDialog(
      context: context,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 4), () {
          Navigator.of(context).pop();
        });

        
        return AlertDialog(
          title: Center(child: Text(AppLocalizations.of(context)?.congratulations ?? 'Enhorabona!')),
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

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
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
              await _fetchChargingPoints();
              if (!routeCreated) {
                _createMarkers(_chargingPoints);
              }
              await _fetchAirPoints();
              _createMarkersAir(_airStations);
            },
            myLocationEnabled: false,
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
                  Text(AppLocalizations.of(context)?.filter ?? 'Filtrar', style: TextStyle(color: Colors.white70, fontSize: 16))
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
          routeCreated
            ? Align(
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
                            return Column(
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
                                              battery = 0;
                                              carId = 0;
                                              routeCreated = !routeCreated;
                                              showButtonInici = true;
                                              _locationUpdateTimer?.cancel();
                                              _createMarkers(_chargingPoints);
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

                                      Visibility(
                                        visible: showButtonInici,
                                        child: ElevatedButton(
                                          style: ButtonStyle(
                                            backgroundColor: MaterialStateProperty.all<Color>(Colors.green),
                                            minimumSize: MaterialStateProperty.all<Size?>(const Size(100, 30)),
                                          ),
                                          onPressed: () async {
                                            await RouteService().saveRoute(origin, destination, DateTime.now(), carId, battery);
                                            setState(() {
                                              _updateCurrentPosition();
                                              showButtonInici = false;
                                              _locationUpdateTimer = Timer.periodic(
                                                const Duration(seconds: 1),
                                                (Timer timer) {
                                                  _updateCurrentPosition();
                                                  _createCustomIcon();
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
                                        onPressed: () {
                                          _confettiController.play();
                                          routeCreated = !routeCreated;
                                          showButtonInici = true;
                                          showArrivalButton = false;
                                          _locationUpdateTimer?.cancel();
                                          _createMarkers(_chargingPoints);
                                          _polylines.clear();
                                        }, 
                                        child: const Text(
                                          'Destino',
                                          style: TextStyle(color: Colors.white),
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
                                      temps,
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
                                        image: AssetImage(cargador),
                                        height: 70, // Establece la altura deseada de la imagen en pixels
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        duration,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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
                                  _createMarkers(_chargingPoints);
                                  _polylines.clear();
                                  showButtonInici = true;
                                  showArrivalButton = false;
                                });
                              },
                              child: Text(AppLocalizations.of(context)?.cancel ?? 'Cancel·lar', style: TextStyle(color: Colors.white)),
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

  double _calculateZoomButtonPosition() {
    if (routeCreated) {
      return 340.0; // Adjust this value based on your UI
    }
    return 25.0;
  }

  double _calculateFabPosition() {
    if (routeCreated) {
      return 340.0; // Adjust this value based on your UI
    }
    return 25.0;
  }

  
  void _showFiltersDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return ChargingPointsFilterMenu(
          onFilter: getFilteredChargingPointsLocations,
          minKW: filterPreviousMinKW,
          maxKW: filterPreviousMaxKW,
          stars: filterPreviousStars,
          chargerType: filterPreviousChargerType,
          maxPrice: filterPreviousMaxPrice,
        );
      },
    );
  }

  getFilteredChargingPointsLocations(int minKW, int maxKW, int stars, String? chargerType, double maxPrice) {
    List<ChargingPoint> filteredChargingPoints = _chargingPoints.where((chargingPoint) => chargingPoint.kw >= minKW && chargingPoint.kw <= maxKW).toList();
    filteredChargingPoints = filteredChargingPoints.where((chargingPoint) => chargingPoint.stars >= stars).toList();
    if (chargerType != null) {
      filteredChargingPoints = filteredChargingPoints.where((chargingPoint) {
        // Normalize the charger types
        String normalizedChargerType = chargerType.toLowerCase().trim();
        String normalizedChargingPointChargerType = chargingPoint.chargerType.toLowerCase().trim();

        // Check if the normalized charger type is contained in the normalized charging point charger type
        return normalizedChargingPointChargerType.contains(normalizedChargerType);
      }).toList();
    }
    filteredChargingPoints = filteredChargingPoints.where((chargingPoint) => chargingPoint.price <= maxPrice).toList();
    _createMarkers(filteredChargingPoints);

    filterPreviousMinKW = minKW;
    filterPreviousMaxKW = maxKW;
    filterPreviousStars = stars;
    filterPreviousChargerType = chargerType;
    filterPreviousMaxPrice = maxPrice;
  }
}