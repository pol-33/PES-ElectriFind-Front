import 'package:flutter/material.dart';

class BotigaScreen extends StatefulWidget {
  const BotigaScreen({Key? key}) : super(key: key);

  @override
  State<BotigaScreen> createState() => _BotigaScreenState();
}

class _BotigaScreenState extends State<BotigaScreen> {
  int userPoints = 100; // por ahora num fijo, luego vendrá de los que tenga el usuario en su perfil
  int carCost = 10;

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
              Expanded(
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10.0,
                    mainAxisSpacing: 10.0,
                  ),
                  itemCount: 5,   // 5 por ahora, se tiene que modificar segun el numero de coches que tengamos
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
                                  padding: const EdgeInsets.only(top: 4.0), // Agrega un pequeño espacio arriba del precio
                                  child: RichText(
                                    text: TextSpan(
                                      text: 'Precio: ',
                                      style: DefaultTextStyle.of(context).style,
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: '${carCost}',
                                          // Elimina fontWeight para mostrar el precio en la fuente predeterminada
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
                                if (userPoints >= carCost) {
                                  setState(() {
                                    userPoints -= carCost;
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
