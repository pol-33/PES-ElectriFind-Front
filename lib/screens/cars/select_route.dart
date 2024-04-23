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
  double sliderValue = 20;

  final TextEditingController origenController = TextEditingController();
  final TextEditingController destinoController = TextEditingController();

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
        title: const Text('Crea tu ruta!'),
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
            const Expanded(
              child:  ChooseCars()
              ), // Esto expandirá el espacio entre los TextField y el botón

            Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Slider(
              value: sliderValue,
              max: 100,
              min: 20,
              divisions: 100,
              
              onChanged: (double value) {
                  setState((){sliderValue = value;});
              }

            ),
            NumberPicker(
              value: sliderValue.toInt(),
              minValue: 20,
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
                
                http.Response response = await bS.get('/routes/get-route/?origin=$origen&destination=$destino&apiKey=$keyApi');

                if (response.statusCode == 200) {
                  final Map<String, dynamic> responseData = jsonDecode(response.body);
                  
                  if (responseData.containsKey('distance')) {
                    final ruta = responseData['points'];
                    if (mounted) {
                      setState(() {
                        Navigator.pop(context, ruta);
                      });
                    }
                  } else {
                    if (mounted) {
                      setState(() {
                        mostrarPopup(context, 'No se ha podido obtener la ruta');
                      });
                    }
                  }
                } else {
                  if (mounted) {
                    setState(() {
                      mostrarPopup(context, 'Error al conectar con el servidor');
                    });
                  }
                }
              },
              child: const Text('Buscar Ruta'),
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