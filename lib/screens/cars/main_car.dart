import 'package:electrifind/screens/cars/scan_qr_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:flutter/material.dart';

import 'package:electrifind/screens/cars/car_map.dart';
import 'package:electrifind/screens/cars/car_favourite_chargers.dart';
import 'package:electrifind/screens/cars/cars_screen.dart';
import 'package:electrifind/screens/cars/previous_routes_car.dart';
import 'package:electrifind/screens/cars/shop.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CarMainPage extends StatefulWidget {
  final List<String>? directRoute;
  const CarMainPage(this.directRoute, {super.key});

  @override
  State<CarMainPage> createState() => CarMainPageState();
}

class CarMainPageState extends State<CarMainPage> {
  int _selectedIndex = 0;
  late List<Widget> _widgetOptions;
  late List<String>? dirRou;

  @override
  void initState() {
    super.initState();
    dirRou = widget.directRoute;
    _widgetOptions = <Widget>[
      CarMapPage(dirRou),
      const CarFavouriteChargers(),
      const CarsScreen(),
      const CarRoutesScreen(),
      const BotigaScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Stack showing an arrow back button
      body: Stack(
        children: [
          Positioned.fill(
            child: _widgetOptions.elementAt(_selectedIndex),
          ),
          if (_selectedIndex != 3)
            Positioned(
              top: _selectedIndex == 0 ? 130 : 55,
              left: 10,
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.greenAccent[800],
                child: IconButton(
                  color: Colors.black,
                  icon: const Icon(Icons.home, size: 25),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const HomePage()),
                    );
                  },
                ),
              ),
            ),
          if (_selectedIndex == 0)
            Positioned(
              top: 195,
              left: 10,
              child: CircleAvatar(
                radius: 25,
                backgroundColor: Colors.greenAccent[800],
                child: IconButton(
                  color: Colors.black,
                  icon: const Icon(Icons.qr_code_scanner, size: 25),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ScanQrScreen()),
                    );
                  },
                ),
              ),
            ),
        ],
      ),

      // Navigation bar
      //body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations:  [
          NavigationDestination(
            icon: const Icon(Icons.map),
            label: AppLocalizations.of(context)?.carMap ?? "Mapa de cotxes",
          ),
           NavigationDestination(
            icon: const Icon(Icons.star),
            label: AppLocalizations.of(context)?.favouriteChargers ?? "Carregadors preferits",
          ),
           NavigationDestination(    // Nuevo destino para CarsScreen()
            icon: const Icon(Icons.directions_car),
            label: AppLocalizations.of(context)?.cars ?? "Cotxes",
          ),
          const NavigationDestination(
            icon: Icon(Icons.route), 
            label: 'Prev Routes',
          ),
           NavigationDestination(
            icon: const Icon(Icons.store), 
            label: AppLocalizations.of(context)?.store ?? "Tenda",

          ),
        ],
      ),
    );
  }
}

