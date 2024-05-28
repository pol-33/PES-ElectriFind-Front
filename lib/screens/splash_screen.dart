import 'package:electrifind/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/services/session_service.dart';
import 'package:electrifind/services/authentication_service.dart';
import 'package:electrifind/screens/principal_screen.dart';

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
      _checkAuthStatus();
    }); // Added missing closing parenthesis and semicolon
  }

  Future<void> _checkAuthStatus() async {
    String? token = await SessionService.getAuthToken();
    if (token != null) {
      bool tokenValid = await AuthenticationService().refreshToken();
      if (tokenValid) {
        if (mounted) {
          Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const HomePage(),
        ));
        }
      } else {
        if (mounted) {
          Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => const WelcomeScreen(),
        ));
        }
      }
    } else {
      if (mounted) {
        Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => const WelcomeScreen(),
      ));
      }
    }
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
    );
  }
}
