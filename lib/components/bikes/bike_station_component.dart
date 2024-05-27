import 'package:electrifind/components/bikes/report_station.dart';
import 'package:flutter/material.dart';

import '/services/bike_station_service.dart';

class BikeStationComponent extends StatefulWidget {
  const BikeStationComponent({
    super.key,
    required this.id,
    required this.isVisible,
    required this.isFavorite,
    required this.direction,
    required this.stars,
    required this.capacity,
    required this.height,
  });

  final int id;
  final bool isVisible;
  final bool isFavorite;
  final String direction;
  final int stars;
  final int capacity;
  final double height;

  @override
  State<BikeStationComponent> createState() => _BikeStationComponentState();
}

class _BikeStationComponentState extends State<BikeStationComponent> {
  bool isFavorite = false;
  int id = 0;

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

  void _toggleFavoriteStatus() async {
    setState(() {
      isFavorite = !isFavorite;
    });
    if (isFavorite) {
      await BikeStationService().saveFavouriteBikeStation(id);
    } else {
      await BikeStationService().deleteFavouriteBikeStation(id);
    }
  }

  Future<void> _getReported() async {
    try {
      bool isReported = await BikeStationService().isPointReported(widget.id);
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
                          'Aquesta estació ha estat reportada per algun usuari.',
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
                      foregroundColor: Colors.white, 
                      backgroundColor: Colors.transparent, 
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4,), 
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
      await _getReported();
      // Fetch evaluations
    } catch (error) {
      debugPrint('Error retrieving data: $error');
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
        height: 300,
        //padding: const EdgeInsets.all(0.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                padding: const EdgeInsets.all(0),
                onPressed: () {
                  //widget.isVisible = false;
                  setState(() {});
                },
                icon: const Icon(Icons.drag_handle),
              ),
              Container(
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
                        Icons.pedal_bike,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stars(num: widget.stars), //ToDo: Stars Icons Widget (5*stars plus color)
                          Text(widget.direction, style: const TextStyle(color: Colors.white)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween, // Set the alignment to space between
                            children: [
                              TextButton(
                                onPressed: () {},
                                style: const ButtonStyle(
                                  backgroundColor: MaterialStatePropertyAll<Color>(Colors.green),
                                ),
                                child: const Text(
                                  "Book the charger",
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                              IconButton(
                                onPressed: () async {
                                  await showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return AlertDialog(
                                        backgroundColor: const Color.fromRGBO(30, 30, 30, 1),
                                        content:  SingleChildScrollView(
                                          child: ReportStation(stationId: widget.id),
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
              Container(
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
                        const Icon(Icons.charging_station, color: Colors.white, size: 50,),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${widget.capacity} slots de bicis disponibles",
                              style: const TextStyle(color: Colors.white),
                            ),
                            Text(
                              "Altura: ${widget.height.toInt()} metres", // Replace with your actual altitude variable
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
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