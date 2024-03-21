import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {

  @override
  Widget build(BuildContext context) {
    String origen = ' ';
    String destino = ' ';
    String keyApi = ' ';    // encontrar la manera de poner la correcta

    print(keyApi);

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
              onChanged: (value) {
                origen = value;
              },

              decoration: const InputDecoration(
                labelText: 'Origen',
                hintText: 'Introduce el origen',
              ),
            ),

            const SizedBox(height: 20),
            TextField(
                onChanged: (value) {
                  destino = value;
                },
              
              decoration: const InputDecoration(
                labelText: 'Destino',
                hintText: 'Introduce el destino',
              ),
            ),

           const SizedBox(height: 20),
            Expanded(
              child: Container(), // Esto expandirá el espacio entre los TextField y el botón
            ),
            
            ElevatedButton(
              onPressed: () async {
                // Lógica para enviar los valores de origen y destino al backend
                final response = await enviarDatosAlBackend(origen, destino, keyApi);

                if (response != null && response.containsKey('ruta')) {
                  // Mostrar la ruta en el mapa
                  final ruta = response['ruta'];
                  // Navegar de regreso a la pantalla anterior y pasar los datos de la ruta
                  Navigator.pop(context, ruta);

                } else {
                  mostrarPopup(context, 'Ocurrió un error al obtener la ruta');
                }
              },
              child: Text('Buscar Ruta'),
            ),
          ],
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> enviarDatosAlBackend(String origen, String destino, String keyApi) async {
    
    // esta url no esta bien o no entiendo         
    final url = Uri.parse('http://localhost:8000/obtener_ruta/?origen=$origen&destino=$destino&key=$keyApi'); 

    final response = await http.get(url);

    print("prova");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al enviar datos al backend');
    }
  }

  void mostrarPopup(BuildContext context, String mensaje) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cuidado!'),
          content: Text(mensaje),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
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