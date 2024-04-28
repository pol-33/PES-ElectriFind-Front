import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class SelectDestination extends StatefulWidget {
  final String vehicleType;
  const SelectDestination({super.key, required this.vehicleType});

  @override
  _SelectDestinationState createState() => _SelectDestinationState();
}

class _SelectDestinationState extends State<SelectDestination> {
  late String keyApi;  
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Destination'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            TextField(
              controller: destinoController,
              decoration: const InputDecoration(
                labelText: 'Destino',
                hintText: 'Introduce el destino',
              ),
            ),

            ElevatedButton(
              onPressed: () async {

                final String destino = destinoController.text;
                
                BaseService bS = BaseService();
                
                http.Response response = await bS.get('/routes/get-route/?origin=Girons&destination=$destino&carId=1&batteryPercentage=30&apiKey=$keyApi');

                if (response.statusCode == 200) {
                  final Map<String, dynamic> locationData = jsonDecode(response.body);

                  setState(() {
                    Navigator.pop(context, locationData);
                  });
                } else {
                  if (mounted) {
                    setState(() {
                      mostrarPopup(context, 'Error al calcular la ruta');
                    });
                  }
                }
              },
              child: const Text('Buscar'),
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