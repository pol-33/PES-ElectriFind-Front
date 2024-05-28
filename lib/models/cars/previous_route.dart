
class PreviousRoute {
  int id;
  String origin;
  String destination;
  DateTime createdAt;
  int carId;
  int battery;

  PreviousRoute({required this.id, required this.origin, required this.destination, required this.createdAt, required this.carId, required this.battery});


 static PreviousRoute fromJson(dynamic json) {
    int id = json['id'];
    String origin = json['origin'];
    String destination = json['destination'];
    DateTime createdAt = DateTime.parse(json['created_at']);
    int carId = json['car_id'];
    int battery = json['battery'];
    return PreviousRoute(id: id, origin: origin, destination: destination, createdAt: createdAt, carId: carId, battery: battery); 
  }
}