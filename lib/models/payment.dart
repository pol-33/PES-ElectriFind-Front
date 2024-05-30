
class Payment {
  int id;
  String duration;
  String amount;
  String date;
  String chargerName;
  String? cardNumber;

  Payment({
    required this.id,
    required this.duration,
    required this.amount,
    required this.date,
    required this.chargerName,
    this.cardNumber,
  });

  static Payment fromJson(dynamic json) {
    int id = json['id'];
    String duration = json['duration'];
    String amount = json['amount'];
    String date = json['date'];
    String chargerName = json['charger_name'];
    String? cardNumber = json['payment_details'] != null ? json['payment_details']['card_number'] : null;
    return Payment(
        id: id,
        duration: duration,
        amount: amount,
        date: date,
        chargerName:
        chargerName,
        cardNumber: cardNumber
    );
  }
}