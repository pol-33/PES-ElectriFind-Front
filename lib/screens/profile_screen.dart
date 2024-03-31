import 'dart:convert';

import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/edit_profile_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

String email = "", username = "";

/*Future main() async {
  // To load the .env file contents into dotenv.
  await dotenv.load(fileName: ".env");
  _handleInfo();
  runApp(const ProfileScreen());
}*/

_handleInfo() async {
  try {
      final response = await http.get(Uri.parse('http://api/users/info/'));
      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        email = userData['email'];
        username = userData['user'];
        //print(response.body); 
      } else {
        print('Error al obtener la información del punto de carga: ${response.statusCode}');
      }
    } catch (error) {
      print('Error al obtener la información del punto de carga: $error');
    }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MyApp()),
            );
          },
        ),
      ),

      backgroundColor: Colors.black,
      /*appBar: AppBar(
        //posar la AppBar que ha fet el Pol
        //en el video de profile expliquen com fer lu del night mode
      ),*/
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              SizedBox(
                width: 120, height: 120,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: const Image(image: AssetImage(user),),
                ),
              ),
              const SizedBox(height: 10,),
              _handleInfo(),
              Text(username, style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,)),
              Text(email, style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
              const SizedBox(height: 20,),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                      );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: turquesa, side: BorderSide.none, shape: const StadiumBorder()
                  ), 
                  child: const Text("Edit Profile"),
                  ),
              ),
              const SizedBox(height: 30,),
              const Divider(),
              const SizedBox(height: 10,),

              //MENU
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: altreTurquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.settings, color: altreTurquesa,),
                ),
                title: const Text("Settings", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
                trailing:  Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.arrow_right, color: Colors.grey,),
                ),
              ),
              const SizedBox(height: 10,),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: altreTurquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.payment, color: altreTurquesa,),
                ),
                title: const Text("Payment Details", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
                trailing:  Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.arrow_right, color: Colors.grey,),
                ),
              ),
              const SizedBox(height: 10,),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: altreTurquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.info_sharp, color: altreTurquesa,),
                ),
                title: const Text("Information", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
                trailing:  Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.arrow_right, color: Colors.grey,),
                ),
              ),
              const SizedBox(height: 10,),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: altreTurquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.chat, color: altreTurquesa,),
                ),
                title: const Text("Chat", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
                trailing:  Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.arrow_right, color: Colors.grey,),
                ),
              ),
              const SizedBox(height: 10,),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: altreTurquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.logout, color: altreTurquesa,),
                ),
                title: const Text("Log out", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.red,fontSize: 18,)),
                trailing:  Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Colors.grey.withOpacity(0.1),
                  ),
                  
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                      );
                    },
                    child: const Icon(Icons.arrow_right, color: Colors.grey,),
                  ),
                  //child: const Icon(Icons.arrow_right, color: Colors.grey,),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}