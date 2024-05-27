
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/cars/edit_screen.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/services/authentication_service.dart';
//import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

//import '../models/user.dart';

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

  //final Future<User> _user = UserService().getUserInfo();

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
              //child: const Text("COMPROVA QUE NO HI HAGUI CAMPS BUITS")
              child: Text(AppLocalizations.of(context)?.checkNoEmpyFields ?? "COMPROVA QUE NO HI HAGUI CAMPS BUITS"),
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
              //child: const Text("LES CONTRASSENYES NO COINCIDEIXEN")
              child: Text(AppLocalizations.of(context)?.passwordsDoNotMatch ?? "LES CONTRASSENYES NO COINCIDEIXEN"),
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
              //child: const Text("ERROR")
              child: Text(AppLocalizations.of(context)?.error ?? "ERROR"),
            ),
            )
        );
      }
      //debugPrint("Error al obtenir el text dels controladors de contrassenya: $e");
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
                      style: const TextStyle(color: Colors.white),
                      decoration:  InputDecoration(
                        prefixIcon: const Icon(Icons.person_outline_outlined),
                        //labelText: "Contrassenya actual",
                        //hintText: "Contrassenya actual",
                        labelText: AppLocalizations.of(context)?.currentPassword ?? "Contrassenya actual",
                        hintText: AppLocalizations.of(context)?.currentPassword ?? "Contrassenya actual",
                        border: const OutlineInputBorder(),
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _newpasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration:  InputDecoration(
                        prefixIcon: const Icon(Icons.fingerprint),
                        //labelText: "Nova contrassenya",
                        //hintText: "Nova contrassenya",
                        labelText: AppLocalizations.of(context)?.newPassword ?? "Nova Contrassenya",
                        hintText: AppLocalizations.of(context)?.newPassword ?? "Nova Contrassenya",
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                        
                        border: const OutlineInputBorder(),
                        suffixIcon: const IconButton(
                          onPressed: null,
                          icon: Icon(Icons.remove_red_eye_sharp),
                          )
                      ),
                    ),
                    
                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _repeatpasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration:  InputDecoration(
                        prefixIcon: const Icon(Icons.fingerprint),
                        //labelText: "Repeteix contrassenya",
                        //hintText: "Repeteix contrassenya",
                        labelText: AppLocalizations.of(context)?.repeatpassword ?? "Repeteix contrassenya",
                        hintText: AppLocalizations.of(context)?.repeatpassword ?? "Repeteix contrassenya",
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                        
                        border: const OutlineInputBorder(),
                        suffixIcon: const IconButton(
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
                        //child: const Text("Canviar contrassenya")),
                        child: Text (AppLocalizations.of(context)?.changePassword ?? "Canviar contrassenya")),
                      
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