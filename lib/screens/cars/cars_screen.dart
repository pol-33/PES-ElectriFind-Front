import 'package:electrifind/components/cars/car_list.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/components/cars/add_car_dialog.dart';

import '../../models/cars/saved_car.dart';
import '../../services/car_service.dart';

import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
      body: Padding(
        padding: const EdgeInsets.only(top: 65.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              AppLocalizations.of(context)?.myCars ?? "Els meus cotxes", 
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white, 
              ),
            ),
            
            //const SizedBox(height: 10.0), 
            Expanded(
              child: FutureBuilder(
                future: _savedCarsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (snapshot.hasData) {
                    final List<SavedCar> savedCars = snapshot.data!;
                    return CarList(savedCars: savedCars, updateData: _fetchSavedCars);
                  } else {
                    return  Center(
                      child: Text(
                        AppLocalizations.of(context)?.noSavedCars ?? "No hi ha cotxes guardats",
                        style: const TextStyle(color: Colors.black54),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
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