import 'package:electrifind/components/cars/new_rating.dart';
import 'package:electrifind/components/cars/report_charger.dart';
import 'package:electrifind/models/cars/rating.dart';
import 'package:electrifind/screens/cars/reservar_cargador.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import '/services/charging_point_service.dart';
import 'package:electrifind/screens/cars/ratings_screen.dart';

class ChargingPointComponent extends StatefulWidget {
  const ChargingPointComponent({
    super.key, 
    required this.id,
    required this.isVisible,
    required this.isFavorite,
    required this.direction,
    required this.stars,
    required this.chargerType,
    required this.price,
    required this.kw,
  }); 


  final int id;
  final bool isVisible;
  final bool isFavorite;
  final String direction;
  final int stars;
  final String chargerType;
  final double price;
  final int kw;

  @override
  State<ChargingPointComponent> createState() => _ChargingPointComponentState();
}

class _ChargingPointComponentState extends State<ChargingPointComponent> {
  bool isFavorite = false;
  int id = 0;
  int averageRating = 0;
  bool isLoading = true;
  List<ChargingPointEvaluation> fetchedEvaluations = [];
  bool isReported = false;

  @override
  void initState() {
    super.initState();
    isFavorite = widget.isFavorite;
    id = widget.id;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fetchData();
  }


  Future<void> _getReported() async {
    try {
      bool isReported = await ChargingPointService().isPointReported(widget.id);
      if (isReported && mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              backgroundColor: const Color.fromRGBO(30, 30, 30, 1),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.warning,
                        color: Colors.yellow,
                        size: 32,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Aquest carregador ha estat reportat per algun usuari.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white, // Text color
                      backgroundColor: Colors.transparent, // Button background color
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4,), 
                      minimumSize: const Size(70, 24), // Set minimum size (Width x Height)
                      shape: RoundedRectangleBorder( // Defines the shape of the button
                        borderRadius: BorderRadius.circular(8.0), // Optional: Set border radius if needed
                        side: const BorderSide(color: Colors.white), // Border color and style
                      ),
                    ),
                    child: const Text(
                      'Close',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14
                        ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }
    } catch (error) {
      debugPrint('Error retrieving data: $error');
    }
  }

   Future<void> _fetchData() async {
    try {
      setState(() {
        isLoading = true;
      });
      await _getReported();
      // Fetch evaluations
      fetchedEvaluations = await ChargingPointService().getChargingPointEvaluations(widget.id);
      if (mounted) {
        setState(() {
          isLoading = false;
          averageRating = calculateAverageRating(fetchedEvaluations);
        });
      }
    } catch (error) {
      debugPrint('Error retrieving data: $error');
    }
  }

  void _toggleFavoriteStatus() async {
    setState(() {
      isFavorite = !isFavorite;
    });

    if (isFavorite) {
      await ChargingPointService().saveFavouriteChargingPoint(id);
    } else {
      await ChargingPointService().deleteFavouriteChargingPoint(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: widget.isVisible,
      child: Container(
        decoration: const BoxDecoration(
          color: Color.fromRGBO(50, 50, 50, 1),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(15.0),
            topRight: Radius.circular(15.0),
          ),
          //boxShadow:
        ),
        height: 375,
        //padding: const EdgeInsets.all(0.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: IconButton(
                  padding: const EdgeInsets.all(0),
                  onPressed: () {
                    //widget.isVisible = false;
                    setState(() {});
                  },
                  icon: const Icon(Icons.drag_handle),
                ),
              ),
              Expanded(
                flex: 6,
                child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(  
                  color: Color.fromRGBO(30, 30, 30, 1),
                  borderRadius: BorderRadius.all(Radius.circular(15.0)),
                ),
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(5),
                      child: Icon(
                        Icons.ev_station,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Stars(num: averageRating), // Stars widget that displays the number of stars
                              const SizedBox(width: 10),
                              TextButton(
                                onPressed: () async {
                                    final result = await Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => RatingsScreen(chargerId: widget.id, chargerdirection: widget.direction)),
                                    );
                                    if (result == true) {
                                      _fetchData(); // Refresh data if ratings have changed
                                    }
                                  },
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white, // Text color
                                  backgroundColor: Colors.transparent, // Button background color
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4,), 
                                  minimumSize: const Size(70, 24), // Set minimum size (Width x Height)
                                  shape: RoundedRectangleBorder( // Defines the shape of the button
                                  borderRadius: BorderRadius.circular(8.0), // Optional: Set border radius if needed
                                  side: const BorderSide(color: Colors.white), // Border color and style
                                ),
                                ),
                                child: const Text("See ratings"),
                              ),
                            ],
                          ),
                          Flexible(
                            child: Text(
                              widget.direction, 
                              style: const TextStyle(color: Colors.white),
                              overflow: TextOverflow.clip,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Set the alignment to space between
                            children: [
                              TextButton(
                                onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => ReservarScreen(chargerId: widget.id, chargerdirection: widget.direction)),
                                    );
                                    
                                  },
                                style: const ButtonStyle(
                                  backgroundColor: MaterialStatePropertyAll<Color>(Color(0xFF3CE3AA)),
                                ),
                                child: const Text(
                                  "Book the charger",
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: const Color.fromRGBO(30, 30, 30, 1),
                                        content:  SingleChildScrollView(
                                          child: NewRating(chargerId: widget.id),
                                        ),
                                      );
                                    },
                                  );
                                  // Call _fetchData after the dialog is closed to update ratings
                                  await _fetchData();
                                },
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all(const Color(0xFF2B7259)),
                                ),
                                child: const Text(
                                  "Rate",
                                  style: TextStyle(color: Colors.black),
                                )
                              ),
                              IconButton(
                                onPressed: () async {
                                  await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: const Color.fromRGBO(30, 30, 30, 1),
                                        content:  SingleChildScrollView(
                                          child: ReportCharger(chargerId: widget.id),
                                        ),
                                      );
                                    },
                                  );
                                },
                                icon: const Icon(
                                  Icons.report_problem,
                                  size: 40,
                                  //color: Color.fromARGB(184, 246, 80, 68),
                                  color: Colors.yellow
                                  ),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _toggleFavoriteStatus();
                                  });
                                },
                                icon: Icon(
                                  size: 40,
                                  isFavorite ? Icons.star : Icons.star_border,
                                  color: Colors.yellow,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ),
              ),
              const Spacer(flex: 1),
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(12.0),
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(30, 30, 30, 1),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15.0),
                      topRight: Radius.circular(15.0),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      const Text(
                        "Charger characteristics:",
                        style: TextStyle(color: Colors.white),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(Icons.electrical_services, color: Colors.white, size: 50,),
                          Flexible(
                            child: Column(
                              children: [
                                Text(
                                  "Power: ${widget.kw} kW",
                                  style: const TextStyle(color: Colors.white),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  "Type: ${widget.chargerType}",
                                  style: const TextStyle(color: Colors.white),
                                  overflow: TextOverflow.clip,
                                ),
                              ],
                            ),
                          ),
                          Flexible(
                            child: Text(
                              "${widget.price} €/kWh",
                              style: const TextStyle(color: Colors.white),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            padding: const EdgeInsets.all(5),
                            onPressed: () {},
                            icon: const Icon(Icons.info, color: Colors.white, size: 45,),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class Stars extends StatelessWidget {
  const Stars({super.key, required this.num});

  final int num;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        children: [
          Icon(Icons.star, color: ((0.8 <= num) ? Colors.yellow : Colors.white),),
          Icon(Icons.star, color: ((1.8 <= num) ? Colors.yellow : Colors.white),),
          Icon(Icons.star, color: ((2.8 <= num) ? Colors.yellow : Colors.white),),
          Icon(Icons.star, color: ((3.8 <= num) ? Colors.yellow : Colors.white),),
          Icon(Icons.star, color: ((4.8 <= num) ? Colors.yellow : Colors.white),),
        ],
      ),
    );
  }
}

int calculateAverageRating(List<ChargingPointEvaluation> evaluations) {
    if (evaluations.isEmpty) {
      return 0; // Return 0 if there are no evaluations
    }

    // Calculate the total sum of ratings
    int totalRatingSum = evaluations.map((e) => e.rating).reduce((a, b) => a + b);

    // Calculate the average rating
    int averageRating = (totalRatingSum / evaluations.length).round();
    return averageRating;
}