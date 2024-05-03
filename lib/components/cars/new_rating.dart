import 'package:electrifind/models/cars/rating.dart';
import 'package:electrifind/models/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/services/user_service.dart';


import 'package:flutter/material.dart';
import 'package:electrifind/services/charging_point_service.dart';
import 'package:electrifind/models/cars/charging_point.dart';


class NewRating extends StatefulWidget {
  final int chargerId; // Add this line to accept the charger ID

  const NewRating({Key? key, required this.chargerId}) : super(key: key); // Modify the constructor to accept chargerId

  @override
  _NewRatingState createState() => _NewRatingState();
}

class _NewRatingState extends State<NewRating> {
  int _selectedRating = 0;
  final TextEditingController _commentController = TextEditingController();
  final ChargingPointService _chargingPointService = ChargingPointService();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitRating() async {
    try {
      final User user = await UserService().getUserInfo(); // Await the user info
      final String userNom = user.name;
      // Assuming ChargingPointEvaluation requires a chargingPointId, rating, and comment
      final evaluation = ChargingPointEvaluation(
        chargingPointId: widget.chargerId, // Example ID, replace with actual ID needed
        rating: _selectedRating,
        comment: _commentController.text,
        username: userNom
      );
      await _chargingPointService.postChargingPointEvaluation(evaluation);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rating successfully posted!'))
      );
      Navigator.of(context).pop(); // Optionally close the rating screen
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post rating: $e'))
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Valora el carregador:',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        const Divider(color: Colors.white70, thickness: 0.5),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 1; i <= 5; i++)
              IconButton(
                onPressed: () {
                  setState(() {
                    _selectedRating = i;
                  });
                },
                icon: _selectedRating >= i
                    ? Icon(Icons.star, color: Colors.amber, size: 30)
                    : Icon(Icons.star_border, color: Colors.amber, size: 30),
              ),
          ],
        ),
        const Divider(color: Colors.white70, thickness: 0.5),
        const SizedBox(height: 30),
        SizedBox(
          width: 250, // Fixed width to prevent horizontal expansion
          child: TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              hintText: 'Deixa un comentari... (opcional)',
              border: OutlineInputBorder(),
            ),
            minLines: 3,
            maxLines: 5,
          ),
        ),
        const SizedBox(height: 30),
        Container(
          width: double.infinity,
          height: 100, 
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'Adjunta una foto... (opcional)',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity, 
          child: ElevatedButton(
            onPressed: _submitRating,
            style: ElevatedButton.styleFrom(
              backgroundColor: turquesa,
            ),
            child: const Text(
              'Publicar',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
        const SizedBox(height: 5), 
        SizedBox(
          width: double.infinity, 
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: altreTurquesa,
            ),
            child: const Text(
              'Cancel·lar',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
      ],
    );
  }
}