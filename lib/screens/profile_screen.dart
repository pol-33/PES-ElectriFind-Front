import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/cars/edit_screen.dart';
import 'package:electrifind/screens/payment_details_screen.dart';
import 'package:electrifind/screens/payments_history_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';

import '../models/user.dart';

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
        const SizedBox(height: 3,),
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.monetization_on),
                color: Colors.yellow,
                onPressed: () {
                  // Agrega la lógica para manejar la acción del icono aquí
                },
              ),
              Text(
                user.punts.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
         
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
            width: 40,
            height: 40,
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: Colors.grey.withOpacity(0.1),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PaymentDetailsScreen()),
                );
              },
              icon: const Icon(Icons.arrow_right)
            ),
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
            child: const Icon(Icons.history, color: altreTurquesa,),
          ),
          title: const Text("Payments history", style: TextStyle(fontWeight: FontWeight.normal, color: Colors.white,fontSize: 18,)),
          trailing:  Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              color: Colors.grey.withOpacity(0.1),
            ),
            child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PaymentsHistoryScreen()),
                  );
                },
                icon: const Icon(Icons.arrow_right)
            ),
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
            width: 40,
            height: 40,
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
            width: 40,
            height: 40,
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