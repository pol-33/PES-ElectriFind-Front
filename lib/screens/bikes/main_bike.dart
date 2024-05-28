
import 'package:electrifind/screens/bikes/previous_routes_bike.dart';
import 'package:flutter/material.dart';

import 'package:electrifind/screens/bikes/bike_map.dart';
import 'package:electrifind/screens/bikes/bike_favourite_chargers.dart';

class BikeMainPage extends StatefulWidget {
  const BikeMainPage({super.key});

  @override
  State<BikeMainPage> createState() => BikeMainPageState();
}

class BikeMainPageState extends State<BikeMainPage> {
  int _selectedIndex = 0;
  static const List<Widget> _widgetOptions = <Widget>[
    BikeMapPage(),
    BikeFavouriteChargers(),
    BikeRoutesScreen(),
  ];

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
          Positioned(

        
            top: 100,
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
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map),
            label: 'Bike Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.star),
            label: 'Favourite Stations',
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
