import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';


class SearchScreenBikes extends StatefulWidget {
  const SearchScreenBikes({super.key});

  @override
  SearchScreenBikesState createState() => SearchScreenBikesState();
}

class SearchScreenBikesState extends State<SearchScreenBikes> {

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

            const SizedBox(height: 40),
            TextField(
              controller: destinoController,
              decoration: const InputDecoration(
                labelText: 'Destino',
                hintText: 'Introduce el destino',
              ),
            ),

            SizedBox(height: 40),

            ElevatedButton(
              onPressed: () async {

                final String origen = origenController.text;
                final String destino = destinoController.text;
                
                BaseService bS = BaseService();
                
                http.Response response = await bS.get('/routesBikes/get_route_bikes/?origin=$origen&destination=$destino&apiKey=$keyApi');

                if (response.statusCode == 200) {
                  final Map<String, dynamic> responseData = jsonDecode(response.body);
                  
                  List<String> keys = [
                    'origin_station',
                    'destination_station',
                    'route_to_origin_station',
                    'route_between_stations',
                    'route_from_destination_station',
                  ];

                  Map<String, dynamic> routesData = {};

                  if (keys.every((key) => responseData.containsKey(key))) {
                    for (String key in keys) {
                      routesData[key] = responseData[key];
                    }

                    if (mounted) {
                      setState(() {
                        Navigator.pop(context, routesData);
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