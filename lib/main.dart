
import 'package:electrifind/screens/car_main.dart';
import 'package:electrifind/screens/principal_screen.dart';
//import 'package:electrifind/screens/profile_screen.dart';
import 'package:electrifind/screens/splash_screen.dart';
import 'package:electrifind/screens/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';



void main() => runApp(const App());

class App extends StatelessWidget {
  const App({Key? key}) : super(key: key);

  @override 
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: MyApp(),
    );
  }
}

/*Future main() async {
  // To load the .env file contents into dotenv.
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ElectriFind',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
        useMaterial3: true,
      ),
      home: const HomePage(title: 'ElectriFind'),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            MainPageButton(text: "Car", imgSrc: "resources/car.png", 
              widget: CarMainPage()),
            MainPageButton(text: "Bike", imgSrc: "resources/bike.png", 
              widget: CarMainPage() ),
          ],
        ),
      ),
    );
  }
}

class MainPageButton extends StatelessWidget {
  const MainPageButton({super.key, required this.text, required this.imgSrc, required this.widget});
  final String text;
  final String imgSrc;
  final Widget widget;

  @override 
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 59, 59, 59),
        borderRadius: BorderRadius.all(Radius.circular(15)),
      ),
      child: TextButton( 
        onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return widget;
                }));
              },
        child: Column(
          children: [ Image(image: AssetImage(imgSrc), width: 200,), 
          Text(text, style: const TextStyle(color: Colors.white),)],
        ),
      ),
    );
  }
}*/