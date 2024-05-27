import 'package:electrifind/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/services/authentication_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

Future main() async {
  // To load the .env file contents into dotenv.
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends State<MyApp> with WidgetsBindingObserver {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Check if tokens are still valid or refresh them
      AuthenticationService().refreshToken();
    }
  }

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
      home: const SplashScreen(),
    );
  }
}