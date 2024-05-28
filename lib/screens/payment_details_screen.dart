
import 'dart:async';

import 'package:electrifind/services/payments_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/payment_details.dart';

class PaymentDetailsScreen extends StatefulWidget {
  const PaymentDetailsScreen({super.key});

  @override
  State<PaymentDetailsScreen> createState() => _PaymentDetailsScreenState();
}

class _PaymentDetailsScreenState extends State<PaymentDetailsScreen> {
  late Future<List<PaymentDetails>> _userPaymentDetailsFuture;

  @override
  void initState() {
    _userPaymentDetailsFuture = PaymentsService().getUserPaymentDetails();
    super.initState();
  }

  void addPaymentDetail(PaymentDetails value) async {
    List<PaymentDetails> paymentDetails = await _userPaymentDetailsFuture;
    paymentDetails.add(value);
    setState(() {
      _userPaymentDetailsFuture = Future.value(paymentDetails);
    });
  }

  void deletePaymentDetail(int index, int id) async {
    List<PaymentDetails> paymentDetails = await _userPaymentDetailsFuture;
    paymentDetails.removeAt(index);
    setState(() {
      _userPaymentDetailsFuture = Future.value(paymentDetails);
    });
    await PaymentsService().deletePaymentDetails(id);
  }

  void _showInputDialog() {
    showDialog(
        context: context,
        builder: (builder) {
          return _InputDialog();
        }
    ).then((value) async => {
      addPaymentDetail(value)
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(AppLocalizations.of(context)?.paymentDetails ?? 'Payment Details'),
      ),
      backgroundColor: Colors.black,
      floatingActionButton: FilledButton(
        onPressed: () {
          _showInputDialog();
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder(
        future: _userPaymentDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text(AppLocalizations.of(context)?.unableToLoadPaymentDetails ?? "No es poden carregar els detalls de pagament"));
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
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text(AppLocalizations.of(context)?.confirmDeleteCard ?? "Segur que vols eliminar la targeta?"),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  child: Text(AppLocalizations.of(context)?.cancel ?? "Cancel·lar"),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    deletePaymentDetail(index, paymentDetails.id);
                                    Navigator.pop(context);
                                  },
                                  child: Text(AppLocalizations.of(context)?.delete ?? "Esborrar"),
                                ),
                              ],
                            );
                          }
                        );
                      },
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

class _InputDialog extends StatefulWidget {
  @override
  _InputDialogState createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _numberController = TextEditingController();
  final TextEditingController _monthController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _cvcController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Introducir targeta'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nombre en la targeta'),
            ),
            TextField(
              keyboardType: TextInputType.number,
              controller: _numberController,
              inputFormatters: [
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: const InputDecoration(labelText: 'Número de la targeta'),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _monthController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(2),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'MM',
                    ),
                  ),
                ),
                const SizedBox(width: 20, height: 70,),
                Expanded(
                  child: TextField(
                    controller: _yearController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(2),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'YY',
                    ),
                  ),
                ),
                const SizedBox(width: 20, height: 70,),
                Expanded(
                  child: TextField(
                    controller: _cvcController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(3),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'CVC',
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () async {
            PaymentDetails newPaymentDetails = await PaymentsService().uploadPaymentDetails(
                _nameController.text,
                _numberController.text,
                _monthController.text,
                _yearController.text,
                _cvcController.text
            );
            Navigator.of(context).pop(newPaymentDetails);
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    super.dispose();
  }
}