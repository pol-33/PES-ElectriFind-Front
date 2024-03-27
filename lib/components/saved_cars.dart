import 'package:electrifind/components/edit_car_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../models/saved_car.dart';
import '../models/car.dart';
import 'package:electrifind/services/car_services.dart';

class SavedCars extends StatefulWidget {
  const SavedCars({Key? key}) : super(key: key);

  @override
  State<SavedCars> createState() => _SavedCarsState();
}

class _SavedCarsState extends State<SavedCars> {
  final CarService _carService = CarService();

  List<SavedCar> savedCars = [
    SavedCar(
      id: 1,
      name: 'Car 1',
      description: 'Description of saved car 1',
      car: Car(
        id: 1,
        brand: 'Brand 1',
        vehicle: 'Vehicle 1',
        batteryKwh: 50.5,
        accSec: 7.8,
        topSpeedKmh: 180,
        rangeKm: 300,
        efficiencyWhKm: 150,
      ),
    ),
    SavedCar(
      id: 2,
      name: 'Car 2',
      description: 'Description of saved car 2',
      car: Car(
        id: 2,
        brand: 'Brand 2',
        vehicle: 'Vehicle 2',
        batteryKwh: 60.2,
        accSec: 6.5,
        topSpeedKmh: 200,
        rangeKm: 350,
        efficiencyWhKm: 140,
      ),
    ),
    SavedCar(
      id: 3,
      name: 'Car 3',
      description: 'Description of saved car 3',
      car: Car(
        id: 3,
        brand: 'Brand 3',
        vehicle: 'Vehicle 3',
        batteryKwh: 55.8,
        accSec: 7.0,
        topSpeedKmh: 190,
        rangeKm: 320,
        efficiencyWhKm: 145,
      ),
    ),
    SavedCar(
      id: 4,
      name: 'Car 4',
      description: 'Description of saved car 3',
      car: Car(
        id: 3,
        brand: 'Brand 3',
        vehicle: 'Vehicle 3',
        batteryKwh: 55.8,
        accSec: 7.0,
        topSpeedKmh: 190,
        rangeKm: 320,
        efficiencyWhKm: 145,
      )
    )
  ];

  /*@override
  void initState() {
    super.initState();
    _fetchSavedCars(); 
  }

  Future<void> _fetchSavedCars() async {
    try {
      final List<SavedCar> fetchedSavedCars = await _carService.getSavedCars();
      setState(() {
        savedCars = fetchedSavedCars;
      });
    } catch (e) {
      print('Error fetching saved cars: $e');
    }
  }*/

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1000,
      child: savedCars.isEmpty
      ? const Align(
        alignment: Alignment.topCenter,
        child: Text(
          'No tens cap vehicle.', 
          style: TextStyle(
            fontSize: 18,
            color: Colors.white70,
          ),
          textAlign: TextAlign.center,
        ),
      )
      : ListView.builder(
        itemCount: savedCars.length,
        itemBuilder: (context, index) {
          return _buildSavedCarItem(savedCars[index]);
        },
      ),
    );
  }

  Widget _buildSavedCarItem(SavedCar savedCar) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(
            IconData(0xe1d7, fontFamily: 'MaterialIcons'),
            color: Colors.white,
          ),
          title: Text(
            savedCar.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
            ),
          ),
          subtitle: Text(
            "${savedCar.car.brand} ${savedCar.car.vehicle}",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          trailing: _buildActionButtons(
            onDelete: () {
              _carService.deleteSavedCar(savedCar.id);
            },
            onEdit: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return EditCarDialog(
                    savedCarId: savedCar.id,
                    currentName: savedCar.name,
                    currentDescription: savedCar.description,
                  );
                },
              );
            },
          ),
          onTap: () => _showCarDetails(savedCar),
        ),
        const Divider(
          color: Colors.white,
          thickness: 1,
        ),
      ],
    );
  }

  void _showCarDetails(SavedCar savedCar) {
    showModalBottomSheet(
      backgroundColor: const Color.fromARGB(255, 33, 33, 33),
      context: context,
      builder: (context) {
        return _buildCarDetails(savedCar);
      },
    );
  }

  Widget _buildCarDetails(SavedCar savedCar) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          ListTile(
            title: Text(
              savedCar.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 27,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: _buildActionButtons(
              onDelete: () {
                _carService.deleteSavedCar(savedCar.id);
                Navigator.pop(context); 
              },
              onEdit: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return EditCarDialog(
                      savedCarId: savedCar.id,
                      currentName: savedCar.name,
                      currentDescription: savedCar.description,
                    );
                  },
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Usat per útima vegada: Ahir a les 10:45h',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white60,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 33, 33, 33), // Color de fondo más claro
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white60),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dades del vehicle:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                ListTile(
                  title: Text(
                    'Brand: ${savedCar.car.brand}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Model: ${savedCar.car.vehicle}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Battery: ${savedCar.car.batteryKwh} kw/h',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Range: ${savedCar.car.rangeKm} km',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Acceleració: ${savedCar.car.accSec}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Velocitat max: ${savedCar.car.topSpeedKmh}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Eficiència: ${savedCar.car.efficiencyWhKm}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons({Function()? onDelete, Function()? onEdit}) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 60, 227, 170),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      minimumSize: const Size(80, 30),
      maximumSize: const Size(100, 30),
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                backgroundColor: const Color.fromARGB(255, 33, 33, 33),
                title: const Text(
                  'Segur que vols eliminar aquest vehicle?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text(
                      'Cancel·lar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: onDelete,
                    style: buttonStyle,
                    child: const Text(
                      'Eliminar',
                      style: TextStyle(color: Colors.black), 
                    ),
                  ),
                ],
              );
            },
          );
        },
        icon: const Icon(Icons.delete),
        color: const Color.fromARGB(255, 60, 227, 170),
      ),
        IconButton(
          onPressed: onEdit,
          icon: const Icon(Icons.edit),
          color: const Color.fromARGB(255, 60, 227, 170),
        ),
      ],
    );
  }
}