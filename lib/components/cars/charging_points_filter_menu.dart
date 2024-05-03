import 'package:flutter/material.dart';
import 'package:electrifind/components/star_rating.dart';
import 'package:electrifind/services/charging_point_service.dart';

class ChargingPointsFilterMenu extends StatefulWidget {
  final Function(int, int, int, String?) onFilter;

  const ChargingPointsFilterMenu({super.key, required this.onFilter});

  @override
  ChargingPointsFilterMenuState createState() => ChargingPointsFilterMenuState();
}

class ChargingPointsFilterMenuState extends State<ChargingPointsFilterMenu> {
  final formKey = GlobalKey<FormState>();
  final minKWController = TextEditingController();
  int maxKW = 500;
  int stars = 0;
  String? selectedChargerType;

  Future<List<String>> getChargerTypes() async {
    ChargingPointService chargingPointService = ChargingPointService();
    List<String> chargerTypes = await chargingPointService.getChargerTypes();
    return chargerTypes;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Chargers'),
      content: SingleChildScrollView( // Wrap the content in a SingleChildScrollView
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('kW Range', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ), 
              Row(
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
              const SizedBox(height: 32), // Adds vertical space
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Minimum Stars', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              StarRating(
                onRatingSelected: (rating) {
                  setState(() {
                    stars = rating;
                  });
                },
              ),
              const SizedBox(height: 32), // Adds vertical space
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Charger Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              FutureBuilder<List<String>>(
                future: getChargerTypes(),
                builder: (BuildContext context, AsyncSnapshot<List<String>> snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return Text('Error: ${snapshot.error}');
                  } else {
                    List<DropdownMenuItem<String>> items = snapshot.data!.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList();

                    // Add "all types" option at the beginning of the list
                    items.insert(0, const DropdownMenuItem<String>(
                      value: null,
                      child: Text('All types'),
                    ));

                    return DropdownButton<String>(
                      hint: const Text('Select charger type'),
                      value: selectedChargerType,
                      items: items,
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedChargerType = newValue;
                        });
                      },
                    );
                  }
                },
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
              widget.onFilter(minKW, maxKW, stars, selectedChargerType);
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}