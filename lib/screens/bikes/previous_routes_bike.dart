import 'package:electrifind/components/llista_ruta_bici.dart';
import 'package:flutter/material.dart';

import '../../models/cars/previous_route.dart';
import '../../services/route_service.dart';

class BikeRoutesScreen extends StatefulWidget {
  const BikeRoutesScreen({super.key});

  @override
  State<BikeRoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<BikeRoutesScreen> {
  late Future<List<PreviousRoute>> _previousRoutesFuture;

  @override
  void initState() {
    super.initState();
    _fetchPreviousRoutes();
  }

  void _fetchPreviousRoutes() {
    setState(() {
      _previousRoutesFuture = RouteService().getSavedRoutesBike();
    });
  }

    @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.only(top: 65.0), 
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text(
              'Rutes anteriors', 
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white, 
              ),
            ),
            
            //const SizedBox(height: 10.0), 
            Expanded(
              child: FutureBuilder(
                future: _previousRoutesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  } else if (snapshot.hasData) {
                    final List<PreviousRoute> previousRoutes = snapshot.data!;
                    return PreviousRoutesBikeList(previousRoutes: previousRoutes, updateData: _fetchPreviousRoutes);
                  } else {
                    return const Center(
                      child: Text(
                        'No saved routes',
                        style: TextStyle(color: Colors.black54),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}