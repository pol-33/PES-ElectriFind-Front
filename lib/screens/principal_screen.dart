import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/bikes/main_bike.dart';
import 'package:electrifind/screens/cars/main_car.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';

import 'package:electrifind/screens/chats_list_screen.dart';
import 'package:electrifind/screens/game_screen.dart';  

Future main() async {
  // To load the .env file contents into dotenv.
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent, // Set status bar color
      statusBarIconBrightness: Brightness.light, // Set status bar icon color
      systemNavigationBarColor: Colors.transparent, // Set navigation bar color
      systemNavigationBarIconBrightness: Brightness.light, // Set navigation bar icon color
    ));

    return MaterialApp(
      title: 'ElectriFind',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2B7259),
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF2B7259),
          primaryContainer: const Color(0xFF2B7259),
          onPrimaryContainer: Colors.black,
          secondary: const Color(0xFF3CE3AA),
          secondaryContainer: const Color(0xFF3CE3AA),
          onSecondaryContainer: Colors.black,
          tertiary: const Color(0xFFFDFF00),
          tertiaryContainer: const Color(0xFFFDFF00),
          onTertiaryContainer: Colors.black,
          error: const Color(0xffcf6679),
          onError: Colors.black,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
      ),
      themeMode: ThemeMode.dark,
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
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        leading: IconButton(
          icon: const Icon(Icons.person),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 40),
              _buildOptionCard(
                context,
                title: "Trobar rutes",
                image: routes,
                destination: const CarMainPage(null),
              ),
              const SizedBox(height: 20),
              _buildOptionCard(
                context,
                title: "Trobar bicis",
                image: bikes,
                destination: const BikeMainPage(null),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      floatingActionButton: Stack(
        children: <Widget>[
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 30),
              child: FloatingActionButton(
                heroTag: 'playButton',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const GameScreen()),
                  );
                },
                backgroundColor: const Color.fromARGB(255, 218, 118, 255),
                child: const Text('PLAY'),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: FloatingActionButton(
              heroTag: 'chatButton',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatsListScreen()),
                );
              },
              backgroundColor: const Color.fromARGB(255, 149, 245, 153),
              child: const Icon(Icons.chat),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(BuildContext context, {required String title, required String image, required Widget destination}) {
    return Material(
      elevation: 5,
      borderRadius: BorderRadius.circular(28),
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        splashColor: Colors.black26,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.asset(
                image,
                height: 250,
                width: 340,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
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
          children: [
            Image(image: AssetImage(imgSrc), width: 200),
            Text(
              text,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
