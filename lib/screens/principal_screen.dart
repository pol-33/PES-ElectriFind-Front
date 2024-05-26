import 'package:electrifind/constants/image_strings.dart';
import 'package:electrifind/screens/bikes/main_bike.dart';
import 'package:electrifind/screens/cars/main_car.dart';
import 'package:electrifind/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';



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
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
         Locale('ca'),
         Locale('en'),
         Locale('es'),
      ],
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
  
  get userObject => null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.person),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen(),),
              );
          },
          ),
      ),


      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              borderRadius: BorderRadius.circular(28),
              child: InkWell (
                splashColor: Colors.black26,
                onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CarMainPage()),
                    );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Ink.image(
                      image: const AssetImage(routes),
                      height: 200,
                      width: 200,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(height: 6,),
                    //const Text("Find routes")
                    Text(AppLocalizations.of(context)?.findRoutes ?? "Troba rutes"),                   
                    const SizedBox(height: 20,),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20,),
            Material(
              borderRadius: BorderRadius.circular(28),
              child: InkWell (
                splashColor: Colors.black26,
                onTap: (){
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BikeMainPage()),
                    );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Ink.image(
                      image: const AssetImage(bikes),
                      height: 200,
                      width: 200,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(height: 6,),
                    //const Text("Find bikes"),
                    Text(AppLocalizations.of(context)?.findBikes ?? "Trobar bicicletes"),
                    const SizedBox(height: 20,),
                  ],
                ),
              ),
            ),
          ],
        ),
          ),
          /*child: InkWell (
            splashColor: Colors.black26,
            onTap: (){},
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Ink.image(
              image: AssetImage(bikes),
              height: 200,
              width: 200,
              fit: BoxFit.cover,
              
              ),
              SizedBox(height: 6,),
              Text("Trobar bicis", )
            ],*/
      /*
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: <Widget>[
            MainPageButton(text: "Car", imgSrc: routes, 
              widget: CarMainPage()),
            MainPageButton(text: "Bike", imgSrc: bikes, 
              widget: CarMainPage() ),
          ],
        ),
      ),*/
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
}