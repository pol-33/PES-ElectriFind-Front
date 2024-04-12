import 'package:flutter/material.dart';
import 'package:electrifind/services/car_service.dart';

class EditCarDialog extends StatelessWidget {
  final int savedCarId;
  final String currentName;
  final String currentDescription;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final VoidCallback updateData;

  EditCarDialog({
    super.key,
    required this.savedCarId,
    required this.currentName,
    required this.currentDescription,
    required this.updateData});

  void _handleEdit() async {
    String newName = nameController.text.isNotEmpty ? nameController.text : currentName;
    String newDescription = descriptionController.text.isNotEmpty ? descriptionController.text : currentDescription;
    await CarService().updateSavedCar(savedCarId, newName, newDescription);
    updateData();
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 60, 227, 170),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      minimumSize: const Size(80, 30),
      maximumSize: const Size(100, 30),
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );

    return AlertDialog(
      backgroundColor: const Color.fromARGB(255, 32, 32, 32), 
      title: const Text(
        'Edita les dades del vehicle:',
        style: TextStyle(
          fontSize: 22,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            style: const TextStyle(color: Colors.white), 
            decoration: const InputDecoration(
              labelText: 'Nom:',
              hintText: 'Introdueix el nom nou',
              labelStyle: TextStyle(color: Colors.white), 
              hintStyle: TextStyle(color: Colors.white70), 
            ),
          ),
          TextField(
            controller: descriptionController,
            style: const TextStyle(color: Colors.white), 
            decoration: const InputDecoration(
              labelText: 'Descripció:',
              hintText: 'Introdueix la nova descripció',
              labelStyle: TextStyle(color: Colors.white),
              hintStyle: TextStyle(color: Colors.white70), 
            ),
          ),
        ],
      ),
      actions: <Widget>[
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
          onPressed: () async {
            _handleEdit();
            Navigator.of(context).pop();
          },
          style: buttonStyle,
          child: const Text(
            'Guardar',
            style: TextStyle(color: Colors.black), 
          ),
        ),
      ],
    );
  }
}
