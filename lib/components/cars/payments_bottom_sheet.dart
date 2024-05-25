import 'dart:async';
import 'dart:core';
import 'dart:core';

import 'package:electrifind/screens/payment_screen.dart';
import 'package:electrifind/services/charging_point_service.dart';
import 'package:electrifind/services/payments_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/painting.dart';

import '../../models/cars/charging_point.dart';

class PaymentsBottomSheet extends StatefulWidget {
  final String chargerId;

  const PaymentsBottomSheet({super.key, required this.chargerId});

  @override
  State<PaymentsBottomSheet> createState() => _PaymentsBottomSheetState();
}

class _PaymentsBottomSheetState extends State<PaymentsBottomSheet> {
  late Future<ChargingPoint> _chargingPointFuture;

  @override
  void initState() {
    super.initState();
    fetchChargingPoint();
  }

  void fetchChargingPoint() {
    setState(() {
      _chargingPointFuture = ChargingPointService().getChargingPoint(widget.chargerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: FutureBuilder(
        future: _chargingPointFuture,
        builder: (BuildContext context, dynamic snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }
          else if (snapshot.hasData) {
            ChargingPoint chargingPoint = snapshot.data;
            String stateMessage = '';
            if (chargingPoint.occupiedByYou) {
              stateMessage = 'Ocupado por ti';
            } else if (chargingPoint.occupied){
              stateMessage = 'Ocupado por otro usuario';
            } else {
              stateMessage = 'Libre';
            }
            return Column(
              children: [
                const SizedBox(width: 10, height: 20),
                Container(
                  width: 370,
                  child: Text(
                    chargingPoint.address,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 20)
                  ),
                ),
                const SizedBox(width: 10, height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const SizedBox(width: 10, height: 10),
                    const Icon(Icons.ev_station, size: 90),
                    const SizedBox(width: 5, height: 10),
                    Column(
                      children: [
                        SizedBox(
                          width: 300,
                          child: Text('Potencia: ${chargingPoint.kw} kw', overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(height: 5, width: 5),
                        SizedBox(
                          width: 300,
                          child: Text('Tipo: ${chargingPoint.connection}', overflow: TextOverflow.ellipsis),
                        ),
                        const SizedBox(height: 5, width: 5),
                        SizedBox(
                          width: 300,
                          child: Text('Estado: $stateMessage', overflow: TextOverflow.ellipsis),
                        )
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 20, width: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (chargingPoint.occupiedByYou)
                      FilledButton.icon(
                        icon: const Icon(Icons.payment, color: Colors.black),
                        label: const Text('Pagar carga', style: TextStyle(color: Colors.black),),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.greenAccent,
                          minimumSize: const Size(370, 37)
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => PaymentScreen(chargerId: widget.chargerId,)),
                          );
                        },
                      )
                    else if (chargingPoint.occupied)
                      FilledButton.icon(
                        icon: const Icon(Icons.cancel, color: Colors.black),
                        label: const Text('Salir', style: TextStyle(color: Colors.black),),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          minimumSize: const Size(370, 37)
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        }
                      )
                    else
                      FilledButton.icon(
                          icon: const Icon(Icons.payment, color: Colors.black),
                          label: const Text('Iniciar carga', style: TextStyle(color: Colors.black),),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent,
                              minimumSize: const Size(370, 37)
                          ),
                          onPressed: () {
                            PaymentsService().startChargingSession(widget.chargerId);
                            Navigator.pop(context);
                          }
                      )
                  ],
                )
              ],
            );
          }
          else {
            return const Center(
              child: Text('No se han podido cargar los datos del cargador.'),
            );
          }
        }
      )
    );
  }
}


