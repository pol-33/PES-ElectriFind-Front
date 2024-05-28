
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:electrifind/services/shop_service.dart';
import 'package:electrifind/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MyCarsScreen extends StatefulWidget {
  const MyCarsScreen({super.key, Key? screenKey});

  @override
  State<MyCarsScreen> createState() => _MyCarsScreenState();
}

class _MyCarsScreenState extends State<MyCarsScreen> {
  
  late Future<List<Map<String, dynamic>>> carsFuture; 

  int? selectedIndex;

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

  @override
  void initState() {
    super.initState();
    _fetchShopCars();
    _loadSelection();
  }

  void _fetchShopCars() {
    setState(() {
      carsFuture =  ShopService().getMyCars();
    });
  }

  void _loadSelection() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedIndex = prefs.getInt('selectedIndex'); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 65.0),
                child: Stack(
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: Text(
                        AppLocalizations.of(context)?.myCars ?? 'My Cars',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    
                    Positioned(
                      left: 20,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back),   
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              Expanded(
                child: FutureBuilder(
                  future: carsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (snapshot.hasData) {
                      List<Map<String, dynamic>> cars = snapshot.data as List<Map<String, dynamic>>; // Obtén los coches del snapshot
                      
                      return GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10.0,
                          mainAxisSpacing: 10.0,
                        ),   

                        itemCount: cars.length,
                        itemBuilder: (BuildContext context, int index) {
                          String carName = cars[index]['name'];
                          String colorName = carName.split(' ')[1];

                          Color carColor = colorMap[colorName] ?? Colors.white;
                          
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.directions_car, size: 50, color:carColor),
                                  const SizedBox(height: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        carName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ), 
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  
                                  TextButton(
                                    onPressed: () async {
                                      setState(() {
                                        if (selectedIndex == index) {
                                          selectedIndex = null; 
                                        } else {
                                          selectedIndex = index; 
                                        }
                                      });

                                      SharedPreferences prefs = await SharedPreferences.getInstance();
                                      if (selectedIndex != null) {
                                        prefs.setInt('selectedIndex', selectedIndex!); 
                                        prefs.setString('selectedColor', colorName);  
                                      } else {
                                        prefs.remove('selectedIndex'); 
                                        prefs.remove('selectedColor');
                                      }
                                    },
                                    style: ButtonStyle(
                                      backgroundColor: MaterialStateProperty.resolveWith<Color>(
                                        (Set<MaterialState> states) {
                                          if (index == selectedIndex) return turquesa; 
                                          return Colors.grey; 
                                        },
                                      ),
                                    ),
                                    child: Text(
                                      index == selectedIndex ? AppLocalizations.of(context)?.selected ?? 'Seleccionado' : AppLocalizations.of(context)?.select ?? 'Seleccionar',
                                      style: const TextStyle(
                                        color: Colors.black, 
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return Center(child: Text(AppLocalizations.of(context)?.carsNotFound ?? 'No se encontraron coches'));
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}