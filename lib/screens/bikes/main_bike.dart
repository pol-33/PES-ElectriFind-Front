
import 'package:electrifind/screens/bikes/previous_routes_bike.dart';
import 'package:flutter/material.dart';

import 'package:electrifind/screens/bikes/bike_map.dart';
import 'package:electrifind/screens/bikes/bike_favourite_chargers.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BikeMainPage extends StatefulWidget {
  final List<String>? directRoute;
  const BikeMainPage(this.directRoute);

  @override
  State<BikeMainPage> createState() => BikeMainPageState();
}

class BikeMainPageState extends State<BikeMainPage> {
  int _selectedIndex = 0;
  late List<Widget> _widgetOptions;
  late List<String>? dirRou;

  @override
  void initState() {
    super.initState();
    dirRou = widget.directRoute;
    _widgetOptions = <Widget>[
      BikeMapPage(dirRou),
      const BikeFavouriteChargers(),
      const BikeRoutesScreen(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      dirRou = null;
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
                  Navigator.pop(context);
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
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.map),
            label: AppLocalizations.of(context)?.bikeMap ?? 'Mapa de bicicletes',
          ),
          NavigationDestination(
            icon: const Icon(Icons.star),
            label: AppLocalizations.of(context)?.favouriteStations ?? 'Estacions favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.route),
            label: 'Prev Routes',
          ),
        ],
      ),
    );
  }
}
