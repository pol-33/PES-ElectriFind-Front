  // ignore_for_file: unused_import

  import 'dart:io';
  import 'package:electrifind/models/bikes/rating_station.dart';
  import 'package:electrifind/models/user.dart';
  import 'package:flutter/material.dart';
  import 'package:electrifind/constants/colors.dart';
  import 'package:electrifind/services/user_service.dart';
  import 'package:electrifind/screens/cars/take_picture_screen.dart';
  import 'package:camera/camera.dart';
  import 'package:path_provider/path_provider.dart';

  import 'package:electrifind/services/bike_station_service.dart';


  class NewRatingStation extends StatefulWidget {
    final int chargerId; // Add this line to accept the charger ID

    const NewRatingStation({super.key, required this.chargerId}); // Modify the constructor to accept chargerId

    @override
    NewRatingState createState() => NewRatingState();
  }

  class NewRatingState extends State<NewRatingStation> {
    int _selectedRating = 0;
    final TextEditingController _commentController = TextEditingController();
    final BikeStationService _chargingPointService = BikeStationService();
    String? _imagePath;

    @override
    void dispose() {
      _commentController.dispose();
      super.dispose();
    }

    void _submitRating() async {
        final User user = await UserService().getUserInfo(); 
        final String userNom = user.name;
        
        final evaluation = StationEvaluation(
          bikeStationId: widget.chargerId, 
          rating: _selectedRating,
          comment: _commentController.text,
          username: userNom,
          picture: _imagePath
        );
        await _chargingPointService.postBikeStationEvaluation(evaluation);
        await UserService().updateUserPoints(user.email, 'valoracio_done');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rating successfully posted!'))
          );
        }
        if (mounted) {
          Navigator.of(context).pop(); 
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
            'Valora l\'estació:',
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
                      ? const Icon(Icons.star, color: Colors.amber, size: 30)
                      : const Icon(Icons.star_border, color: Colors.amber, size: 30),
                ),
            ],
          ),
          const Divider(color: Colors.white70, thickness: 0.5),
          const SizedBox(height: 30),
          SizedBox(
            width: 250, 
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
          const SizedBox(height: 20),
          const Text(
            'Fes una foto... (opcional)',
            style: TextStyle(fontSize: 18, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8), 
          if (_imagePath == null)
            Center(
              child: FloatingActionButton(
                onPressed: _takePicture,
                backgroundColor: const Color.fromARGB(255, 22, 22, 22),
                child: const Icon(Icons.camera_alt, color: Colors.white), 
              ),
            ),
          if (_imagePath != null)
            Center(
              child: Container(
                width: 160, 
                height: 160, 
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    File(_imagePath!),
                    fit: BoxFit.cover, 
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity, 
            child: ElevatedButton(
              onPressed: _selectedRating > 0 ? _submitRating : null,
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

    Future<void> _takePicture() async {
      final cameras = await availableCameras();
      final firstCamera = cameras.first;

      if (mounted) {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => TakePictureScreen(camera: firstCamera),
          ),
        );

        if (result != null && result is String) {
          setState(() {
            _imagePath = result;
          });
        }
      }
    }
  }
