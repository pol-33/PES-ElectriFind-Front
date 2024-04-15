import 'package:flutter/material.dart';

class BotigaScreen extends StatefulWidget {
  const BotigaScreen({super.key});

  @override
  State<BotigaScreen> createState() => _BotigaScreenState();
}

class _BotigaScreenState extends State<BotigaScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Column(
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
    );
  }
}



          