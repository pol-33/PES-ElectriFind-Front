import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:electrifind/services/authentication_service.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}


class _SignUpScreenState extends State<SignUpScreen> {
  final AuthenticationService _authenticationService = AuthenticationService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _repeatpasswordController = TextEditingController();

  _handleRegister() async {
    if (_passwordController != _repeatpasswordController) {

    }
    try {
      await _authenticationService.registerUser(
        _usernameController.text,
        _emailController.text,
        _passwordController.text);
        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.black,
                            content: Container(
                              padding: EdgeInsets.all(16),
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.all(Radius.circular(20))
                              ),
                              child: Text("Compte creat correctament")
                            ),
                            )
                        );
      Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) =>MyApp()),
                      );
    } on Exception catch(e) {
      //print(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.black,
                            content: Container(
                              padding: EdgeInsets.all(16),
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.all(Radius.circular(20))
                              ),
                              child: Text(e.toString())
                            ),
                            )
                        );
    }
  }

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
                      controller: _emailController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail),
                        labelText: "E-Mail",
                        hintText: "E-Mail",
                        border: OutlineInputBorder(),
                      ),
              ),
              const SizedBox(height: 5),
              TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline_outlined),
                        labelText: "Usuari",
                        hintText: "Usuari",
                        border: OutlineInputBorder(),
                      ),
              ),
              const SizedBox(height: 5),
              TextFormField(
                      controller: _passwordController,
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
                controller: _repeatpasswordController,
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
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: (){
                      if (_repeatpasswordController.text != _passwordController.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Colors.black,
                            content: Container(
                              padding: EdgeInsets.all(16),
                              height: 50,
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.all(Radius.circular(20))
                              ),
                              child: Text("Les contrassenyes no coincideixen!")
                            ),
                            )
                        );
                      }
                      else _handleRegister();
                    }, 
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(),
                      foregroundColor: Colors.white,
                      //side: BorderSide(color: turquesa),
                      backgroundColor: altre_turquesa,
                
                    ),
                    child: const Text("SIGNUP"))
              ),
              const SizedBox(height: 15),
              Column(
                children: [
                  const Text(
                    "OR",
                    style: TextStyle(
                      color: Colors.white, // Change this to your desired color
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: (){}, 
                      icon: const Image(image: AssetImage(google), width: 20.0,), 
                      label: const Text("Sign in with google", style: TextStyle(color: Colors.white),)),
                  ),
                  const SizedBox(height: 15),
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