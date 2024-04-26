import 'dart:convert';

import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/edit_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:electrifind/services/authentication_service.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../models/user.dart';

class EditPassword extends StatefulWidget {
  const EditPassword({super.key});
  
  @override
  State<EditPassword> createState() => EditPasswordState();
}


class EditPasswordState extends State<EditPassword> {
  final TextEditingController _actualpasswordController = TextEditingController();
  final TextEditingController _newpasswordController = TextEditingController();
  final TextEditingController _repeatpasswordController = TextEditingController();
  final AuthenticationService _authenticationService = AuthenticationService();

  late String actual;
  late String news;
  late String repeat;
  late String username;

  final Future<User> _user = UserService().getUserInfo();

  _handlePassword() async {
    try {
      actual = _actualpasswordController.text;
      news = _newpasswordController.text;
      repeat = _repeatpasswordController.text;

      if (_actualpasswordController.text.isEmpty || _newpasswordController.text.isEmpty || _repeatpasswordController.text.isEmpty) {
        // Mostrar un mensaje de error indicando que hay campos vacíos
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black,
            content: Container(
              padding: const EdgeInsets.all(16),
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.all(Radius.circular(20))
              ),
              child: const Text("COMPROVA QUE NO HI HAGUI CAMPS BUITS")
            ),
          )
        );
        } 

      else if(news != repeat) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black,
            content: Container(
              padding: const EdgeInsets.all(16),
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.all(Radius.circular(20))
              ),
              child: const Text("LES CONTRASSENYES NO COINCIDEIXEN")
            ),
            )
        );
      }
      else {
        //mirem que la contrassenya actual coincideixi amb la de l'usuari
        await _authenticationService.changePassword(actual, news);
        if (mounted) {
          Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        }
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black,
            content: Container(
              padding: const EdgeInsets.all(16),
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.all(Radius.circular(20))
              ),
              child: const Text("ERROR")
            ),
            )
        );
      print("Error al obtener el texto de los controladores de contraseña: $e");
    }
  }

   @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EditScreen()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              //const SizedBox(height: 10),
              Form(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: Column(
                  children: [

                    Image(image: const AssetImage(cotxeCarregant), height: size.height * 0.2,),
                    const SizedBox(height: 40),
                    TextFormField(
                      obscureText: true,
                      controller: _actualpasswordController,
                      style: TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline_outlined),
                        labelText: "Contrassenya actual",
                        hintText: "Contrassenya actual",
                        border: OutlineInputBorder(),
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _newpasswordController,
                      obscureText: true,
                      style: TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.fingerprint),
                        labelText: "Nova contrassenya",
                        hintText: "Nova contrassenya",
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                        
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: null,
                          icon: Icon(Icons.remove_red_eye_sharp),
                          )
                      ),
                    ),
                    
                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _repeatpasswordController,
                      obscureText: true,
                      style: TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.fingerprint),
                        labelText: "Repeteix contrassenya",
                        hintText: "Repeteix contrassenya",
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                        
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: null,
                          icon: Icon(Icons.remove_red_eye_sharp),
                          )
                      ),
                    ),
                    const SizedBox(height: 55),
                    //const TextButton(onPressed: (){}, child: Text("T'has oblidat de la contrassenya?", style: TextStyle(color: Colors.white),)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async{
                          _handlePassword();
                        },
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(),
                          foregroundColor: Colors.white,
                          backgroundColor: altreTurquesa,
                        ),  
                        child: const Text("Canviar contrassenya")),
                      
                    ),
                    const SizedBox(height: 10),
                    
                  ],
                ),

                ),
                
              ),
            ],
          ),
        ),
      ),
    );
    
  }
}