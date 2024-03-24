
import 'package:electrifind/models/car.dart';

class SavedCar {
  int id;
  String name;
  String description;
  Car car;

  SavedCar({required this.id, required this.name, required this.description, required this.car});


 static SavedCar fromJson(dynamic json) {
    int id = json['id'];
    String name = json['name'];
    String description = json['description'];
    Car car = Car.fromJson(json['car']);
    return SavedCar(id: id, name: name, description: description, car: car);
  }
}