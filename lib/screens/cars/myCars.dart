
import 'package:flutter/material.dart';
import 'package:electrifind/services/shop_service.dart';

import 'package:electrifind/constants/colors.dart';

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
  }

  void _fetchShopCars() {
    setState(() {
      carsFuture =  ShopService().getMyCars();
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
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'My Cars',
                        style: TextStyle(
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
                                    onPressed: () {
                                      setState(() {
                                        if (selectedIndex == index) {
                                          selectedIndex = null; // Si ya está seleccionado, desmarcar
                                        } else {
                                          selectedIndex = index; // Si no está seleccionado, marcar
                                        }
                                      });
                                    },
                                    child: Text(
                                      index == selectedIndex ? 'Seleccionado' : 'Seleccionar',
                                      style: TextStyle(
                                        color: Colors.black, // El color del texto es siempre negro
                                      ),
                                    ),
                                    style: ButtonStyle(
                                      backgroundColor: MaterialStateProperty.resolveWith<Color>(
                                        (Set<MaterialState> states) {
                                          if (index == selectedIndex) return turquesa; // Si está seleccionado, el color es amarillo
                                          return Colors.grey; // Si no está seleccionado, el color es azul
                                        },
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
                      return const Center(child: Text('No se encontraron coches'));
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