import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/services/authentication_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}


class _LoginScreenState extends State<LoginScreen> {
  
  final AuthenticationService _authenticationService = AuthenticationService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  _handleLogin() async {
    try {
      await _authenticationService.loginUser(
        _emailController.text,
        _passwordController.text);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MyApp()),
        );
      }
    } on Exception {
      //print('Error al iniciar session');
      if (mounted) {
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
              child: const Text("ERROR EN EL LOGIN")
            ),
            )
        );
      }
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
              Image(image: const AssetImage(fotoInici), height: size.height * 0.3,),
              //const Text("Benvinguts de nou a ElectriFind",  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
              const Text("LOGIN",  style: TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 24,), textAlign: TextAlign.center,),


              //section 2
              Form(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 30.0),
                  child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      style: TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline_outlined),
                        labelText: "E-Mail",
                        hintText: "E-Mail",
                        border: OutlineInputBorder(),
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      style: TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.fingerprint),
                        labelText: "Contrassenya",
                        hintText: "Contrassenya",
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                        
                        border: OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: null,
                          icon: Icon(Icons.remove_red_eye_sharp),
                          )
                      ),
                    ),
                    const SizedBox(height: 5),
                    Align(alignment: Alignment.centerRight,child: TextButton(onPressed: (){}, child: const Text("T'has oblidat de la contrassenya?")),),
                    
                    const SizedBox(height: 55),
                    //const TextButton(onPressed: (){}, child: Text("T'has oblidat de la contrassenya?", style: TextStyle(color: Colors.white),)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async{
                          _handleLogin();
                        },
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(),
                          foregroundColor: Colors.white,
                          backgroundColor: altreTurquesa,
                        ),  
                        child: const Text("LOGIN")),
                      
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: (){
                        Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                      }, 
                      child: const Text("Encara no tens compte? Signup!")),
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