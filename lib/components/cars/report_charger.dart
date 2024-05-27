import 'dart:io';
import 'package:electrifind/models/cars/rating.dart';
import 'package:electrifind/models/user.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/services/user_service.dart';

import 'package:electrifind/services/charging_point_service.dart';


class ReportCharger extends StatefulWidget {
  final int chargerId;

  const ReportCharger({super.key, required this.chargerId});

  @override
  _ReportChargerState createState() => _ReportChargerState();
}

class _ReportChargerState extends State<ReportCharger> {
  
  final TextEditingController _commentController = TextEditingController();
  final ChargingPointService _chargingPointService = ChargingPointService(); // Initialize ChargingPointService


  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
  
  void _handleReportCharger() async {
    String comment = _commentController.text;
    
    try {
      // Call the reportChargingPoint method from ChargingPointService
      await _chargingPointService.reportChargingPoint(widget.chargerId, comment);

      if (!mounted) return;
      
      // Show success message or navigate back
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Charger reported successfully')),
      );
      
      Navigator.of(context).pop(); // Close the screen after reporting
    } catch (e) {
      if (!mounted) return;

      // Handle error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to report charger: $e')),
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
          'Reporta el carregador:',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        const Divider(color: Colors.white70, thickness: 1.0),
        const SizedBox(height: 20),
        const Text(
          'Indica el motiu de la incidència:',
          style: TextStyle(fontSize: 18,),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 250, 
          child: TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
            ),
            minLines: 3,
            maxLines: 5,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity, 
          child: ElevatedButton(
            onPressed: _handleReportCharger,
            style: ElevatedButton.styleFrom(
              backgroundColor: turquesa,
            ),
            child: const Text(
              'Reportar',
              style: TextStyle(
                color: Colors.black,
                fontSize: 16
                ),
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
              style: TextStyle(
                color: Colors.black,
                 fontSize: 16
              ),
            ),
          ),
        ),
        ]
    );
  }
}