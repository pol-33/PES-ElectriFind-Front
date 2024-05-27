import 'package:electrifind/screens/cars/my_cars.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/services/shop_service.dart';
import 'package:electrifind/services/user_service.dart';  
import 'package:electrifind/models/user.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class BotigaScreen extends StatefulWidget {
  const BotigaScreen({super.key, Key? screenKey});

  @override
  State<BotigaScreen> createState() => _BotigaScreenState();
}

class _BotigaScreenState extends State<BotigaScreen> {
  
  late Future<List<Map<String, dynamic>>> carsFuture; 
  int userPoints = 0;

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
    _fetchUserInfo();
  }

  void _fetchShopCars() {
    setState(() {
      carsFuture =  ShopService().getShopCars();
    });
  }

  void _fetchUserInfo() async {
    User user = await UserService().getUserInfo();
    setState(() {
      userPoints = user.punts;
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
                        AppLocalizations.of(context)?.shop ?? 'Tenda',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      child: Row(
                        children: [
                          const Icon(Icons.attach_money),   // icono provisional
                          Text(userPoints.toString()),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 20,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.garage),   // icono provisional
                            onPressed: () {
                              // Acción a realizar cuando el botón es presionado
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const MyCarsScreen()),
                              );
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
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4.0),
                                        child: RichText(
                                          text: TextSpan(
                                            text: AppLocalizations.of(context)?.price ??'Preu: ',
                                            style: DefaultTextStyle.of(context).style,
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: '${cars[index]['price']}',
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  TextButton(
                                    onPressed: () {
                                      int carPrice = cars[index]['price'];                                      
                                      int carId = cars[index]['id'];
                                      
                                      if (userPoints >= carPrice) { 
                                        ShopService().purchaseCar(carId).then((remainingPoints) {
                                            _fetchShopCars();
                                            setState(() {
                                                userPoints = remainingPoints; 
                                            });
                                            showDialog(
                                                context: context,
                                                builder: (BuildContext context) {
                                                    return AlertDialog(
                                                        title: Text(AppLocalizations.of(context)?.purchaseSuccessful ?? "Compra feta!"),
                                                        content: Text(AppLocalizations.of(context)?.remainingPoints(userPoints) ??'Puntos restantes: $userPoints'),
                                                        actions: [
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
                                        }).catchError((error) {
                                            // Manejar errores en la compra
                                            showDialog(
                                                context: context,
                                                builder: (BuildContext context) {
                                                    return AlertDialog(
                                                        title: Text(AppLocalizations.of(context)?.error ?? 'Error'),
                                                        content: Text(AppLocalizations.of(context)?.purchaseError(error) ?? 'Error al realizar la compra: $error'),
                                                        actions: [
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
                                        });
                                    } else {
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: Text(AppLocalizations.of(context)?.error ??'Error'),
                                              content: Text(AppLocalizations.of(context)?.notEnoughPoints ?? '¡No hay suficientes puntos!'),
                                              actions: [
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
                                    },
                                    style: TextButton.styleFrom(
                                      backgroundColor: const Color(0xFF3CE3AA), // Color tuquesa
                                      // foregroundColor: Colors.black,
                                    ),
                                    child: Text(AppLocalizations.of(context)?.buy ?? 'Comprar'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return Center(child: Text(AppLocalizations.of(context)?.carsNotFound ?? "No s'han trobat cotxes"));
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