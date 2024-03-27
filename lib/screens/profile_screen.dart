import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/edit_profile_screen.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MyApp()),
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
                  child: Image(image: AssetImage(user),),
                ),
              ),
              const SizedBox(height: 10,),
              Text("laiaferrer", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,)),
              Text("laiaferrer@gmail.com", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
              const SizedBox(height: 20,),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: (){
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => EditProfileScreen()),
                      );
                  }, 
                  child: const Text("Edit Profile"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: turquesa, side: BorderSide.none, shape: StadiumBorder()
                  ),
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
                    color: altre_turquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.settings, color: altre_turquesa,),
                ),
                title: Text("Settings", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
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
                    color: altre_turquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.payment, color: altre_turquesa,),
                ),
                title: Text("Payment Details", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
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
                    color: altre_turquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.info_sharp, color: altre_turquesa,),
                ),
                title: Text("Information", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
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
                    color: altre_turquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.chat, color: altre_turquesa,),
                ),
                title: Text("Chat", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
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
                    color: altre_turquesa.withOpacity(0.1),
                  ),
                  child: const Icon(Icons.logout, color: altre_turquesa,),
                ),
                title: Text("Log out", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.red,fontSize: 18,)),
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
            ],
          ),
        ),
      ),
    );
  }
  
}