import 'package:flutter/material.dart';

class CarFavouriteChargers extends StatelessWidget {
  const CarFavouriteChargers({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 65.0), // Add 50 pixels of padding at the top
            child: Text(
              'Favourite Chargers',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 20.0),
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
          ),
        ],
      ),
    );
  }
}