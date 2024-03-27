import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/main.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../../../constants/image_strings.dart';

/*Future main() async {
  // To load the .env file contents into dotenv.
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}*/

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build (BuildContext context) {
    var h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        padding: EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Image(image: AssetImage(fotoInici), height:h*0.3),
            SizedBox(height: 20),
            const Text("Benvinguts a ElectriFind",  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: (){
                      Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(),
                      foregroundColor: Colors.white,
                      //side: BorderSide(color: turquesa),
                      backgroundColor: turquesa,
                
                    ),
                    child: const Text("LOGIN"))),
                SizedBox(width: 10),
                Expanded(
                  child:OutlinedButton(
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
                    child: const Text("SIGNUP"))),
                
              ],
            )
          ],
          ),
      )
    );
  }
}