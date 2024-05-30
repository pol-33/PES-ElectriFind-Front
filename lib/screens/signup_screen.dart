import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/login_screen.dart';
import 'package:electrifind/screens/principal_screen.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/services/authentication_service.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}


const List<String> scopes = <String>[
  'email',
  'https://www.googleapis.com/auth/contacts.readonly',
];

GoogleSignIn _googleSignIn = GoogleSignIn(
  // Optional clientId
  // clientId: 'your-client_id.apps.googleusercontent.com',
  scopes: scopes,
);

class _SignUpScreenState extends State<SignUpScreen> {
  final AuthenticationService _authenticationService = AuthenticationService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _repeatpasswordController = TextEditingController();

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
        
        if (await _googleLogin(_googleSignIn)){
          if (mounted) {
            Navigator.push(context, MaterialPageRoute(builder: (context) =>  const HomePage()));
          }
        }

      }
    });

    // In the web, _googleSignIn.signInSilently() triggers the One Tap UX.
    //
    // It is recommended by Google Identity Services to render both the One Tap UX
    // and the Google Sign In button together to "reduce friction and improve
    // sign-in rates" ([docs](https://developers.google.com/identity/gsi/web/guides/display-button#html)).
    _googleSignIn.signInSilently();
  }

  Future<void> _handleRegister() async {
    if (_passwordController != _repeatpasswordController) {

    }
    try {
      await _authenticationService.registerUser(
        _usernameController.text,
        _emailController.text,
        _passwordController.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.black,
            content: Container(
              padding: const EdgeInsets.all(16),
              height: 50,
              decoration: const BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.all(Radius.circular(20))
              ),
              //child: const Text("Compte creat correctament")
              child: Text(AppLocalizations.of(context)!.accountcreatedsuccessfully)
            ),
          )
        );
      }
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) =>const HomePage()),
        );
      }
    } on Exception catch(e) {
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
              child: Text(e.toString())
            ),
          )
        );
      }
    }
  }
  Future<void> _googleRegister(GoogleSignIn googleSignIn) async {
      String email = googleSignIn.currentUser!.email;
      String name = googleSignIn.currentUser!.displayName!;
      String password = googleSignIn.currentUser!.email;
      await _authenticationService.registerUser(name, email , password);
  }
  Future<bool> _googleLogin(GoogleSignIn googleSignIn) async{
      String email = googleSignIn.currentUser!.email;
      String password = googleSignIn.currentUser!.email;

      bool logged = await _authenticationService.loginUser(email, password);    
      return logged;
  }
  Future<void> _handleSignIn() async {
    try {
       _googleSignIn.signOut();
       _googleSignIn.signIn();

       _googleRegister(_googleSignIn);
       _googleLogin(_googleSignIn);

    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred while signing in: $error'),
          ),
        );
      }
    }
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
              Image(image: const AssetImage(fotoInici), height: size.height * 0.2,),
              //const Text("Benvinguts de nou a ElectriFind",  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white,fontSize: 24,), textAlign: TextAlign.center,),
              //const Text("SIGNUP",  style: TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 24,), textAlign: TextAlign.center,),
              Text(AppLocalizations.of(context)!.createanaccountandbeginyourjourney,  style: const TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 14,), textAlign: TextAlign.center,),
              const SizedBox(height: 25),

              TextFormField(
                controller: _emailController,
                style: const TextStyle(color: Colors.white),
                decoration:  InputDecoration(
                  prefixIcon: const Icon(Icons.mail),
                  labelText: AppLocalizations.of(context)!.email,
                  hintText: AppLocalizations.of(context)!.email,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _usernameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person_outline_outlined),
                  labelText: AppLocalizations.of(context)!.user,
                  hintText: AppLocalizations.of(context)!.user,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration:  InputDecoration(
                  prefixIcon: const Icon(Icons.fingerprint),
                  labelText: AppLocalizations.of(context)!.password,
                  hintText: AppLocalizations.of(context)!.password,
                  border: const OutlineInputBorder(),
                  suffixIcon: const IconButton(
                    onPressed: null,
                    icon: Icon(Icons.remove_red_eye_sharp),
                    )
                ),
              ),

              const SizedBox(height: 10),
              TextFormField(
                controller: _repeatpasswordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration:  InputDecoration(
                  prefixIcon: const Icon(Icons.fingerprint),
                  labelText: AppLocalizations.of(context)!.repeatpassword,
                  hintText: AppLocalizations.of(context)!.repeatpassword,
                  border: const OutlineInputBorder(),
                  suffixIcon: const IconButton(
                    onPressed: null,
                    icon: Icon(Icons.remove_red_eye_sharp),
                    )
                ),
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    if (_repeatpasswordController.text != _passwordController.text) {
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
                            child:  Text(AppLocalizations.of(context)!.passwordsnomatch)
                          ),
                          )
                      );
                    }
                    else {
                      await _handleRegister();
                    }
                  }, 
                  style: OutlinedButton.styleFrom(
                    shape: const RoundedRectangleBorder(),
                    foregroundColor: Colors.white,
                    //side: BorderSide(color: turquesa),
                    backgroundColor: altreTurquesa,
              
                  ),
                  child:  Text(AppLocalizations.of(context)!.signinwelcome))
              ),
              const SizedBox(height: 15),
              Column(
                children: [
                   Text(
                    AppLocalizations.of(context)!.or,
                    style: const TextStyle(
                      color: Colors.white, // Change this to your desired color
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _handleSignIn, 
                      icon: const Image(image: AssetImage(google), width: 20.0,), 
                      label:  Text(AppLocalizations.of(context)!.signinwithgoogle, style: const TextStyle(color: Colors.white),)),
                  ),
                  const SizedBox(height: 15),
                  TextButton(
                    onPressed: (){
                      Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      );
                    }, 
                    child:  Text(AppLocalizations.of(context)!.alreadyhaveanaccount)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}