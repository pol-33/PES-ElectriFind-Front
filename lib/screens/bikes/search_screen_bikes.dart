import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';


class SearchScreenBikes extends StatefulWidget {
  final String destino;
  const SearchScreenBikes({super.key, required this.destino});

  @override
  SearchScreenBikesState createState() => SearchScreenBikesState();
}

class SearchScreenBikesState extends State<SearchScreenBikes> {

  late String keyApi;  
  double sliderValue = 20;

  final TextEditingController origenController = TextEditingController();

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
        title: Text(AppLocalizations.of(context)?.createRoute ?? 'Crea la teva ruta!'),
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
                hintText: AppLocalizations.of(context)?.enterOrigin ?? 'Introdueix origen',
              ),
            ),

            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: () async {

                final String origen = origenController.text;
                final String destino = widget.destino;
                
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
                        mostrarPopup(context, AppLocalizations.of(context)?.routeNotFound ?? 'No se ha podido obtener la ruta');
                      });
                    }
                  }
                } else {
                  if (mounted) {
                    setState(() {
                      mostrarPopup(context, AppLocalizations.of(context)?.serverError ?? 'Error en connectar amb el servidor');
                    });
                  }
                }
              },
              child: Text(AppLocalizations.of(context)?.searchRoute ?? 'Buscar Ruta'),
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
          title: Text(AppLocalizations.of(context)?.careful ?? 'Compte!'),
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