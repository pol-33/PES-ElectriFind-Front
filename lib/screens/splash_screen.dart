import 'package:electrifind/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import '../../../../constants/image_strings.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState(); 
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => const WelcomeScreen(),
        ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Image(
              image: AssetImage(logo),
              height: 100,
              width: 100,
            ),
          )
        ],
      ),
    ); //Scaffold
  }
}


/*class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}): super(key: key);
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Image(
              image: AssetImage(logo),
              height: 100,
              width: 100,
            ),
          )
        ],
      ),
    ); //Scaffold
  }
}*/