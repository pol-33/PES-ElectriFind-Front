import 'package:flutter/material.dart';
import 'package:electrifind/components/star_rating.dart';

class BikeStationsFilterMenu extends StatefulWidget {
  final Function(int, int, int, String?, int) onFilter;
  final int minHeight;
  final int maxHeight;
  final int stars;
  final String? chargerType;
  final int minCapacity;

  const BikeStationsFilterMenu({
    super.key,
    required this.onFilter,
    this.minHeight = 0,
    this.maxHeight = 200,
    this.stars = 0,
    this.chargerType,
    this.minCapacity = 1,
  });

  @override
  BikeStationsFilterMenuState createState() => BikeStationsFilterMenuState();
}

class BikeStationsFilterMenuState extends State<BikeStationsFilterMenu> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController minHeightController;
  late final TextEditingController maxHeightController;
  int maxHeight = 200;
  int stars = 0;
  String? selectedChargerType;
  int capacity = 1;

  @override
  void initState() {
    super.initState();

    stars = widget.stars;
    selectedChargerType = widget.chargerType;
    minHeightController = TextEditingController(text: widget.minHeight.toString());
    maxHeightController = TextEditingController(text: widget.maxHeight.toString());
    capacity = widget.minCapacity;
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
                      controller: minHeightController,
                      decoration: const InputDecoration(labelText: 'Minimum Height'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a value';
                        }
                        if (int.parse(value) < 0) {
                          return 'Min height should be greater than 0';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16), // Adds space between the two input fields
                  Expanded(
                    child: TextFormField(
                      controller: maxHeightController,
                      decoration: const InputDecoration(labelText: 'Maximum Height'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a value';
                        }
                        if (int.parse(minHeightController.text) > int.parse(value)) {
                          return 'Max height should be greater than Min height';
                        }
                        return null;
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
                  stars = rating;
                },
                initialRating: stars,
              ),
              const SizedBox(height: 32), // Adds vertical space
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Minimum Capacity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              CapacitySlider(
                capacity: capacity,
                onChanged: (int value) {
                  capacity = value;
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
              int minHeight = int.parse(minHeightController.text);
              int maxHeight = int.parse(maxHeightController.text);
              widget.onFilter(minHeight, maxHeight, stars, selectedChargerType, capacity);
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}

class CapacitySlider extends StatefulWidget {
  final int capacity;
  final ValueChanged<int> onChanged;

  const CapacitySlider({
    super.key,
    required this.capacity,
    required this.onChanged,
  });

  @override
  CapacitySliderState createState() => CapacitySliderState();
}


class CapacitySliderState extends State<CapacitySlider> {
  late int capacity;

  @override
  void initState() {
    super.initState();
    capacity = widget.capacity;
  }

  @override
  Widget build(BuildContext context) {
    return Slider(
      value: capacity.toDouble(),
      min: 1.0,
      max: 100.0,
      divisions: 100 - 1, // The difference between max and min
      label: capacity.toString(),
      onChanged: (double value) {
        setState(() {
          capacity = value.round(); // Convert the double value to int
        });
        widget.onChanged(capacity);
      },
    );
  }
}


class ChargerTypeDropdown extends StatefulWidget {
  final String? selectedChargerType;
  final ValueChanged<String?> onChanged;

  const ChargerTypeDropdown({
    super.key,
    this.selectedChargerType,
    required this.onChanged,
  });

  @override
  ChargerTypeDropdownState createState() => ChargerTypeDropdownState();
}

class ChargerTypeDropdownState extends State<ChargerTypeDropdown> {
  Future<List<String>>? chargerTypesFuture;

  @override
  void initState() {
    super.initState();
    chargerTypesFuture = getChargerTypes();
  }

  Future<List<String>> getChargerTypes() async {
    //BikeStationService bikeStationService = BikeStationService();
    //List<String> chargerTypes = await bikeStationService.getChargerTypes();
    List<String> chargerTypes = ['Type 1', 'Type 2', 'Type 3'];
    return chargerTypes;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: chargerTypesFuture,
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
            value: widget.selectedChargerType,
            items: items,
            onChanged: widget.onChanged,
          );
        }
      },
    );
  }
}