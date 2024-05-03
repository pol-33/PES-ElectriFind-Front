
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/cars/edit_screen.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';


import '../models/user.dart';
import '../services/authentication_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Future<User> _user = UserService().getUserInfo();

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

  Future<void> _googleSignOut() async { 
    await _googleSignOut();
  }

  Widget buildUserInfo(User user) {
    return Container(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          SizedBox(
            width: 120, height: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: const Image(image: AssetImage('assets/images/user.jpg'),),
            ),
          ),
          const SizedBox(height: 10,),
          Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,)),
          Text(user.email, style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
          const SizedBox(height: 20,),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const EditScreen()),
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

          ElevatedButton(
            onPressed: () {

              UserService().deleteUserCars().then((_) {
                UserService().deleteUser(user.email).then((_) {
                  
                });
              });
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen())
                  );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, // Change the color as needed
              side: BorderSide.none,
              shape: const StadiumBorder(),
            ),
            child: const Text("Delete Account"),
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
              child: GestureDetector(
                onTap: () {
                  AuthenticationService authService = AuthenticationService();
                  _googleSignOut();
                  authService.logoutUser();
                  
                  Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                },
                child: const Icon(Icons.logout, color: altreTurquesa,),
              )
              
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
    );
  }
}
