
import 'package:electrifind/services/payments_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../models/payment.dart';

class PaymentsHistoryScreen extends StatefulWidget {
  const PaymentsHistoryScreen({super.key});

  @override
  State<PaymentsHistoryScreen> createState() => _PaymentsHistoryScreenState();
}

class _PaymentsHistoryScreenState extends State<PaymentsHistoryScreen> {
  late Future<List<Payment>> _payments;

  @override
  void initState() {
    _payments = PaymentsService().getUserPaymentsHistory();
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.paymentsHistory ?? 'Payments history'),
        backgroundColor: Colors.black,
      ),
      body: FutureBuilder(
        future: _payments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text(AppLocalizations.of(context)?.unableToLoadPaymentsHistory ?? 'Unable to load payments history'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                var payment = snapshot.data![index];
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: ListTile(
                    title: Text(payment.cardNumber ?? 'Método de pago eliminado'),
                    subtitle: Text('${AppLocalizations.of(context)?.time ?? 'Tiempo'}: ${double.parse(payment.duration) ~/ 60}min   ${AppLocalizations.of(context)?.date ?? 'Fecha'}: ${payment.date}', style: const TextStyle(fontSize: 12)),
                    trailing: Text('${payment.amount}€', style: const TextStyle(fontSize: 20)),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
