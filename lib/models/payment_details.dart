
class PaymentDetails {
  int id;
  String cardName;
  String cardNumber;
  int expirationMonth;
  int expirationYear;
  String cvc;

  PaymentDetails({
    required this.id,
    required this.cardName,
    required this.cardNumber,
    required this.expirationMonth,
    required this.expirationYear,
    required this.cvc
  });

  static PaymentDetails fromJson(dynamic json) {
    int id = json['id'];
    String cardName = json['card_name'];
    String cardNumber = json['card_number'];
    int expirationMonth = json['expiration_month'];
    int expirationYear = json['expiration_year'];
    String cvc = json['cvc'];
    return PaymentDetails(
      id: id, cardName:
      cardName,
      cardNumber:
      cardNumber, 
      expirationMonth:
      expirationMonth,
      expirationYear:
      expirationYear,
      cvc: cvc
    );
  }
}