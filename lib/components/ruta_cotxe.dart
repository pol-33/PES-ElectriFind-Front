import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:flutter/material.dart';

import '../models/saved_car.dart';
import '../services/car_service.dart';
import 'edit_car_dialog.dart';

class RutaCotxe extends StatelessWidget {
  final List<SavedCar> savedCars;
  final VoidCallback updateData;

  const RutaCotxe ({super.key, required this.savedCars, required this.updateData});

  _handleDelete(int id) async {
    await CarService().deleteSavedCar(id);
    updateData();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: savedCars.length,
      itemBuilder: (context, index) {
        SavedCar car = savedCars[index];
        return _buildRutaDetails(car, context);
      },
    );
  }

  

 
  Widget _buildRutaDetails(SavedCar savedCar, BuildContext context) {
    final size = MediaQuery.of(context).size;
    return const SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 15),
          ListTile(
            title: Row(
      children: [
        SizedBox(width: 10), 
        Text(
          "Ruta:",
          style: TextStyle(
            color: Colors.white,
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(width: 20),
        Icon(
          Icons.access_time,
          color: altreTurquesa,
        ),
        SizedBox(width: 12),
        Text(
          "1 hora 23 minuts ",
          style: TextStyle(
            color: altreTurquesa,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
    ),  
    
    SizedBox(height: 15), // Espacio entre el ListTile y la imagen
    Padding(
  padding: EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
  child: Row(
    children: [
      SizedBox(width: 10),
      Image(
        image: AssetImage(cargador),
        height: 30, // Establece la altura deseada de la imagen en pixels
      ),
      SizedBox(width: 12),
      Text(
        "5 min",
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  ),
),
      SizedBox(height: 15),
    Padding(
  padding: EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
  child: Row(
    children: [
      SizedBox(width: 10),
      Image(
        image: AssetImage(puntBici),
        height: 35, 
      ),
      SizedBox(width: 12),
      Text(
        "C/Enrique Granados 34",
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  ),
),
      SizedBox(height: 15),
      
      Padding(
  padding: EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
  child: Row(
    children: [
      SizedBox(width: 10),
      Image(
        image: AssetImage(puntBici),
        height: 35, // Establece la altura deseada de la imagen en pixels
      ),
      SizedBox(width: 12),
      Text(
        "C/Escoles Pies 52",
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  ),
),
      SizedBox(height: 15),
      Padding(
        padding: EdgeInsets.only(left: 10), // Ajusta el valor según tu preferencia
        child: Row(
          children: [
            SizedBox(width: 10),
            Image(
              image: AssetImage(caminar),
              height: 30, // Establece la altura deseada de la imagen en pixels
            ),
            SizedBox(width: 12),
            Text(
              "8 min",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
),
      SizedBox(height: 45),
        ],
      ),
    );
  }

}
