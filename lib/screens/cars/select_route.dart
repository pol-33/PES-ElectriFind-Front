import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:electrifind/components/cars/chose_car.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SearchScreen extends StatefulWidget {
  final String destino;
  const SearchScreen({super.key, required this.destino});

  @override
  SearchScreenState createState() => SearchScreenState();
}

class SearchScreenState extends State<SearchScreen> {

  late String keyApi;  
  double sliderValue = 10;
  int selectedCar = 0;
  final TextEditingController origenController = TextEditingController();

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.createRouteButton ?? 'Crear ruta'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: origenController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)?.origin ?? 'Origen',
                hintText: AppLocalizations.of(context)?.enterOrigin ?? 'Introdueix el origen',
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
                // Unfocus the text field to hide the keyboard
                FocusScope.of(context).unfocus();

                final String origen = origenController.text;
                final String destino = widget.destino;
                
                BaseService bS = BaseService();
                
                http.Response response = await bS.get('/routes/get-route/?origin=$origen&destination=$destino&carId=$selectedCar&batteryPercentage=${sliderValue.toInt()}&apiKey=$keyApi');

                if (response.statusCode == 200) {
                  final Map<String, dynamic> routeData = jsonDecode(response.body);
                  setState(() {
                    Navigator.pop(context, {
                      'routeData': routeData,
                      'carId': selectedCar,
                      'battery': sliderValue.toInt(),
                    });
                  });
                } else {
                  if(selectedCar == 0){
                    setState(() {
                      mostrarPopup(context, AppLocalizations.of(context)?.noCarSelected ?? 'No tens cap cotxe seleccionat');
                    });
                  }
                  else if (mounted) {
                    setState(() {
                      mostrarPopup(context, AppLocalizations.of(context)?.routeCalculationError ?? 'Error al calcular la ruta');
                    });
                  }
                }
              },
              child: Text(AppLocalizations.of(context)?.createRouteButton ?? 'Crear Ruta'),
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
          title: Text(AppLocalizations.of(context)?.warning ?? 'Cuidado!'),
          content: Text(mensaje),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context)?.ok ?? 'OK'),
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
