import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              Image(image: AssetImage(fotoInici), height: size.height * 0.2,),
              //const Text("Benvinguts de nou a ElectriFind",  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
              //const Text("SIGNUP",  style: TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 24,), textAlign: TextAlign.center,),
              const Text("Crea el teu perfil i comença el teu viatge!",  style: TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 14,), textAlign: TextAlign.center,),
              const SizedBox(height: 25),

              TextFormField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail),
                        labelText: "E-Mail",
                        hintText: "E-Mail/Usuari",
                        border: OutlineInputBorder(),
                      ),
              ),
              const SizedBox(height: 5),
              TextFormField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline_outlined),
                        labelText: "Usuari",
                        hintText: "Usuari",
                        border: OutlineInputBorder(),
                      ),
              ),
              const SizedBox(height: 5),
              TextFormField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.fingerprint),
                        labelText: "Contrassenya",
                        hintText: "Contrassenya",
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: null,
                          icon: Icon(Icons.remove_red_eye_sharp),
                          )
                      ),
                    ),

              const SizedBox(height: 5),
              TextFormField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.fingerprint),
                  labelText: "Repeteix Contrassenya",
                  hintText: "Repeteix Contrassenya",
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: null,
                    icon: Icon(Icons.remove_red_eye_sharp),
                    )
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: (){
                      Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpScreen()),
                      );
                    }, 
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(),
                      foregroundColor: Colors.white,
                      //side: BorderSide(color: turquesa),
                      backgroundColor: altre_turquesa,
                
                    ),
                    child: const Text("SIGNUP"))
              ),
              Column(
                children: [
                  const Text(
                    "OR",
                    style: TextStyle(
                      color: Colors.white, // Change this to your desired color
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: (){}, 
                      icon: const Image(image: AssetImage(google), width: 20.0,), 
                      label: const Text("Sign in with google", style: TextStyle(color: Colors.white),)),
                  ),
                  TextButton(
                    onPressed: (){
                      Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                      );
                    }, 
                    child: Text("Ja tens un compte? Login!")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}