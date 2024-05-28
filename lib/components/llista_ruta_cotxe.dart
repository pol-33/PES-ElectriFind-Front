import 'package:electrifind/components/cars/edit_car_dialog.dart';
import 'package:flutter/material.dart';

import '../../models/cars/previous_route.dart';
import '../../services/route_service.dart';
//import 'edit_car_dialog.dart';

class PreviousRoutesCarList extends StatelessWidget {
  final List<PreviousRoute> previousRoutes;
  final VoidCallback updateData;

  const PreviousRoutesCarList({super.key, required this.previousRoutes, required this.updateData});

  _handleDelete(int id) async {
    await RouteService().deleteSavedRoute(id);
    updateData();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: previousRoutes.length,
      itemBuilder: (context, index) {
        PreviousRoute route = previousRoutes[index];
        return _buildSavedRouteItem(route, context);
      },
    );
  }

  Widget _buildSavedRouteItem(PreviousRoute previousRoute, BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.route, color: Colors.white),
          title: Text(
            previousRoute.createdAt.toString().substring(0, previousRoute.createdAt.toString().length - 8),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
            ),
          ),
          subtitle: Text(
            "From: ${previousRoute.origin}\nTo:${previousRoute.destination}",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          onTap: () => _showRouteDetails(previousRoute, context),
        ),
        const Divider(
          color: Colors.white,
          thickness: 0.5,
        ),
      ],
    );
  }

  void _showRouteDetails(PreviousRoute previousRoute, BuildContext context) {
    showModalBottomSheet(
      backgroundColor: const Color.fromARGB(255, 33, 33, 33),
      context: context,
      builder: (context) {
        return _buildRouteDetails(previousRoute, context);
      },
    );
  }

  Widget _buildRouteDetails(PreviousRoute previousRoute, BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 15),
          ListTile(
            title: Text(
              previousRoute.createdAt.toString().substring(0, previousRoute.createdAt.toString().length - 8),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 25,
                fontWeight: FontWeight.w700,
              ),
            ),
            trailing: _buildActionButtons(
              context,
              onDelete: () {
                _handleDelete(previousRoute.id);
              },
              onGo: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return EditCarDialog(
                      savedCarId: previousRoute.id,
                      currentName: previousRoute.origin,
                      currentDescription: previousRoute.destination,
                      updateData: updateData,
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 33, 33, 33),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white60),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Dades de la ruta:',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                ListTile(
                  title: Text(
                    'From: ${previousRoute.origin}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'To: ${previousRoute.destination}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Battery: ${previousRoute.battery} %',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    'Car ID: ${previousRoute.carId}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, {Function()? onDelete, Function()? onGo}) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 60, 227, 170),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
      ),
      minimumSize: const Size(80, 30),
      maximumSize: const Size(100, 30),
      padding: const EdgeInsets.symmetric(horizontal: 10),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor: const Color.fromARGB(255, 33, 33, 33),
                  title: const Text(
                    'Segur que vols eliminar aquesta ruta?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Cancel·lar',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        onDelete!();
                        Navigator.of(context).pop();
                      },
                      style: buttonStyle,
                      child: const Text(
                        'Eliminar',
                        style: TextStyle(color: Colors.black),
                      ),
                    ),
                  ],
                );
              },
            );
          },
          icon: const Icon(Icons.delete),
          color: const Color.fromARGB(255, 60, 227, 170),
        ),
        IconButton(
          onPressed: onGo,
          icon: const Icon(Icons.directions),
          color: const Color.fromARGB(255, 60, 227, 170),
        ),
      ],
    );
  }
}
