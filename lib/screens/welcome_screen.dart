//import 'dart:js_interop';

import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import '../../../../constants/image_strings.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


/*Future main() async {
  // To load the .env file contents into dotenv.
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}*/
Future<void> getDelay() async {
  await Future.delayed(const Duration(milliseconds: 100));
  // Fix: AppLocalizations.of(context) won't return null after this delay
}
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build (BuildContext context) {
    //return Localizations.override(
     // context: context,
      //locale: const Locale('en'),
      //child: Builder(
        //builder: (BuildContext context){ 
          if (AppLocalizations.of(context)==null){}
          var h = MediaQuery.of(context).size.height;
          return Scaffold(
            backgroundColor: Colors.black,
            body: Container(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Image(image: const AssetImage(fotoInici), height:h*0.3),
                  const SizedBox(height: 20),
                  //const Text("Benvinguts a ElectriFind",  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
                  Text(AppLocalizations.of(context)?.benvinguts ?? "Benvinguts",  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: (){
                            Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            shape: const RoundedRectangleBorder(),
                            foregroundColor: Colors.white,
                            //side: BorderSide(color: turquesa),
                            backgroundColor: turquesa,
                      
                          ),
                          //child: const Text("LOGIN")
                          child: Text(AppLocalizations.of(context)?.loginwelcome ?? "void")
                        )
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child:OutlinedButton(
                          onPressed: (){
                            Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SignUpScreen()),
                            );
                          }, 
                          style: OutlinedButton.styleFrom(
                            shape: const RoundedRectangleBorder(),
                            foregroundColor: Colors.white,
                            //side: BorderSide(color: turquesa),
                            backgroundColor: altreTurquesa,
                          ),
                          child:  Text(AppLocalizations.of(context)?.signinwelcome ?? "Registra't")
                        )
                      ),
                    ],
                  )
                ],
              ),
            )
          );
          
      // },
      //),
    //);
  }
}