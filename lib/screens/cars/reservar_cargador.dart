import 'package:electrifind/constants/colors.dart';
import 'package:electrifind/services/charging_point_service.dart';
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ReservarScreen extends StatefulWidget {
  final int chargerId;
  final String chargerdirection;

  const ReservarScreen({
    super.key,
    required this.chargerId,
    required this.chargerdirection,
  });

  @override
  ReservarScreenState createState() => ReservarScreenState();
}

class ReservarScreenState extends State<ReservarScreen> {
  final CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime today = DateTime.now();
  // ignore: unused_field
  DateTime? _selectedDay;

  void _showJaReservatDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('No es pot reservar'),
          content: const Text('Aquest carregador ja està reservat. No es pot fer una nova reserva.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Tancar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  /*
  void _showCancelarReserve(BuildContext context, DateTime focusedDay, String startTime, String endTime, int chargerId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel·lar reserva'),
          content: const Text('Desitges cancel·lar aquest reserva?'),
          actions: <Widget>[
            TextButton(
              child: const Text('No'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Sí'),
              onPressed: () async {
                try {
                  String formattedDay = DateFormat('yyyy-MM-dd').format(focusedDay);
                  await ChargingPointService().deleteReserva(chargerId, formattedDay, startTime, endTime);
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pop();
                } catch (e) {
                  //print('error');
                }
              },
            ),
          ],
        );
      },
    );
  }
  */

  void _showReserveDialog(BuildContext context, DateTime focusedDay, String startTime, String endTime, int chargerId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reservar'),
          content: const Text('Desitges reservar aquest carregador?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel·lar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Reservar'),
              onPressed: () async {
                try {
                  String formattedDay = DateFormat('yyyy-MM-dd').format(focusedDay);
                  await ChargingPointService().postChargingPointReservation(formattedDay, startTime, endTime, chargerId.toString());
                  // ignore: use_build_context_synchronously
                  Navigator.of(context).pop();
                } catch (e) {
                  debugPrint('error');
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _onDaySelected(DateTime day, DateTime focusedDay){
    setState(() {
      today = day;
    });
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          builder: (context, scrollController) {
            return Container(
              color: const Color.fromARGB(255, 35, 35, 35),
              child: SingleChildScrollView(
                controller: scrollController,
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)?.schedule ?? 'Horari:  ${focusedDay.toLocal()}'.split(' ')[0],
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)?.selectedDay ?? 'Dia seleccionat: ${DateFormat('yyyy-MM-dd').format(focusedDay.toLocal())}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 2,
                        ),
                        itemCount: 48,
                        itemBuilder: (context, index) {
                          // Calculate start and end time for the 30-minute interval
                          int startHour = index ~/ 2;
                          int startMinute = (index % 2) * 30;
                          int endHour = startMinute == 30 ? startHour + 1 : startHour;
                          int endMinute = startMinute == 30 ? 0 : 30;

                          // Format time in HH:mm format
                          String startTime = '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}';
                          String endTime = '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

                          return FutureBuilder<bool>(
                            future: ChargingPointService().reservat(
                              widget.chargerId,
                              DateFormat('yyyy-MM-dd').format(focusedDay),
                              startTime,
                              endTime,
                            ),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const CircularProgressIndicator(); // Mostrar indicador de carga mientras se espera la respuesta
                              } else if (snapshot.hasError) {
                                return Text(AppLocalizations.of(context)?.bookingError((snapshot.error).toString()) ?? 'Error: ${snapshot.error}');
                              } else {
                                bool isAvailable = snapshot.data ?? true; // Predeterminar a true si no hay datos disponibles

                                // Si no está disponible, verificar si la reserva es mía
                                if (!isAvailable) {
                                  return FutureBuilder<bool>(
                                    future: ChargingPointService().esMeva(
                                      widget.chargerId,
                                      DateFormat('yyyy-MM-dd').format(focusedDay),
                                      startTime,
                                      endTime,
                                    ),
                                    builder: (context, snapshot) {
                                      if (snapshot.connectionState == ConnectionState.waiting) {
                                        return const CircularProgressIndicator(); // Mostrar indicador de carga mientras se espera la respuesta
                                      } else if (snapshot.hasError) {
                                        return Text('Error: ${snapshot.error}');
                                      } else {
                                        bool isMine = snapshot.data ?? false; // Predeterminar a false si no hay datos disponibles

                                        return ElevatedButton(
                                          onPressed: () {
                                            if (isAvailable ) {
                                              debugPrint("object");
                                              _showReserveDialog(context, focusedDay, startTime, endTime, widget.chargerId);
                                            }
                                            else if (isMine) {
                                              //fer un que sigui cancelar reserva
                                              _showReserveDialog(context, focusedDay, startTime, endTime, widget.chargerId);
                                            }
                                            else {
                                              //fer que digui que ja esta reservat
                                              _showJaReservatDialog(context);
                                            }
                                            
                                          },
                                          style: ElevatedButton.styleFrom(
                                            foregroundColor: Colors.white,
                                            backgroundColor: isMine ? Colors.purple : Colors.red, // Color del botón
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8.0), // Bordes redondeados
                                            ),
                                          ),
                                          child: Text(
                                            '$startTime  $endTime',
                                            style: const TextStyle(fontSize: 14),
                                          ),
                                        );
                                      }
                                    },
                                  );
                                }

                                // Si está disponible, simplemente mostrar el botón en verde
                                return ElevatedButton(
                                  onPressed: () {
                                    _showReserveDialog(context, focusedDay, startTime, endTime, widget.chargerId);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white,
                                    backgroundColor: Colors.teal, // Color del botón
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0), // Bordes redondeados
                                    ),
                                  ),
                                  child: Text(
                                    '$startTime  $endTime',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Positioned(
                  left: 20,
                  top: 20, // Ajusta la posición vertical si es necesario
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ),
                Center(
                  child: Text(
                    AppLocalizations.of(context)?.charger ?? "carregador:",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: turquesa,
                      fontSize: 24,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 25),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image(
                      image: const AssetImage('assets/images/carregador.png'),
                      height: size.height * 0.1,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)?.address ?? 'Direcció:',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 20,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Text(
                          widget.chargerdirection,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 247, 223, 223),
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                TableCalendar(
                  headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
                  selectedDayPredicate: (day) => isSameDay(day, today),
                  focusedDay: today,
                  firstDay: DateTime.utc(2020, 10, 16),
                  lastDay: DateTime.utc(2040, 10, 16),
                  calendarFormat: _calendarFormat,
                  onDaySelected: _onDaySelected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
