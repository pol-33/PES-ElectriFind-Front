import 'package:flutter/material.dart';

class BotigaScreen extends StatefulWidget {
  const BotigaScreen({super.key});

  @override
  State<BotigaScreen> createState() => _BotigaScreenState();
}

class _BotigaScreenState extends State<BotigaScreen> {
  int userPoints = 100; // por ahora num fijo, luego vendra de los que tenga el usuario en su perfil

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Column(
            children: [
              Padding(
                padding: EdgeInsets.only(top: 65.0), // Añade 65 píxeles de relleno en la parte superior
                child: Text(
                  'Tenda',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Center(
                child: Padding( 
                  padding: EdgeInsets.only(top: 100.0), 
                  child: Text(
                    'Bienvenido a la tienda',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned( 
            top: 100.0,
            right: 10.0,
            child: Row(
              children: [
                const Icon(Icons.attach_money), // icono provisional
                Text(userPoints.toString()), 
              ],
            ),
          ),
        ],
      ),
    );
  }
}