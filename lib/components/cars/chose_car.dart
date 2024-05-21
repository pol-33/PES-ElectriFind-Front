import 'package:electrifind/services/car_service.dart';
import 'package:flutter/material.dart';

import '../../models/cars/saved_car.dart';


class ChooseCars extends StatefulWidget{
  final void Function(int) onSelect;

  const ChooseCars({super.key, required this.onSelect});

  @override
  State<ChooseCars> createState() => _ChooseCarsState();
}

class _ChooseCarsState extends State<ChooseCars> {
  final Future<List<SavedCar>> _savedCarFuture = CarService().getSavedCars();

 @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: _savedCarFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator()
            );
          } else if (snapshot.hasData) {
            final List<SavedCar> savedCars = snapshot.data!;
            return buildList(savedCars);
          } else {
            return const Center( child: Text(
              'No saved cars',
              style: TextStyle(color: Colors.white70),)
            );
          }
        }
    );
  }

  SavedCar? selectedCar;

  Widget buildList(List<SavedCar> savedCars) {
    return ListView.builder(
      itemCount: savedCars.length,
      itemBuilder: (context, index) {
        SavedCar savedCar = savedCars[index];
        Color selectedColor = const Color.fromARGB(255, 62, 227, 172);
        Color defaultColor = Colors.grey;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children:[
          Container(
            decoration: const BoxDecoration(
              color: Color.fromRGBO(111, 88, 88, 1),
              //boxShadow:
            ),
            child: Center(child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color:  Color.fromRGBO(30, 30, 30, 1),
                    
                    border: Border(bottom: BorderSide(color: Colors.white)),
                  ),
                  height: 100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  const Padding(padding: EdgeInsets.only(right: 12.0), child:Icon(Icons.electric_car, size: 70, color: Colors.white)),
                  
                      Text(savedCar.name, style: const TextStyle(color: Colors.white)),
                      Padding(padding: const EdgeInsets.only(right: 12.0), 
                        child:TextButton(
                        onPressed: () {
                          widget.onSelect(savedCar.car.id);
                          selectedCar = savedCar;
                        }, 
                        style: ButtonStyle(
                          backgroundColor: MaterialStateProperty.all<Color>(savedCar == selectedCar ? selectedColor : defaultColor),
                        ),
                        child: const Text("Select Car", style: TextStyle(color: Colors.white)), 
                      ),
                      )
                    ],
                  ),
                ),
                
              ],
            ),),
          ),
          ],
          ),
    );
      }
    );
  }
  }