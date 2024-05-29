import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/cars/edit_screen.dart';
import 'package:electrifind/screens/payment_details_screen.dart';
import 'package:electrifind/screens/payments_history_screen.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/screens/chats_list_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
              MaterialPageRoute(builder: (context) => const HomePage()), // Adjust as needed
            );
          },
        ),
      ),
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: FutureBuilder<User>(
          future: _user,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            } else if (snapshot.hasData) {
              User user = snapshot.data!;
              return buildUserInfo(user);
            } else {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      AppLocalizations.of(context)?.noUserLogged ?? "No hi ha ningú logejat",
                      style: const TextStyle(color: Colors.white70),
                    ),
                    ElevatedButton(
                      child: Text(AppLocalizations.of(context)?.goToWelcomeScreen ?? "Go to Welcome Screen", style: TextStyle(color: Colors.blue)),
                      onPressed: () {
                        AuthenticationService().logoutUser();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                        );
                      },
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }

  Future<void> _googleSignOut() async {
    AuthenticationService authService = AuthenticationService();
    await authService.logoutUser(); // Call the actual sign out method
  }

  Widget buildUserInfo(User user) {
    String foto = user.foto;
    String url = "assets/images/$foto.png";
    print(url);
    
    return Container(
      padding: const EdgeInsets.all(30),
      child: Column(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              
              child:  Image(
                image: AssetImage(url),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            user.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 24,
            ),
          ),
          Text(
            user.email,
            style: const TextStyle(
              fontWeight: FontWeight.normal,
              color: Colors.white,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 3),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.monetization_on),
                  color: Colors.yellow,
                  onPressed: () {
                    // Add logic for the icon action here
                  },
                ),
                Text(
                  user.punts.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 200,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context as BuildContext,
                  MaterialPageRoute(builder: (context) => const EditScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: turquesa,
                side: BorderSide.none,
                shape: const StadiumBorder(),
              ),
              //child: const Text("Edit Profile"),
              child: Text(AppLocalizations.of(context)?.editProfile ?? "Editar Perfil"),
            ),
          ),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 10),
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: altreTurquesa.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.settings,
                color: altreTurquesa,
              ),
            ),
            //title: const Text  
            title: Text(AppLocalizations.of(context)?.settings ?? "Configuració", style: const TextStyle( fontWeight: FontWeight.normal,color: Colors.white, fontSize: 18,),),
            trailing: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.grey.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.arrow_right,
                color: Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: altreTurquesa.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.payment,
                color: altreTurquesa,
              ),
            ),
            //const Text("Payment details", style: TextStyle( fontWeight: FontWeight.normal,color: Colors.white, fontSize: 18,),
            title: Text(AppLocalizations.of(context)?.paymentDetails ?? "Pagaments", style: const TextStyle( fontWeight: FontWeight.normal,color: Colors.white, fontSize: 18,),),
            trailing: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.grey.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.arrow_right,
                color: Colors.grey,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PaymentDetailsScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: altreTurquesa.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.history,
                color: altreTurquesa,
              ),
            ),
            //const Text("Payments history",style: TextStyle(fontWeight: FontWeight.normal,color: Colors.white,fontSize: 18,),
            title: Text(AppLocalizations.of(context)?.paymentHistory ?? "Historial de pagaments",style: const TextStyle(fontWeight: FontWeight.normal,color: Colors.white,fontSize: 18,),),
            trailing: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.grey.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.arrow_right,
                color: Colors.grey,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PaymentsHistoryScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
          ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: altreTurquesa.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.chat,
                color: altreTurquesa,
              ),
            ),
            title: Text(AppLocalizations.of(context)?.chat ?? "Xat", style: const TextStyle(fontWeight: FontWeight.normal,color: Colors.white,fontSize: 18,),),
            //const Text("Chat",style: TextStyle(fontWeight: FontWeight.normal,color: Colors.white,fontSize: 18,),
            trailing: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: Colors.grey.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.arrow_right,
                color: Colors.grey,
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ChatsListScreen()),
              );
            },
          ),
          const SizedBox(height: 10),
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
                  _googleSignOut();
                  AuthenticationService().logoutUser();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (Route<dynamic> route) => false,
                  );
                },
                child: const Icon(
                  Icons.logout,
                  color: altreTurquesa,
                ),
              ),
            ),
            title: Text(AppLocalizations.of(context)?.logOut ?? "Tanca sessió", style: const TextStyle(fontWeight: FontWeight.normal, color: Colors.red,fontSize: 18,)),
            trailing: const Icon(
              Icons.arrow_right,
              color: Colors.grey,
            ),
            onTap: () {
              //_googleSignOut();
              AuthenticationService().logoutUser();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WelcomeScreen()),
              );
            },
          ),
          const SizedBox(height: 30),
          const Divider(),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () {
              UserService().deleteUserCars().then((_) {
                UserService().deleteUser(user.email).then((_) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                  );
                });
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red, // Change the color as needed
              side: BorderSide.none,
              shape: const StadiumBorder(),
            ),
            child: Text(AppLocalizations.of(context)?.deleteAccount ?? "Delete Account"),
          ),
        ],
      ),
    );
  }
}