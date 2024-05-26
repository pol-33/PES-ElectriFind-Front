  // ignore_for_file: unused_import

  import 'dart:io';
  import 'package:electrifind/models/cars/rating.dart';
  import 'package:electrifind/models/user.dart';
  import 'package:flutter/material.dart';
  import 'package:electrifind/constants/colors.dart';
  import 'package:electrifind/services/user_service.dart';
  import 'package:electrifind/screens/cars/take_picture_screen.dart';
  import 'package:camera/camera.dart';
  import 'package:path_provider/path_provider.dart';

  import 'package:electrifind/services/charging_point_service.dart';


  class NewRating extends StatefulWidget {
    final int chargerId; // Add this line to accept the charger ID

    const NewRating({super.key, required this.chargerId}); // Modify the constructor to accept chargerId

    @override
    NewRatingState createState() => NewRatingState();
  }

  class NewRatingState extends State<NewRating> {
    int _selectedRating = 0;
    final TextEditingController _commentController = TextEditingController();
    final ChargingPointService _chargingPointService = ChargingPointService();
    String? _imagePath;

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
          username: userNom,
          picture: _imagePath
        );
        await _chargingPointService.postChargingPointEvaluation(evaluation);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rating successfully posted!'))
          );
        }
        if (mounted) {
          Navigator.of(context).pop(); // Optionally close the rating screen
        }
      } catch (e) {
        if (e is Exception && e.toString().contains('Ja heu valorat aquest carregador')) {
          // Handle specific exception for already rated case
          if (mounted) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  content: const Text(
                    'Ja heu valorat aquest carregador',
                    style: TextStyle(
                      fontSize: 18,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  actions: [
                    Center(  // Center widget to horizontally center the button
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          minimumSize: const Size(70, 24),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                            side: const BorderSide(color: Colors.white),
                          ),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          }
        } else {
          // Handle other exceptions
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to post rating: $e')),
            );
          }
        }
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