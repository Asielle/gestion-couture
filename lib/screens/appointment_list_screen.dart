import 'package:flutter/material.dart';
import 'package:gestion_couture/models/appointment.dart';
import 'package:gestion_couture/services/appointment_service.dart';
import 'package:gestion_couture/services/client_service.dart';
import 'package:gestion_couture/screens/appointment_form_screen.dart'; // Added back
import 'package:intl/intl.dart';

class AppointmentListScreen extends StatefulWidget {
  const AppointmentListScreen({super.key});

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen> {
  final AppointmentService _appointmentService = AppointmentService();
  final ClientService _clientService = ClientService(); // To get client names
  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  void _loadAppointments() {
    setState(() {
      _appointmentsFuture = _appointmentService.getAppointments();
    });
  }

  Future<String> _getClientName(int clientId) async {
    final client = await _clientService.getClientById(clientId);
    return client?.name ?? 'Client Inconnu';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rendez-vous'),
      ),
      body: FutureBuilder<List<Appointment>>(
        future: _appointmentsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Aucun rendez-vous trouvé.'));
          } else {
            // Sort appointments by date and time
            snapshot.data!.sort((a, b) => a.appointmentDateTime.compareTo(b.appointmentDateTime));

            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final appointment = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: ListTile(
                    title: Text('${appointment.type.toLocalizedString()} avec ${FutureBuilder<String>(
                      future: _getClientName(appointment.clientId),
                      builder: (context, clientSnapshot) {
                        if (clientSnapshot.connectionState == ConnectionState.waiting) {
                          return const Text('...');
                        } else if (clientSnapshot.hasError) {
                          return const Text('Client Error');
                        }
                        return Text(clientSnapshot.data ?? 'Client Inconnu');
                      },
                    )}'),
                    subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(appointment.appointmentDateTime)),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () async {
                        // Restore AppointmentFormScreen and uncomment this section
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AppointmentFormScreen(appointment: appointment),
                          ),
                        );
                        _loadAppointments(); // Reload list after return
                      },
                    ),
                    onTap: () async {
                      // Restore AppointmentFormScreen and uncomment this section
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AppointmentFormScreen(appointment: appointment),
                        ),
                      );
                      _loadAppointments(); // Reload list after return
                    },
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Restore AppointmentFormScreen and uncomment this section
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AppointmentFormScreen()),
          );
          _loadAppointments(); // Reload list after return
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

