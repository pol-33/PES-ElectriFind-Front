import 'package:flutter/material.dart';
import 'package:electrifind/services/charging_point_service.dart';

class ChargingPointsFilterMenu extends StatefulWidget {
  final Function(int, int) onFilter;

  const ChargingPointsFilterMenu({Key? key, required this.onFilter}) : super(key: key);

  @override
  ChargingPointsFilterMenuState createState() => ChargingPointsFilterMenuState();
}

class ChargingPointsFilterMenuState extends State<ChargingPointsFilterMenu> {
  final formKey = GlobalKey<FormState>();
  final minKWController = TextEditingController();
  int maxKW = 500;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Chargers'),
      content: SingleChildScrollView( // Wrap the content in a SingleChildScrollView
        child: Form(
          key: formKey,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: minKWController,
                  decoration: const InputDecoration(labelText: 'Min kW'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a value';
                    }
                    if (int.parse(value) < 0) {
                      return 'Min kW should be greater than 0';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16), // Adds space between the two input fields
              Expanded(
                child: TextFormField(
                  decoration: const InputDecoration(labelText: 'Max kW'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value!.isEmpty) {
                      return 'Please enter a value';
                    }
                    if (int.parse(minKWController.text) > int.parse(value)) {
                      return 'Max kW should be greater than Min kW';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    maxKW = int.parse(value ?? '1000');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: const Text('Filter'),
          onPressed: () {
            if (formKey.currentState!.validate()) {
              formKey.currentState?.save();
              int minKW = int.parse(minKWController.text);
              widget.onFilter(minKW, maxKW);
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}