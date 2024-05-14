import 'package:flutter/material.dart';
import 'package:electrifind/components/star_rating.dart';
import 'package:electrifind/services/charging_point_service.dart';

class ChargingPointsFilterMenu extends StatefulWidget {
  final Function(int, int, int, String?, double) onFilter;
  final int minKW;
  final int maxKW;
  final int stars;
  final String? chargerType;
  final double maxPrice;

  const ChargingPointsFilterMenu({
    super.key,
    required this.onFilter,
    this.minKW = 0,
    this.maxKW = 500,
    this.stars = 0,
    this.chargerType,
    this.maxPrice = 0.5,
  });

  @override
  ChargingPointsFilterMenuState createState() => ChargingPointsFilterMenuState();
}

class ChargingPointsFilterMenuState extends State<ChargingPointsFilterMenu> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController minKWController;
  late final TextEditingController maxKWController;
  int maxKW = 500;
  int stars = 0;
  String? selectedChargerType;
  double price = 0.5;

  @override
  void initState() {
    super.initState();

    stars = widget.stars;
    selectedChargerType = widget.chargerType;
    minKWController = TextEditingController(text: widget.minKW.toString());
    maxKWController = TextEditingController(text: widget.maxKW.toString());
    price = widget.maxPrice;
  }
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
                      controller: maxKWController,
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
                child: Text('Charger Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              ChargerTypeDropdown(
                selectedChargerType: selectedChargerType,
                onChanged: (String? newValue) {
                  setState(() {
                    selectedChargerType = newValue;
                  });
                },
              ),
              const SizedBox(height: 32), // Adds vertical space
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Maximum Price', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              PriceSlider(
                price: price,
                onChanged: (double value) {
                  price = value;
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
              int maxKW = int.parse(maxKWController.text);
              widget.onFilter(minKW, maxKW, stars, selectedChargerType, price);
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}

class PriceSlider extends StatefulWidget {
  final double price;
  final ValueChanged<double> onChanged;

  const PriceSlider({
    super.key,
    required this.price,
    required this.onChanged,
  });

  @override
  PriceSliderState createState() => PriceSliderState();
}


class PriceSliderState extends State<PriceSlider> {
  late double price;

  @override
  void initState() {
    super.initState();
    price = widget.price;
  }

  @override
  Widget build(BuildContext context) {
    return Slider(
      value: price,
      min: 0.2,
      max: 0.5,
      divisions: 30,
      label: price.toStringAsFixed(2),
      onChanged: (double value) {
        setState(() {
          price = value;
        });
        widget.onChanged(value);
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
    ChargingPointService chargingPointService = ChargingPointService();
    List<String> chargerTypes = await chargingPointService.getChargerTypes();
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