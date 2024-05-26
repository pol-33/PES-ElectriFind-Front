
import 'dart:convert';

import 'package:electrifind/models/payment_details.dart';
import 'package:electrifind/services/base_service.dart';

import '../models/charging_session.dart';
import '../models/payment.dart';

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

  Future<PaymentDetails> uploadPaymentDetails(
      String cardName,
      String cardNumber,
      String expirationMonth,
      String expirationYear,
      String cvc
    ) async {
    Map<String, String> body = {
      'card_name': cardName,
      'card_number': cardNumber,
      'expiration_month': expirationMonth,
      'expiration_year': expirationYear,
      'cvc': cvc
    };
    final response = await super.post('/payments/payment-details/upload/', body, headers: {});
    if (response.statusCode == 201) {
      Map<String, dynamic> responseBody = jsonDecode(response.body);
      return PaymentDetails.fromJson(responseBody);
    } else {
      throw Exception('Unable to upload payment details');
    }
  }
  
  Future<void> deletePaymentDetails(int id) async {
    final response = await super.delete('/payments/payment-details/$id/delete/');
    if (response.statusCode != 204) {
      throw Exception('Error al eliminar el metodo de pago');
    }
  }

  Future<List<Payment>> getUserPaymentsHistory() async {
    final response = await super.get('/payments/all/');
    if (response.statusCode == 200) {
      List<dynamic> jsonBody = jsonDecode(response.body);
      List<Payment> paymentsHistory = jsonBody.map((ph) => Payment.fromJson(ph)).toList();
      return paymentsHistory;
    } else {
      throw Exception('Unable to get user payments history');
    }
  }

  Future<ChargingSession> getChargingSession(String chargerId) async {
    final response = await super.get('/payments/charging-sessions/$chargerId/');
    if (response.statusCode == 200) {
      dynamic jsonBody = jsonDecode(response.body);
      ChargingSession chargingSession = ChargingSession.fromJson(jsonBody);
      return chargingSession;
    } else {
      throw Exception('Unable to get charging session');
    }
  }

  Future<void> endChargingSession(int paymentDetailsId, String chargingPointID) async {
    Map<String, int> body = {
      'payment_details_id': paymentDetailsId,
    };
    final response = await super.post('/payments/charging-sessions/$chargingPointID/end/', body, headers: {});
    if (response.statusCode != 200) {
      throw Exception('Unable to end charging session');
    }
  }

  Future<void> startChargingSession(String chargingPointID) async {
    Map<String, int> body = {};
    final response = await super.post('/payments/charging-sessions/$chargingPointID/start/', body, headers: {});
    if (response.statusCode != 201) {
      throw Exception('Unable to end charging session');
    }
  }
}