
import 'package:electrifind/services/payments_service.dart';
import 'package:flutter/material.dart';

import '../models/payment_details.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({super.key});

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  late Future<List<PaymentDetails>> _userPaymentDetails;

  @override
  void initState() {
    super.initState();
    _userPaymentDetails = PaymentsService().getUserPaymentDetails();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Payment Details"),
      ),
      backgroundColor: Colors.black,
      body: FutureBuilder(
        future: _userPaymentDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Unable to load payment details'));
          }
          else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                var paymentDetails = snapshot.data![index];
                return Padding(
                  padding: const EdgeInsets.only(left: 10.0),
                  child: ListTile(
                    title: Text(paymentDetails.cardName),
                    subtitle: Text(paymentDetails.cardNumber),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {  },
                    ),
                  )
                );
              },
            );
          }
        },
      ),
    );
  }
}
