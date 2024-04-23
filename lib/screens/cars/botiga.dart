import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class BotigaScreen extends StatefulWidget {
  const BotigaScreen({Key? key});

  @override
  State<BotigaScreen> createState() => _BotigaScreenState();
}

class _BotigaScreenState extends State<BotigaScreen> {
  int userPoints = 100; // por ahora num fijo, luego vendrá de los que tenga el usuario en su perfil
  List<Map<String, dynamic>> cars = []; // Lista de coches

  @override
  void initState() {
    super.initState();
    getCarsFromBackend(); // Llamar a la función para obtener los coches al iniciar el widget
  }

  Future<void> getCarsFromBackend() async {
    final response = await http.get(Uri.parse('http://10.0.2.2:8080/api/shop/cars_shop/')); 
    if (response.statusCode == 200) {
      setState(() {
        cars = List<Map<String, dynamic>>.from(jsonDecode(response.body));
      });
      print(cars);
    } else {
      throw Exception('Error al cargar los coches');
    }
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
                        'Tienda',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 20,
                      child: Row(
                        children: [
                          Icon(Icons.attach_money), // icono provisional
                          Text(userPoints.toString()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              Text("PRUEBAAAAAAAAAAAA"),
              
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10.0,
                    mainAxisSpacing: 10.0,
                  ),
                  itemCount: cars.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Card(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.directions_car, size: 50),
                            SizedBox(height: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Coche ${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: RichText(
                                    text: TextSpan(
                                      text: 'Precio: ',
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
                            SizedBox(height: 5),
                            TextButton(
                              onPressed: () {
                                if (userPoints >= cars[index]['price']) {
                                  setState(() {
                                    userPoints -= 10;
                                  });
                                } else {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        title: Text('Error'),
                                        content: Text('¡No hay suficientes puntos!'),
                                        actions: [
                                          TextButton(
                                            child: Text('OK'),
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
                              child: Text('Comprar'),
                              style: TextButton.styleFrom(
                                backgroundColor: Color(0xFF3CE3AA), // Color tuquesa
                                // foregroundColor: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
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
