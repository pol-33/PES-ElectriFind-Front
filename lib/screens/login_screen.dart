import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/merda.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/services/authentication_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}


GoogleSignIn _googleSignIn = GoogleSignIn(
  // Optional clientId
  // clientId: 'your-client_id.apps.googleusercontent.com',
  scopes: scopes,
);

class _LoginScreenState extends State<LoginScreen> {
  
  final AuthenticationService _authenticationService = AuthenticationService();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  //GoogleSignInAccount? _currentUser;
  //bool _isAuthorized = false; // has granted permissions?
  //String _contactText = '';

  @override
  void initState() {
    super.initState();

    _googleSignIn.onCurrentUserChanged
        .listen((GoogleSignInAccount? account) async {
// #docregion CanAccessScopes
      // In mobile, being authenticated means being authorized...
      bool isAuthorized = account != null;
// #enddocregion CanAccessScopes

      setState(() {
        //_currentUser = account;
        //_isAuthorized = isAuthorized;
      });

      // Now that we know that the user can access the required scopes, the app
      // can call the REST API.
      if (isAuthorized) {
        //unawaited(_handleGetContact(account!));
        await _googleLogin(_googleSignIn);
      }
    });

    // In the web, _googleSignIn.signInSilently() triggers the One Tap UX.
    //
    // It is recommended by Google Identity Services to render both the One Tap UX
    // and the Google Sign In button together to "reduce friction and improve
    // sign-in rates" ([docs](https://developers.google.com/identity/gsi/web/guides/display-button#html)).
    _googleSignIn.signInSilently();
  }

  _handleLogin() async {
    try {
      await _authenticationService.loginUser(
        _emailController.text,
        _passwordController.text);
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MyApp()),
        );
      }
    } on Exception { 
      //print('Error al iniciar session');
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
              child: Text(AppLocalizations.of(context)?.loginerror ?? "Error en accedir"),
            ),
            )
        );
      }
    }
  }

  Future<bool> _googleLogin(GoogleSignIn googleSignIn) async{
      String email = googleSignIn.currentUser!.email;
      String password = googleSignIn.currentUser!.email;

      bool logged = await _authenticationService.loginUser(email, password);    
      if (mounted && logged) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const MyApp()),
        );
      }
      
      return logged;
  }

  
  @override 
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              Image(image: const AssetImage(fotoInici), height: size.height * 0.15,),
              //const Text("Benvinguts de nou a ElectriFind",  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
               Text(AppLocalizations.of(context)!.loginwelcome,  style: const TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 24,), textAlign: TextAlign.center,),


              //section 2
              Form(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 30.0),
                  child: Column(
                  children: [
                    TextFormField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person_outline_outlined),
                        labelText: AppLocalizations.of(context)?.email ?? "Correu",
                        hintText: AppLocalizations.of(context)?.email ?? "Correu",
                        border: const OutlineInputBorder(),
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                      ),
                    ),

                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      style: const TextStyle(color: Colors.white),
                      decoration:  InputDecoration(
                        prefixIcon: const Icon(Icons.fingerprint),
                        labelText: AppLocalizations.of(context)?.password ?? "Contrassenya",
                        hintText: AppLocalizations.of(context)?.password ?? "Contrassenya",
                        //labelStyle: TextStyle(color: Colors.white),
                        //hintStyle: TextStyle(color: Colors.white),
                        
                        border: const OutlineInputBorder(),
                        suffixIcon: const IconButton(
                          onPressed: null,
                          icon: Icon(Icons.remove_red_eye_sharp),
                          )
                      ),
                    ),
                    const SizedBox(height: 5),
                    Align(alignment: Alignment.centerRight,child: TextButton(onPressed: (){Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const Merda()),
                      );}, child:  Text(AppLocalizations.of(context)?.forgotpassword ?? "No recordes la contrassenya?")),),
                    
                    const SizedBox(height: 55),
                    //const TextButton(onPressed: (){}, child: Text("T'has oblidat de la contrassenya?", style: TextStyle(color: Colors.white),)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async{
                          _handleLogin();
                        },
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(),
                          foregroundColor: Colors.white,
                          backgroundColor: altreTurquesa,
                        ),  
                        child:  Text(AppLocalizations.of(context)?.loginwelcome ?? "Accedeix") ),
                      
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: (){
                        Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SignUpScreen()),
                      );
                      }, 
                      child: Text(AppLocalizations.of(context)?.donthaveanaccount ?? "No tens compte?") ),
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