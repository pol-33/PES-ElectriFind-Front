import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:electrifind/components/cars/chose_car.dart';
import 'package:numberpicker/numberpicker.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  SearchScreenState createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen> {

  late String keyApi;  
  double sliderValue = 10;
  int selectedCar = 0;
  final TextEditingController origenController = TextEditingController();
  final TextEditingController destinoController = TextEditingController();

  void selectCar(int carId) {
    setState(() {
      selectedCar = carId;
    });
  }

  @override
  void initState() {
    super.initState();
    dotenv.load().then((value) {
      setState(() {
        keyApi = dotenv.env['GOOGLE_MAPS_API_KEY']!;
      });
    });
  }

  @override
  void dispose() {
    origenController.dispose();
    destinoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear ruta'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: origenController,
              decoration: const InputDecoration(
                labelText: 'Origen',
                hintText: 'Introduce el origen',
              ),
            ),

            const SizedBox(height: 20),
            TextField(
              controller: destinoController,
              decoration: const InputDecoration(
                labelText: 'Destino',
                hintText: 'Introduce el destino',
              ),
            ),

            const SizedBox(height: 20),
            Expanded(
              child:  ChooseCars(onSelect: selectCar)
            ), // Esto expandirá el espacio entre los TextField y el botón

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Slider(
                  value: sliderValue,
                  max: 100,
                  min: 10,
                  divisions: 100,
                  onChanged: (double value) {
                      setState((){
                        sliderValue = value;
                      });
                  }
                ),
                NumberPicker(
                  value: sliderValue.toInt(),
                  minValue: 10,
                  maxValue: 100,
                  onChanged: (value) => setState(() => sliderValue = value.toDouble()),
                ),
                const Text("%", style: TextStyle(color: Colors.greenAccent, fontSize: 30)),
              ],
            ),

            ElevatedButton(
              onPressed: () async {

                final String origen = origenController.text;
                final String destino = destinoController.text;
                
                BaseService bS = BaseService();
                
                http.Response response = await bS.get('/routes/get-route/?origin=$origen&destination=$destino&carId=$selectedCar&batteryPercentage=${sliderValue.toInt()}&apiKey=$keyApi');

                if (response.statusCode == 200) {
                  final Map<String, dynamic> routeData = jsonDecode(response.body);
                  setState(() {
                    Navigator.pop(context, routeData);
                  });
                } else {
                  if (mounted) {
                    setState(() {
                      mostrarPopup(context, 'Error al calcular la ruta');
                    });
                  }
                }
              },
              child: const Text('Crear Ruta'),
            ),
          ],
        ),
      ),
    );
  }

  void mostrarPopup(BuildContext context, String mensaje) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cuidado!'),
          content: Text(mensaje),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}