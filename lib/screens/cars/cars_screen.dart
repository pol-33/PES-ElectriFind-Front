import 'package:electrifind/components/cars/car_list.dart';
import 'package:electrifind/components/ruta_bici.dart';
import 'package:electrifind/components/ruta_cotxe.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/components/cars/add_car_dialog.dart';

import '../../components/cars/car_list.dart';
import '../../models/cars/saved_car.dart';
import '../../services/car_service.dart';

class CarsScreen extends StatefulWidget {
  const CarsScreen({super.key});

  @override
  State<CarsScreen> createState() => _CarsScreenState();
}

class _CarsScreenState extends State<CarsScreen> {
  late Future<List<SavedCar>> _savedCarsFuture;

  @override
  void initState() {
    super.initState();
    _fetchSavedCars();
  }

  void _fetchSavedCars() {
    setState(() {
      _savedCarsFuture = CarService().getSavedCars();
    });
  }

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
        child: FutureBuilder(
            future: _savedCarsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator()
                );
              } else if (snapshot.hasData) {
                final List<SavedCar> savedCars = snapshot.data!;
                //TORNAR A POSAR LU DELS COTXES
                return CarList(savedCars: savedCars, updateData: _fetchSavedCars);
              } else {
                return const Text(
                  'No saved cars',
                  style: TextStyle(color: Colors.white70),
                );
              }
            }
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AddCarDialog(updateData: _fetchSavedCars);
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


