import 'package:electrifind/components/cars/report_evaluation.dart';
import 'package:electrifind/models/user.dart';
import 'package:electrifind/services/base_service.dart';
import 'package:electrifind/services/user_service.dart';
import 'package:flutter/material.dart';
import 'package:electrifind/services/charging_point_service.dart';
import 'package:electrifind/models/cars/rating.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class RatingsScreen extends StatefulWidget {
  final int chargerId;
  final String chargerdirection;

  const RatingsScreen({super.key, required this.chargerId, required this.chargerdirection});

  @override
  RatingsScreenState createState() => RatingsScreenState();
}

class RatingsScreenState extends State<RatingsScreen> {
  late double avgRate = 0.0;
  late List<ChargingPointEvaluation> evaluations = [];
  var userNom = '';
  String? recap;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  Future<void> _getData() async {
    try {
      // Fetch evaluations
      List<ChargingPointEvaluation> fetchedEvaluations = await ChargingPointService().getChargingPointEvaluations(widget.chargerId);
      final User user = await UserService().getUserInfo();
      userNom = user.name;

      setState(() {
        evaluations = fetchedEvaluations;
        avgRate = calculateAverageRating(evaluations);
        recap = 'Generating...'; // Set placeholder text
      });

      // Fetch recap asynchronously
      String fetchedRecap = 'There are no commented evaluations yet. Be the first to comment this charger!';
      if (fetchedEvaluations.isNotEmpty) {
        bool hasMessageContent = fetchedEvaluations.any((evaluation) => evaluation.comment != null);
        if (hasMessageContent) {
          fetchedRecap = await ChargingPointService().getChargingPointEvaluationAIRecap(widget.chargerId);
        }
      }
      setState(() {
        recap = fetchedRecap;
      });
    } catch (error) {
      debugPrint('Error retrieving data: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.chargerDirection(widget.chargerdirection) ?? 'Carregador ${widget.chargerdirection}',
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
                  Text(
                    AppLocalizations.of(context)?.ratingsAndReviews ?? 'Valoracions i comentaris',
                    style: const TextStyle(fontSize: 20),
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
            if (recap != null) // Display the recap if available
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Recap',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      recap!,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20.0),
                  ],
                ),
              ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: evaluations.length,
              itemBuilder: (context, index) {
                return _buildReviewBox(
                  context,
                  evaluations[index],
                  userNom,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingRow(int stars, List<ChargingPointEvaluation> evaluations) {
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
                  color: const Color(0xFF2B7259),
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

  Widget _buildReviewBox(BuildContext context, ChargingPointEvaluation evaluation, String username) {
    final userEvaluationName = evaluation.username;
    final stars = evaluation.rating;
    final comment = evaluation.comment ?? '';
    final isCurrentUser = userEvaluationName == username;
    var imageUrl = evaluation.picture ?? '';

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                userEvaluationName,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
              ),
              Row(
                children: [
                  if (imageUrl.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.report),
                      color: Colors.red,
                      onPressed: () {
                        _showReportDialog(context, evaluation.id!, evaluation.chargingPointId);
                      },
                    ),
                  if (isCurrentUser)
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {
                        _deleteEvaluation(evaluation.chargingPointId, evaluation.id!);
                      },
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 3.0),
          Row(
            children: List.generate(
              stars,
              (index) => const Icon(
                Icons.star,
                color: Colors.amber,
                size: 18,
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            comment,
            style: const TextStyle(fontSize: 18),
          ),
          if (imageUrl.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              alignment: Alignment.center,
              child: Image.network(
                imageUrl,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
              ),
            ),
        ],
      ),
    );
  }

  double calculateAverageRating(List<ChargingPointEvaluation> evaluations) {
    if (evaluations.isEmpty) {
      return 0.0;
    }

    int totalRatingSum = evaluations.map((e) => e.rating).reduce((a, b) => a + b);
    double averageRating = totalRatingSum / evaluations.length;

    return double.parse(averageRating.toStringAsFixed(1));
  }

  void _deleteEvaluation(int chargingPointId, int evaluationId) async {
    try {
      await ChargingPointService().deleteChargingPointEvaluation(chargingPointId, evaluationId);
      await _getData();
    } catch (error) {
      debugPrint('Error deleting evaluation: $error');
    }
  }

  void _showReportDialog(BuildContext context, int evaluationId, int chargerId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color.fromRGBO(30, 30, 30, 1),
          content: SingleChildScrollView(
            child: ReportEvaluation(
              evaluationId: evaluationId,
              chargerId: chargerId,
            ),
          ),
        );
      },
    );
  }
}
