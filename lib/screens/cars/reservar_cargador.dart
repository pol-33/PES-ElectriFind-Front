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

  void _showReserveDialog(BuildContext context, DateTime focusedDay, String startTime, String endTime, int chargerId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)?.reserve ?? 'Reservar'),
          content: Text(AppLocalizations.of(context)?.doYouWantToReserveThisCharger ?? 'Desitjes reservar aquest carregador?'),
          actions: <Widget>[
            TextButton(
              child: Text(AppLocalizations.of(context)?.cancel ?? 'Cancel.lar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(AppLocalizations.of(context)?.reserve ?? 'Reservar'),
              onPressed: () async {
                // Acción a realizar cuando se pulsa el botón "Reservar"
                /*try {
                  await ChargingPointService.postChargingPointReservation(focusedDay, startTime, endTime, chargerId);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reserva realizada con éxito')));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error realizando la reserva: $e')));
                }*/
                Navigator.of(context).pop();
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
                              DateFormat('yyyy-MM-dd').format(focusedDay!),
                              startTime,
                              endTime,
                            ),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const CircularProgressIndicator(); // Show a loading indicator while waiting for the response
                              } else if (snapshot.hasError) {
                                return Text(AppLocalizations.of(context)?.bookingError((snapshot.error).toString()) ?? 'Error: ${snapshot.error}');
                              } else {
                                bool isAvailable = snapshot.data ?? true; // Default to true if no data is available

                                return ElevatedButton(
                                  onPressed: () {
                                    _showReserveDialog(context, focusedDay, startTime, endTime, widget.chargerId);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    foregroundColor: Colors.white, 
                                    backgroundColor: isAvailable ? Colors.teal : Colors.red, // Button color
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0), // Rounded corners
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
