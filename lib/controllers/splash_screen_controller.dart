import 'package:electrifind/screens/welcome_screen.dart';
import 'package:flutter/material.dart';


class SplashScreenController {
  BuildContext? get context => null;

  Future startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 500));
    Navigator.pushReplacement(context!, MaterialPageRoute(builder: (context)=> const WelcomeScreen()));
  }
}