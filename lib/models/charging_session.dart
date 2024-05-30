
class ChargingSession {
  int id;
  double duration;
  double amount;

  ChargingSession({
    required this.id,
    required this.duration,
    required this.amount,
  });

  static ChargingSession fromJson(dynamic json) {
    int id = json['id'];
    double duration = json['duration'];
    double amount = json['amount'];
    return ChargingSession(id: id, duration: duration, amount: amount);
  }
}