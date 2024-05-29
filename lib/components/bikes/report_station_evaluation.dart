import 'package:electrifind/services/bike_station_service.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/constants/colors.dart';

import 'package:electrifind/services/charging_point_service.dart';


class ReportStationEvaluation extends StatefulWidget {
  final int evaluationId;
  final int stationId;

  const ReportStationEvaluation({super.key, required this.evaluationId, required this.stationId});

  @override
  ReportEvaluationState createState() => ReportEvaluationState();
}

class ReportEvaluationState extends State<ReportStationEvaluation> {
  
  final TextEditingController _commentController = TextEditingController();
  final BikeStationService _bikeStationService = BikeStationService(); // Initialize ChargingPointService


  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
  
  void _handleReportRating() async {
    String comment = _commentController.text;
    
    try {
      // Call the reportChargingPoint method from ChargingPointService
      await _bikeStationService.reportBikeStationEvaluation(widget.stationId, widget.evaluationId, comment);

      if (!mounted) return;
      
      // Show success message or navigate back
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Station evaluation reported successfully')),
      );
      }
      if (mounted) {
        Navigator.of(context).pop(); // Close the screen after reporting
      }
    } catch (e) {
      if (!mounted) return;

      // Handle error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to report station evaluation: $e')),
      );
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
          'Reporta la valoració:',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        const Divider(color: Colors.white70, thickness: 1.0),
        const SizedBox(height: 20),
        const Text(
          'Indica el motiu de la denúncia:',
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
            onPressed: _handleReportRating,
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