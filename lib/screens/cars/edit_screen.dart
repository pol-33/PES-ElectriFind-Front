
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';

import '../../models/user.dart';

class EditScreen extends StatefulWidget {
  const EditScreen({super.key});

  @override
  State<EditScreen> createState() => EditScreenState();
}

class EditScreenState extends State<EditScreen> {
  final Future<User> _user = UserService().getUserInfo();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: (){
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }, 
          icon: const Icon(Icons.arrow_back, color: Colors.grey,),),
        title: const Text("Edit Profile", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
        centerTitle: true,
      ),

      backgroundColor: Colors.black,
      /*appBar: AppBar(
        //posar la AppBar que ha fet el Pol
        //en el video de profile expliquen com fer lu del night mode
      ),*/
      body: SingleChildScrollView(
        child: FutureBuilder(
          future: _user,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator()
              );
            } else if (snapshot.hasData) {
              User user = snapshot.data!;
              return buildUserInfo(user);
            } else {
              return const Text(
                'No user logged in',
                style: TextStyle(color: Colors.white70),
              );
            }
          },
        )
      ),
    );
  }

  Widget buildUserInfo(User user) {
    return Container(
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
                  child: const Image(image: AssetImage("assets/images/user.jpg"),),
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
              Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,)),
              Text(user.email, style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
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
                    MaterialPageRoute(builder: (context) => const SignUpScreen()),
                  );
                }, 
                child: const Text("Vols canviar la teva contrassenya?"),
              )
            ],
          ),
    );
  }
}
