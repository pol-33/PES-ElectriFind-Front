import 'package:electrifind/constants/image_strings.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/models/cars/charging_point_info.dart'; // Import the ChargingPointInfo model
import 'package:electrifind/services/charging_point_service.dart';
import 'package:electrifind/models/cars/rating.dart';

class RatingsScreen extends StatefulWidget {
  final int chargerId;
  final String chargerdirection;

  RatingsScreen({required this.chargerId, required this.chargerdirection});

  @override
  _RatingsScreenState createState() => _RatingsScreenState();
}

class _RatingsScreenState extends State<RatingsScreen> {
  late double avgRate = 0.0;
  late List<ChargingPointEvaluation> evaluations = [];

  @override
  void initState() {
    super.initState();
    _getData();
  }

  Future<void> _getData() async {
    try {
    
      // Fetch evaluations
      List<ChargingPointEvaluation> fetchedEvaluations = await ChargingPointService().getChargingPointEvaluations(widget.chargerId);
      setState(() {
        evaluations = fetchedEvaluations;
        avgRate = calculateAverageRating(evaluations);
      });
    } catch (error) {
      print('Error retrieving data: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            'Charger ${widget.chargerdirection}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8.0),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ratings & reviews',
                    style: TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 4.0),
                  const Divider(),
                  const SizedBox(height: 4.0),
                  Row(
                    children: [
                      const SizedBox(width: 20),
                      Text(
                        avgRate == 0.0 ? '-' : avgRate.toString(),
                        style: const TextStyle(fontSize: 50),
                      ),
                      const SizedBox(width: 35.0),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildRatingRow(5, evaluations),
                          _buildRatingRow(4, evaluations),
                          _buildRatingRow(3, evaluations),
                          _buildRatingRow(2, evaluations),
                          _buildRatingRow(1, evaluations),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20.0),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: evaluations.length,
              itemBuilder: (context, index) {
                return _buildReviewBox(
                  evaluations[index]
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingRow(int stars, List<ChargingPointEvaluation> evaluations) {
  // Calculate the total number of ratings for the specified star level
  int numRatings = evaluations.where((evaluation) => evaluation.rating == stars).length;
  
  double ratingPercentage = evaluations.isEmpty ? 0.0 : numRatings / evaluations.length;

  return Row(
    children: [
      Row(
        children: List.generate(
          stars,
          (index) => const Icon(
            Icons.star,
            color: Colors.amber,
            size: 15,
          ),
        ),
      ),
      const SizedBox(width: 8.0),
      Container(
        width: 110,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(2.0),
        ),
        child: Stack(
          children: [
            Container(
              width: ratingPercentage * 100,
              height: 8,
              decoration: BoxDecoration(
                color: Color(0xFF2B7259),
                borderRadius: BorderRadius.circular(4.0),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8.0),
      Text(
        '$numRatings',
        style: const TextStyle(fontSize: 15),
      ),
    ],
  );
}


  Widget _buildReviewBox(ChargingPointEvaluation evaluation) {
    final userName = evaluation.user?.name; // Accessing the username from the evaluation object
    final stars = evaluation.rating;
    final comment = evaluation.comment ?? '';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            userName!,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8.0),
          Row(
            children: List.generate(
              stars,
              (index) => const Icon(
                Icons.star,
                color: Colors.amber,
                size: 16,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            comment,
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  double calculateAverageRating(List<ChargingPointEvaluation> evaluations) {
    if (evaluations.isEmpty) {
      return 0.0; // Return 0 if there are no evaluations
    }

    // Calculate the total sum of ratings
    int totalRatingSum = evaluations.map((e) => e.rating).reduce((a, b) => a + b);

    // Calculate the average rating
    double averageRating = totalRatingSum / evaluations.length;
    
    return averageRating;
}



}
