import 'dart:convert';

import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/edit_password.dart';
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

class EditScreen extends StatefulWidget {
  const EditScreen({super.key});

  @override
  State<EditScreen> createState() => EditScreenState();
}

class EditScreenState extends State<EditScreen> {

  final TextEditingController _nameController = TextEditingController();
  final AuthenticationService _authenticationService = AuthenticationService();


  late String nom;

  final Future<User> _user = UserService().getUserInfo();

  _handlePassword() async {
    try {
      nom = _nameController.text;
      if (_nameController.text.isEmpty ) {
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
        else {
          print(nom);
          await _authenticationService.changeName(nom);
        if (mounted) {
          Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        }
        }
    }catch (e) {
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
      print("Error al cambiar el nombre del usuario: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: (){
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }, 
          icon: const Icon(Icons.arrow_back, color: Colors.grey,),),
        title: const Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
        centerTitle: true,
      ),

      backgroundColor: Colors.black,
      /*appBar: AppBar(
        //posar la AppBar que ha fet el Pol
        //en el video de profile expliquen com fer lu del night mode
      ),*/
      body: SingleChildScrollView(
        child: FutureBuilder(
          future: _user,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator()
              );
            } else if (snapshot.hasData) {
              User user = snapshot.data!;
              return buildUserInfo(user);
            } else {
              return const Text(
                'No user logged in',
                style: TextStyle(color: Colors.white70),
              );
            }
          },
        )
      ),
    );
  }

  Widget buildUserInfo(User user) {
    return Container(
      padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                children: [
                  SizedBox(
                width: 120, height: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: const Image(image: AssetImage("assets/images/user.jpg"),),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(100), color: turquesa),
                  child: const Icon(Icons.edit, color: Colors.black, size: 20,),
                ),
              ),
                ],
              ),
              const SizedBox(height: 10,),
              Text(user.name, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,)),
              const SizedBox(height: 10,),
              Text(user.email, style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
              const SizedBox(height: 20,),
              const SizedBox(height: 10,),
              const Divider(color: Colors.black,),
              const SizedBox(height: 10,),

              const SizedBox(height: 15),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.person_outline_outlined),
                  labelText: "Canviar nom d'usuari",
                  hintText: "Canviar nom d'usuari",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: () async{
                  _handlePassword();
                },
                style: OutlinedButton.styleFrom(
                  shape: const RoundedRectangleBorder(),
                  foregroundColor: Colors.white,
                  backgroundColor: altreTurquesa,
                ),  
                child: const Text("Guardar")
                ),
              const SizedBox(height: 30),
              TextButton(
                onPressed: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const EditPassword()),
                  );
                }, 
                child: const Text("Vols canviar la teva contrassenya?"),
              )
            ],
          ),
    );
  }
}
