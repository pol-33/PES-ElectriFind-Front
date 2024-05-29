import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/cars/edit_screen.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../constants/image_strings.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key, required this.email});
  final String email;

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState(); 
}

class _ForgotPasswordState extends State<ForgotPassword> with SingleTickerProviderStateMixin {
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _newpasswordController = TextEditingController();
  final TextEditingController _repeatpasswordController = TextEditingController();
  final UserService _userService = UserService();

  late String code;
  late String news;
  late String repeat;
  late String username;

  //final Future<User> _user = UserService().getUserInfo();

  _handlePassword() async {
    try {
      code = _codeController.text;
      news = _newpasswordController.text;
      repeat = _repeatpasswordController.text;

      if (_codeController.text.isEmpty || _newpasswordController.text.isEmpty || _repeatpasswordController.text.isEmpty) {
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
              child:  Text(AppLocalizations.of(context)?.checkNoEmpyFields ?? "COMPROVA QUE NO HI HAGUI CAMPS BUITS")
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
              child:  Text(AppLocalizations.of(context)?.passwordsDoNotMatch ?? "LES CONTRASSENYES NO COINCIDEIXEN")
            ),
            )
        );
      }
      else {
        //mirem que la contrassenya actual coincideixi amb la de l'usuari
        await _userService.forgotPassword(widget.email, code, news);
        if (mounted) {
          Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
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
              child: const Text("ERROR")
            ),
            )
        );
      }
      debugPrint("Error al obtener el texto de los controladores de contraseña: $e");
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
            Navigator.pop(context);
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
                    Text( AppLocalizations.of(context)?.generateCode ?? "Generació de Codi" 'Recuperation for: ${widget.email}'),
                    const SizedBox(height: 40),
                    TextFormField(
                      controller: _codeController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.ad_units),
                        labelText: AppLocalizations.of(context)?.recuperationCode ?? "Codi de Recuperació",
                        hintText: AppLocalizations.of(context)?.recuperationCode ?? "Codi de Recuperació",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly
                      ],
                    ),

                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _newpasswordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.fingerprint),
                        labelText: AppLocalizations.of(context)?.newPassword ?? "Nova contrasenya",
                        hintText: AppLocalizations.of(context)?.newPassword ?? "Nova contrasenya",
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
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: Icon(Icons.fingerprint),
                        labelText: AppLocalizations.of(context)?.repeatpassword ?? "Repeteix contrasenya",
                        hintText: AppLocalizations.of(context)?.repeatpassword ?? "Repeteix contrasenya",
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
                        child: Text(AppLocalizations.of(context)?.changePassword ?? "Canviar contrasenya")),
                      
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