import 'package:flutter/material.dart';

import '../../models/cars/saved_car.dart';
import '../../services/car_service.dart';
import 'edit_car_dialog.dart';

class CarList extends StatelessWidget {
  final List<SavedCar> savedCars;
  final VoidCallback updateData;

  const CarList({super.key, required this.savedCars, required this.updateData});

  _handleDelete(int id) async {
    await CarService().deleteSavedCar(id);
    updateData();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: savedCars.length,
      itemBuilder: (context, index) {
        SavedCar car = savedCars[index];
        return _buildSavedCarItem(car, context);
      },
    );
  }

  Widget _buildSavedCarItem(SavedCar savedCar, BuildContext context) {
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
            context,
            onDelete: () {
              _handleDelete(savedCar.id);
            },
            onEdit: () {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return EditCarDialog(
                    savedCarId: savedCar.id,
                    currentName: savedCar.name,
                    currentDescription: savedCar.description, updateData: updateData,
                  );
                },
              );
            },
          ),
          onTap: () => _showCarDetails(savedCar, context),
        ),
        const Divider(
          color: Colors.white,
          thickness: 0.5,
        ),
      ],
    );
  }

  void _showCarDetails(SavedCar savedCar, BuildContext context) {
    showModalBottomSheet(
      backgroundColor: const Color.fromARGB(255, 33, 33, 33),
      context: context,
      builder: (context) {
        return _buildCarDetails(savedCar, context);
      },
    );
  }

  Widget _buildCarDetails(SavedCar savedCar, BuildContext context) {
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
              context,
              onDelete: () {
                _handleDelete(savedCar.id);
              },
              onEdit: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return EditCarDialog(
                      savedCarId: savedCar.id,
                      currentName: savedCar.name,
                      currentDescription: savedCar.description,
                      updateData: updateData,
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
              color: const Color.fromARGB(255, 33, 33, 33),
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

  Widget _buildActionButtons(BuildContext context, {Function()? onDelete, Function()? onEdit}) {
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
                      onPressed: () {
                        onDelete!();
                        Navigator.of(context).pop();
                      },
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
