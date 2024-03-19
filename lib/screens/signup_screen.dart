import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/constants/image_strings.dart';
import 'package:flutter/material.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    //final size = MediaQuery.of(context).size;
    return const Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          children: [
            Image(image: AssetImage(fotoInici),),
            const Text("SIGNUP",  style: TextStyle(fontWeight: FontWeight.bold, color: turquesa,fontSize: 24,), textAlign: TextAlign.center,),

            //SECTION 2
            

          ],
          
        ),
      ),
    );
  }
}