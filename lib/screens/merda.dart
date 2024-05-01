import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import '../../../../constants/image_strings.dart';

class Merda extends StatefulWidget {
  const Merda({super.key});

  @override
  State<Merda> createState() => _MerdaState(); 
}

class _MerdaState extends State<Merda> with SingleTickerProviderStateMixin {

  
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Column(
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
                  "C/Pedret 33, Girona",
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


