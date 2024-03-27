import 'package:electrifind/components/saved_cars.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/components/add_car_dialog.dart';


class CarsScreen extends StatelessWidget {
  const CarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //centerTitle: true,
        title: const Text(
          'Els meus cotxes:',
          style: TextStyle(
              fontSize: 28,
              fontWeight:
              FontWeight.bold,
              color: Colors.black87,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 60, 227, 170),
        toolbarHeight: 60,
        shape: const RoundedRectangleBorder (borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)))
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 16.0),
        child: SavedCars(key: key,) ,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context, 
            builder: (BuildContext context) {
              return const AddCarDialog(userEmail: 'example@example.com');
            },
          );
        },
        backgroundColor: const Color.fromARGB(255, 60, 227, 170),
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );


  }
}


