import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({Key? key}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: (){
            Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProfileScreen()),
                      );
          }, 
          icon: const Icon(Icons.arrow_back, color: Colors.grey,),),
        title: Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        child: Container(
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
                  child: Image(image: AssetImage(user),),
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
              Text("laiaferrer", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,)),
              Text("laiaferrer@gmail.com", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
              const SizedBox(height: 20,),
              const SizedBox(height: 10,),
              const Divider(color: Colors.black,),
              const SizedBox(height: 10,),

              TextFormField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.mail),
                        labelText: "E-Mail",
                        hintText: "E-Mail",
                        border: OutlineInputBorder(),
                      ),
              ),
              const SizedBox(height: 15),
              TextFormField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.person_outline_outlined),
                        labelText: "Usuari",
                        hintText: "Usuari",
                        border: OutlineInputBorder(),
                      ),
              ),
              const SizedBox(height: 15),
              TextButton(
                      onPressed: (){
                        Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => SignUpScreen()),
                      );
                      }, 
                      child: Text("Vols canviar la teva contrassenya?"))
            ],
            
          ),
        ),
      ),
    );
  }}