
import 'package:electrifind/CarMain.dart';
import 'package:electrifind/BikeMain.dart';
import 'package:flutter/material.dart';
void main() {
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            MainPageButton(text: "Car", 
              imgSrc: "https://images.unsplash.com/photo-1552519507-da3b142c6e3d?q=80&w=1000&auto=format&fit=crop&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8MTJ8fGNhcnN8ZW58MHx8MHx8fDA%3D", 
              widget: CarMainPage()),
            MainPageButton(text: "Bike", 
              imgSrc: "https://www.shutterstock.com/image-photo/yellow-black-29er-mountainbike-thick-260nw-1498702814.jpg", 
              widget: BikeMainPage()),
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
    return Center(child: TextButton( 
      onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) {
                  return widget;
                }));
              },
      child: Column(
        children: [Image(image: NetworkImage(imgSrc)), 
        Text(text)],
      ),
    ),);
  }
}