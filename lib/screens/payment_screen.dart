
import 'package:electrifind/models/payment_details.dart';
import 'package:electrifind/services/payments_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/charging_session.dart';
import 'cars/main_car.dart';

class PaymentScreen extends StatefulWidget {
  String chargerId;
  PaymentScreen({super.key, required this.chargerId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Future<ChargingSession> _chargingSession;
  List<PaymentDetails> _paymentMethods = [];
  int _selectedMethodId = 0;

  @override
  void initState() {
    fetchChargingSession();
    fetchPaymentMethods();
    super.initState();
  }

  Future<void> fetchPaymentMethods() async {
    List<PaymentDetails> paymentDetails = await PaymentsService().getUserPaymentDetails();
    setState(() {
      _paymentMethods = paymentDetails;
    });
  }

  Future<void> fetchChargingSession() async {
    setState(() {
      _chargingSession = PaymentsService().getChargingSession(widget.chargerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)?.confirmPayment ?? 'Confirmar pagament'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: FutureBuilder(
          future: _chargingSession,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator()
              );
            } else if (snapshot.hasError) {
              return Center(
                  child: Text(AppLocalizations.of(context)?.errorLoadingSessionData ?? 'Error al carregar les dades de sessió')
              );
            } else {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20, width: 20,),
                  DropdownButtonFormField<int>(
                    decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)?.selectPaymentMethod ?? 'Seleccionar mètode de pagament',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)
                        )
                    ),
                    items: _paymentMethods.map((PaymentDetails item) {
                      return DropdownMenuItem<int>(
                        value: item.id,
                        child: Text(item.cardNumber),
                      );
                    }).toList(),
                    onChanged: (int? newValue) {
                      setState(() {
                        _selectedMethodId = newValue!;
                      });
                    },
                  ),
                  const SizedBox(height: 40,),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(AppLocalizations.of(context)?.chargingTime ?? 'Temps de càrrega'),
                        ),
                        Expanded(
                            child: Container(
                              alignment: Alignment.centerRight,
                              child: Text('${snapshot.data?.duration.toInt()} min'),
                            )
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 10, right: 10),
                    child: Divider(),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(AppLocalizations.of(context)?.total ?? 'Total'),
                        ),
                        Expanded(
                            child: Container(
                              alignment: Alignment.centerRight,
                              child: Text('${snapshot.data?.amount.toStringAsFixed(2)} €'),
                            )
                        ),
                      ],
                    ),
                  ),
                  const Expanded(
                      child: SizedBox()
                  ),
                  FilledButton.icon(
                    onPressed: () async {
                      await PaymentsService().endChargingSession(_selectedMethodId, widget.chargerId);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CarMainPage(null)),
                      );
                    },
                    icon: const Icon(Icons.payment,),
                    label: Text(AppLocalizations.of(context)?.confirm ?? 'Confirmar'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        minimumSize: const Size(380, 37)
                    ),
                  ),
                  const SizedBox(height: 15,)
                ],
              );
            }
          },
        )
      )
    );
  }
}
