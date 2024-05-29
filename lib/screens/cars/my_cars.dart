import 'package:electrifind/models/user.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:electrifind/services/shop_service.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:electrifind/constants/colors.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MyCarsScreen extends StatefulWidget {
  const MyCarsScreen({super.key, Key? screenKey});

  @override
  State<MyCarsScreen> createState() => _MyCarsScreenState();
}

class _MyCarsScreenState extends State<MyCarsScreen> with SingleTickerProviderStateMixin {
  late Future<List<Map<String, dynamic>>> carsFuture;
  late Future<List<Map<String, dynamic>>> fotosFuture;
  late TabController _tabController;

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
    _tabController = TabController(length: 2, vsync: this);
    _fetchShopCars();
    _fetchShopFotos();
     //_fetchUserInfo();
    _loadSelection();
  }

  void _fetchShopCars() {
    setState(() {
      carsFuture = ShopService().getMyCars();
    });
  }

   void _fetchUserInfo(int id) async {
    setState(() async {
      await UserService().changeProfilePhoto(id);
    });
  }

  void _fetchShopFotos() {
    setState(() {
      fotosFuture = ShopService().getMyFotos();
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
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'My Items',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TabBar(
                controller: _tabController,
                tabs: const [
                  Tab(text: 'Cars'),
                  Tab(text: 'Fotos'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCarsView(),
                    _buildFotosView(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCarsView() {
    return FutureBuilder(
      future: carsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
          List<Map<String, dynamic>> cars = snapshot.data as List<Map<String, dynamic>>;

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
                      Icon(Icons.directions_car, size: 50, color: carColor),
                      const SizedBox(height: 10),
                      Text(
                        carName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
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
                          index == selectedIndex ? 'Seleccionado' : 'Seleccionar',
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
          return const Center(child: Text('No se encontraron coches'));
        }
      },
    );
  }

  Widget _buildFotosView() {
    return FutureBuilder(
      future: fotosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasData) {
          List<Map<String, dynamic>> fotos = snapshot.data as List<Map<String, dynamic>>;

          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
            ),
            itemCount: fotos.length,
            itemBuilder: (BuildContext context, int index) {
              String fotoName = fotos[index]['name'];
              int fotoId = fotos[index]['foto_id'];
              String url = "assets/images/$fotoName.png";

              return Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                  Center(
                    child: Image(
                      image: AssetImage(url),
                      height: 125,
                      width: 125,
                      fit: BoxFit.cover, // Ajusta la imagen para cubrir completamente el área del contenedor
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        // Acción a realizar cuando se presiona el botón
                        _fetchUserInfo(fotoId);
                        //print('Seleccionar presionado');
                      },
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.teal, minimumSize: const Size(25, 25), // Tamaño mínimo del botón
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), // Cambia el color del botón al ser presionado
                      ),
                      
                      child: const Text('Seleccionar'),
                    ),
                  ),
                ],
                ),
              );
            },
          );
        } else {
          return const Center(child: Text('No se encontraron fotos'));
        }
      },
    );
  }
}
