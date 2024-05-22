
import 'dart:convert';

import 'package:electrifind/models/payment_details.dart';
import 'package:electrifind/services/base_service.dart';

class PaymentsService extends BaseService {
  Future<List<PaymentDetails>> getUserPaymentDetails() async {
    final response = await super.get('/payments/payment-details/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<PaymentDetails> userPaymentDetails = jsonBody.map((pd) => PaymentDetails.fromJson(pd)).toList();
      return userPaymentDetails;
    } else {
      throw Exception('Unable to load user payment details');
    }
  }
}