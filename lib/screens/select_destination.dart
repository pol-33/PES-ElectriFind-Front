import 'package:electrifind/services/base_service.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SelectDestination extends StatefulWidget {
  const SelectDestination({super.key});

  @override
  SelectDestinationState createState() => SelectDestinationState();
}

class SelectDestinationState extends State<SelectDestination> {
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
        //title: const Text('Select Destination'),
        title: Text(AppLocalizations.of(context)?.selectDestination ?? "Selecciona destí"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [

            TextField(
              controller: destinoController,
              decoration:  InputDecoration(
                //labelText: 'Destino',
                //hintText: 'Introduce el destino',
                hintText: AppLocalizations.of(context)?.destination ?? "Destí",
                labelText: AppLocalizations.of(context)?.introduceDestination ?? "Introdueix destí",
              ),
            ),

            ElevatedButton(
              onPressed: () async {

                final String destino = destinoController.text;
                
                BaseService bS = BaseService();
                
                http.Response response = await bS.get('/routes/get-info/?address=$destino&apiKey=$keyApi');

                if (response.statusCode == 200) {
                  final Map<String, dynamic> locationData = jsonDecode(response.body);

                  setState(() {
                    Navigator.pop(context, locationData);
                  });
                } else {
                  if (mounted) {
                    setState(() {
                      //mostrarPopup(context, 'Error al calcular la ruta');
                      mostrarPopup(context, AppLocalizations.of(context)?.routeCalcError ?? "Error en calcular la ruta");

                    });
                  }
                }
              },
              //child: const Text('Buscar'),
              child: Text(AppLocalizations.of(context)?.search ?? "Buscar"),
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
          //title: const Text('Cuidado!'),
          title: Text(AppLocalizations.of(context)?.careful ?? "Compte!"),
          content: Text(mensaje),
          actions: <Widget>[
            TextButton(
              //child: const Text('OK'),
              child: Text(AppLocalizations.of(context)?.ok ?? "Ok"),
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