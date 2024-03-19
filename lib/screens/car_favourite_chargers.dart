import 'package:flutter/material.dart';

class CarFavouriteChargers extends StatelessWidget {
  const CarFavouriteChargers({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favourite Chargers'),
      ),
      body: ListView.builder(
        itemCount: 5, // Replace with the actual number of favourite chargers
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('Charger ${index + 1}'),
            subtitle: const Text('Location'),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                // Implement delete functionality here
              },
            ),
          );
        },
      ),
    );
  }
}