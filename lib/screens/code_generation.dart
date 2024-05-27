import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/screens/cars/edit_screen.dart';
import 'package:electrifind/screens/forgot_password.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';
import '../../../../constants/image_strings.dart';

class CodeGeneration extends StatefulWidget {
  const CodeGeneration({super.key});

  @override
  State<CodeGeneration> createState() => _CodeGenerationState(); 
}

class _CodeGenerationState extends State<CodeGeneration> with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  final TextEditingController _emailController = TextEditingController();

  late String email;

  //final Future<User> _user = UserService().getUserInfo();

  _handlePassword() async {
    try {
      email = _emailController.text;

      if (_emailController.text.isEmpty) {
        // Mostrar un mensaje de error indicando que hay campos vacíos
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
              child: const Text("COMPROVA QUE NO HI HAGUI CAMPS BUITS")
            ),
          )
        );
        } 
      else {
        //mirem que la contrassenya actual coincideixi amb la de l'usuari
        //await _userService.forgotPassword(widget.email, code, news);
        if (mounted) {
          if (await _userService.generateCode(email))
          {
            if (mounted) {
              Navigator.push(context,
                MaterialPageRoute(builder: (context) => ForgotPassword(email: email,)), 
              );
            }
          }
        }
      }

    } catch (e) {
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
              child: const Text("ERROR")
            ),
            )
        );
      }
      debugPrint("Error al obtener el texto de los controladores de contraseña: $e");
    }
  }

   @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EditScreen()),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              //const SizedBox(height: 10),
              Form(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                  child: Column(
                  children: [

                    Image(image: const AssetImage(cotxeCarregant), height: size.height * 0.2,),
                    const Text('Password Recuperation'),
                    const SizedBox(height: 40),
                    TextFormField(
                      controller: _emailController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.ad_units),
                        labelText: "Email",
                        hintText: "Email",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 55),
                    //const TextButton(onPressed: (){}, child: Text("T'has oblidat de la contrassenya?", style: TextStyle(color: Colors.white),)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async{
                          _handlePassword();
                        },
                        style: OutlinedButton.styleFrom(
                          shape: const RoundedRectangleBorder(),
                          foregroundColor: Colors.white,
                          backgroundColor: altreTurquesa,
                        ),
                        child: const Text("Generate Code")),
                    ),
                    const SizedBox(height: 10),
                    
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